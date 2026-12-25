function W = sim_waveform(P, snrDB, N, opt)
%SIM_WAVEFORM  The real signals: four sub-carriers, two antennas, amplifier, echoes, pod ADC.
% Slower than sim_fer, but it shows what the hardware sees. N = number of frames.
% opt fields (1 = on): pa, echoes, image, adc, timing, cfo
sps = 8;  fs = sps*P.Rs;  span = 16;  h = rrc(P.rolloff, span, sps);
guard = span;                                                 % random symbols around each frame
fc = [-1.5 -0.5 0.5 1.5]*P.spacing;  want = 3;                % we listen to the third sub-carrier
nTot = (P.nSym + 2*guard)*sps + span*sps;
t = (0:nTot-1)'/fs;
X1 = zeros(nTot,N);  X2 = X1;
for c = 1:4
    [x1,x2,s,b] = build_frame(N, P);
    if c == want, S0 = s; B0 = b; end
    e = @() map_bits(double(rand(2*guard,N)>0.5),2)/sqrt(P.nTx);
    x1 = [e(); x1; e()];  x2 = [e(); x2; e()]*(P.nTx==2);
    osc = exp(2j*pi*fc(c)*t);
    X1 = X1 + shape(x1,h,sps,nTot).*osc;
    X2 = X2 + shape(x2,h,sps,nTot).*osc;
end
a = abs(X1(:,1)).^2;  W.papr = 10*log10(max(a)/mean(a));
if opt.pa                                                     % soft saturation (Rapp model, p = 2)
    X1 = amplifier(X1, P.paBackoff);  if P.nTx==2, X2 = amplifier(X2, P.paBackoff); end
end
W.txSignal = X1(:,1);  W.fs = fs;
% Channel: one independent set of echoes per antenna, steady average power
f = ifftshift((-floor(nTot/2):ceil(nTot/2)-1)')*fs/nTot;
Y = X1.*0;
for k = 1:P.nTx
    if opt.echoes, H = echo_response(f, P.delayRms, N); else, H = exp(2j*pi*rand(1,N)).*ones(nTot,1); end
    if k==1, X = X1; else, X = X2; end
    Y = Y + ifft(fft(X).*H);
end
pos = (guard + span)*sps + 1;                                  % guard symbols + delay of both filters
idx = pos + (0:P.nSym-1)'*sps;                                 % one sample per symbol
p = shape_rx(Y.*exp(-2j*pi*fc(want)*t), h);
p = mean(abs(p(idx,:)).^2, 1);                                 % power of the wanted symbols
N0 = 10^(-snrDB/10);
Y = Y./sqrt(p);                                                % the level is held steady: only the echoes' distortion is left
Y = Y + sqrt(N0/2)*(randn(size(Y)) + 1j*randn(size(Y)));       % unit-energy filter: N0 per symbol
% Pod: the wanted sub-carrier is brought to a low IF of half a spacing, not to zero
fif = P.spacing/2;
if opt.cfo, df = P.cfo*(2*rand(1,N)-1); else, df = zeros(1,N); end
Y = Y.*exp(-2j*pi*(fc(want)-fif)*t).*exp(2j*pi*t*df);
if opt.image, Y = Y + 10^(P.imageDB/20)*conj(Y); end           % I/Q imbalance: mirror sub-carrier
if opt.adc
    rmsv = sqrt(mean(abs(Y).^2,1)/2);  full = rmsv*10^(P.adcBackoff/20);
    q = 2*full/2^P.enob;
    clip = @(v) min(max(round(v./q).*q, -full), full);
    Y = clip(real(Y)) + 1j*clip(imag(Y));
end
Y = shape_rx(Y.*exp(-2j*pi*fif*t), h);                         % matched filter
if opt.timing                                                  % small timing error: interpolate
    d = P.timingErr*sps;  r = (1-d)*Y(idx,:) + d*Y(idx+1,:);
else
    r = Y(idx,:);
end
[y,Ne,Hh,errPlain] = receive_frame(r, P, N0, []);
W.y = y;  W.s = S0;
W.evm = sqrt(mean(abs(y(:)-S0(:)).^2));
bh = fec_decode(demap_llr(y,P.bps,Ne), P);
lost = any(bh~=B0,1);  W.fer = mean(lost);
% Same signal through the equaliser
re = r.*exp(-1j*((1:P.nSym)'*Hh.slope));
[ye,Nq] = equalise(re, P);
W.evmFrame = sqrt(mean(abs(y-S0).^2,1));  W.evmFrameEq = sqrt(mean(abs(ye-S0).^2,1));
bh = fec_decode(demap_llr(ye,P.bps,Nq), P);
lostEq = any(bh~=B0,1);  W.ferEq = mean(lostEq);
% The pod keeps the better of the two, judged on the known symbols only
nc = 4*(2*P.eqSide+1);  errEq = Nq(1,:)*(1 + nc/numel(P.iKnown));
use = errEq < errPlain;  W.used = mean(use);
W.ferAuto = mean(lostEq.*use + lost.*~use);
end

function y = shape(x, h, sps, nTot)
u = zeros(size(x,1)*sps, size(x,2));  u(1:sps:end,:) = x;
u = [u; zeros(nTot-size(u,1), size(x,2))];
y = filter(h, 1, u);
end
function y = shape_rx(x, h)
y = filter(h, 1, x);
end
function y = amplifier(x, backoff)
A = sqrt(mean(abs(x(:)).^2))*10^(backoff/20);
y = x./(1 + (abs(x)/A).^4).^(1/4);
end
function H = echo_response(f, tau, N)
% Six echoes with exponentially decreasing power, random phases. tau = rms spread.
n = 6;  k = (0:n-1)';  p = exp(-k);  p = p/sum(p);
d = k*tau/sqrt(sum(p.*k.^2) - sum(p.*k)^2);
g = sqrt(p).*exp(2j*pi*rand(n,N));
H = exp(-2j*pi*f*d')*g;
H = H./sqrt(mean(abs(H).^2,1));
end
