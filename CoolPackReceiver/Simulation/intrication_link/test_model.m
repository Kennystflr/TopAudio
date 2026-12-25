function ok = test_model()
%TEST_MODEL  Checks every block against a result known in advance.
Q = @(x) 0.5*erfc(x/sqrt(2));  ok = true;
fprintf('\n=== TEST 1: without noise, every frame must be perfect ===\n');
modes = {'QPSK','16QAM'};
for m = 1:2, for K = [5 7], for nTx = 1:2
    P = params(modes{m}, K, nTx);
    [x1,x2,s,b] = build_frame(50, P);
    h1 = exp(2j*pi*rand(1,50));  h2 = 0.5*exp(2j*pi*rand(1,50));
    y = receive_frame(h1.*x1 + h2.*x2, P, 1e-3, []);
    bh = fec_decode(demap_llr(y, P.bps, 1e-3), P);
    pass = all(bh(:) == b(:));  ok = ok && pass;
    fprintf('  %-5s K=%d, %d antenna(s): %d symbols, %d coded bits, %d info bits -> %s\n', ...
        modes{m}, K, nTx, P.nSym, P.nCoded, P.nInfo, verdict(pass));
end, end, end

fprintf('\n=== TEST 2: symbols wrong before decoding, steady signal, against theory ===\n');
for m = 1:2
    P = params(modes{m}, 5, 2);
    if m == 1, x = [4 7 10]; else, x = [10 13 16]; end
    for k = 1:3
        g = 10^(x(k)/10);
        if m == 1, th = 1-(1-Q(sqrt(g)))^2; else, th = 1-(1-1.5*Q(sqrt(g/5)))^2; end
        r = quiet(P, x(k), 'awgn');
        pass = abs(r/th-1) < 0.15;  ok = ok && pass;
        fprintf('  %-5s %4.1f dB: simulated %.3e, theory %.3e -> %s\n', modes{m}, x(k), r, th, verdict(pass));
    end
end

fprintf('\n=== TEST 3: same with fading (Rayleigh), one and two emitter antennas ===\n');
z = linspace(0, 40, 40001);
for nTx = 1:2
    P = params('QPSK', 5, nTx);
    for x = [10 20]
        g = 10^(x/10);
        if nTx == 1, pdf = exp(-z); else, pdf = 4*z.*exp(-2*z); end     % power of the fade, mean 1
        th = trapz(z, pdf.*(1-(1-Q(sqrt(g*z))).^2));
        r = quiet(P, x, 'rayleigh');
        pass = abs(r/th-1) < 0.25;  ok = ok && pass;
        fprintf('  %d antenna(s) %4.1f dB: simulated %.3e, theory %.3e -> %s\n', nTx, x, r, th, verdict(pass));
    end
end

fprintf('\n=== TEST 4: fading of a walking performer against theory ===\n');
P = params();  fd = P.speed*P.f_MHz*1e6/3e8;  n = 3e6;
g = abs(fading(n, 1e-3, fd, -Inf)).^2;
fprintf('  Doppler shift %.2f Hz, mean power %.3f (must be 1)\n', fd, mean(g));
for M = [10 20]
    rho = 10^(-M/20);  low = g < rho^2;
    th = 1 - exp(-rho^2);  sim = mean(low);
    dur = sum(low)/sum(diff([0 low])==1)*1e-3;  thd = (exp(rho^2)-1)/(rho*fd*sqrt(2*pi));
    pass = abs(sim/th-1) < 0.25 && abs(dur/thd-1) < 0.25;  ok = ok && pass;
    fprintf('  more than %d dB below average: %.3f %% of the time (theory %.3f %%), %.1f ms each (theory %.1f ms) -> %s\n', ...
        M, 100*sim, 100*th, 1e3*dur, 1e3*thd, verdict(pass));
end

fprintf('\n=== TEST 5: link budget by hand ===\n');
L = link_budget(P, 100, 0, -10.5);
hand = 10*log10(12.5) + 2.15 - (40+20*log10(540)-27.55) + 2.15 - 10.5;
pass = abs(L.prx-hand) < 1e-9;  ok = ok && pass;
fprintf('  100 m, body in average direction: %.1f dBm (by hand %.1f), noise %.1f dBm, Es/N0 %.1f dB -> %s\n', ...
    L.prx, hand, L.noise, L.snr, verdict(pass));
fprintf('\n=== TEST 6: a lost frame must hold few wrong bits (no catastrophic code) ===\n');
x = [6.5 6; 12 11];
for m = 1:2, for K = [5 7]
    P = params(modes{m}, K, 2);  N = 1000;  N0 = 10^(-x(m,(K==7)+1)/10);
    [x1,x2,s,b] = build_frame(N, P);
    t.h1 = ones(1,N);  t.h2 = ones(1,N);
    [y,Ne] = receive_frame(x1+x2+sqrt(N0/2)*(randn(size(x1))+1j*randn(size(x1))), P, N0, t);
    e = sum(fec_decode(demap_llr(y,P.bps,Ne),P) ~= b, 1);
    w = mean(e(e>0));  pass = w < 40;  ok = ok && pass;
    fprintf('  %-5s K=%d: %d lost frames of %d, %.1f wrong bits in each on average -> %s\n', modes{m}, K, sum(e>0), N, w, verdict(pass));
end, end
fprintf('\n=== TEST 7: HSP equaliser (real numbers, 32-bit) against complex double precision ===\n');
P = params('16QAM', 5, 2);  [x1,x2] = build_frame(20, P);
r = x1.*exp(1j*rand(1,20)) + 0.7*x2 + 0.2*[zeros(1,20); x1(1:end-1,:)] + 0.05*(randn(550,20)+1j*randn(550,20));
d = max(max(abs(equalise(r,P) - equalise_ref(r,P))));  pass = d < 1e-4;  ok = ok && pass;
fprintf('  largest difference on a symbol: %.1e -> %s\n', d, verdict(pass));
if ok, fprintf('\nALL TESTS PASSED\n'); else, fprintf('\nSOME TESTS FAILED\n'); end
end

function r = quiet(P, x, ch)
% symbol error rate without printing and without decoding
N = 4000;  N0 = 10^(-x/10);
[x1,x2,s] = build_frame(N, P);
if strcmp(ch,'awgn'), h1 = exp(2j*pi*rand(1,N)); h2 = exp(2j*pi*rand(1,N));
else, h1 = (randn(1,N)+1j*randn(1,N))/sqrt(2); h2 = (randn(1,N)+1j*randn(1,N))/sqrt(2); end
n = sqrt(N0/2)*(randn(size(x1))+1j*randn(size(x1)));
t.h1 = h1;  t.h2 = h2*(P.nTx==2);
[y,Ne] = receive_frame(h1.*x1+h2.*x2+n, P, N0, t);
sh = map_bits(double(demap_llr(y,P.bps,Ne)<0), P.bps);
r = mean(abs(sh(:)-s(:)) > 1e-6);
end
function v = verdict(p)
if p, v = 'OK'; else, v = 'FAILED'; end
end
