function main(quality)
%MAIN  Intrication radio link: runs every simulation, prints a trace, draws six figures.
%   main           a few minutes, good enough to look around
%   main('full')   many more frames, for numbers you want to quote
% Written for GNU Octave, no package needed. Everything can be changed in params.m.
if nargin < 1, quality = 'quick'; end
if strcmp(quality,'full'), nMax = 20000; nWave = 200; nCheck = 12; else, nMax = 4000; nWave = 40; nCheck = 2; end
if exist('trace.txt','file'), delete('trace.txt'); end
if exist('OCTAVE_VERSION','builtin'), rand('twister',1); randn('twister',2); else, rng(1); end   % same draws every time
diary('trace.txt');
fprintf('INTRICATION LINK MODEL, quality "%s", %s\n', quality, version);
C = [0 0.30 0.60; 0.80 0.35 0];                      % blue, orange
modes = {'QPSK','16QAM'};

% ---------------------------------------------------------------- 1. checks
test_model();

% ----------------------------------------------------------- 2. link budget
fprintf('\n=== LINK BUDGET, one sub-carrier ===\n');
P = params();
bodies = {'average direction (ECC 286)', -10.5; 'study: 15 dB body, 10 dB antenna', -25-2.15; 'worst direction (ECC 286)', -34.6};
places = {'100 m open air', 100, 0; '30 m, 10 dB of walls', 30, 10};
for a = 1:2, for b = 1:3
    L = link_budget(P, places{a,2}, places{a,3}, bodies{b,2});
    SNR0(a,b) = L.snr;
    fprintf('  %-21s %-33s path loss %.1f dB, received %.1f dBm, noise %.1f dBm, Es/N0 %.1f dB\n', ...
        places{a,1}, bodies{b,1}, L.fspl, L.prx, L.noise, L.snr);
end, end

% ------------------------------------------------- 3. steady signal: sensitivity
fprintf('\n=== LOST FRAMES, STEADY SIGNAL ===\n');
grid_ = {5:0.5:12, 9:0.5:17};
f2 = fig();
for m = 1:2
    subplot(1,2,m);  leg = {};
    for K = [5 7]
        P = params(modes{m}, K, 2);
        A = sim_fer(P, grid_{m}, 'awgn', 'ideal', nMax);
        B = sim_fer(P, grid_{m}, 'awgn', 'real',  nMax);
        curve{m,(K==7)+1} = B;
        i = snr_for(A,1e-2);  r2 = snr_for(B,1e-2);  r = snr_for(B,1e-3);  need(m,(K==7)+1) = r;  need2(m,(K==7)+1) = r2;
        L = link_budget(P,100,0,0);
        fprintf('  >> %s K=%d: 1 %% lost at %.1f dB (ideal receiver) or %.1f dB (real one, %.1f dB worse). 0.1 %% lost at %.1f dB, that is %.1f dBm\n', ...
            modes{m}, K, i, r2, r2-i, r, L.noise+r);
        c = C((K==7)+1,:);
        okA = A.fer>0;  okB = B.fer>0;
        semilogy(A.snr(okA), A.fer(okA), '--', 'Color', c, 'LineWidth', 1);  hold on
        if K==5, mk='o'; else, mk='s'; end
        semilogy(B.snr(okB), B.fer(okB), ['-' mk], 'Color', c, 'LineWidth', 1.5, 'MarkerSize', 4);
        leg = [leg, {sprintf('K=%d ideal',K), sprintf('K=%d real',K)}];
    end
    ylim([1e-4 1]);  grid on;  xlabel('Signal-to-noise ratio E_s/N_0 (dB)');  ylabel('Share of frames lost');
    title(sprintf('%s, steady signal', modes{m}));  legend(leg, 'Location', 'southwest');
end
save_fig(f2, 'fig2_steady_signal.png');

% ------------------------------------------------------ 4. fading, 1 or 2 antennas
fprintf('\n=== LOST FRAMES WITH FADING, one or two emitter antennas (K = 5) ===\n');
f3 = fig();
for m = 1:2
    subplot(1,2,m);
    for nTx = 1:2
        P = params(modes{m}, 5, nTx);
        R = sim_fer(P, 10:5:40, 'rayleigh', 'real', nMax);  g = R.fer > 0;
        if nTx==1, mk='o'; else, mk='s'; end
        semilogy(R.snr(g), R.fer(g), ['-' mk], 'Color', C(nTx,:), 'LineWidth', 1.5, 'MarkerSize', 5);  hold on
    end
    ylim([1e-4 1]);  grid on;  xlabel('Average signal-to-noise ratio (dB)');  ylabel('Share of frames lost');
    title(sprintf('%s, fading', modes{m}));  legend('1 emitter antenna','2 antennas, Alamouti','Location','southwest');
end
save_fig(f3, 'fig3_fading.png');

% ------------------------------------------------------------- 5. real waveforms
fprintf('\n=== WAVEFORMS: error added by each imperfection (16-QAM, no noise, median frame) ===\n');
names = {'pa','echoes','image','adc','timing','cfo'};  P = params('16QAM', 5, 2);
off = cell2struct(num2cell(zeros(1,6)), names, 2);  on = cell2struct(num2cell(ones(1,6)), names, 2);
clean = on;  clean.echoes = 0;                               % everything except the echoes
W = sim_waveform(P, 100, nWave, off);
fprintf('  filters and neighbouring sub-carriers only: EVM %.1f %%\n', 100*median(W.evmFrame));
for k = 1:6
    o = off;  o.(names{k}) = 1;  W = sim_waveform(P, 100, nWave, o);
    fprintf('  + %-7s: EVM %.1f %%\n', names{k}, 100*median(W.evmFrame));
end
W = sim_waveform(P, 100, nWave, clean);
fprintf('  all together without echoes: EVM %.1f %% (target of the study: 5 %%), signal peaks %.1f dB above average\n', 100*median(W.evmFrame), W.papr);
f1 = fig();
subplot(1,3,1);
[f,a] = spectrum(W.txSignal, W.fs);  plot(f/1e6, a, 'Color', C(1,:), 'LineWidth', 1);  hold on
plot([-1.32 -1.32 NaN 1.32 1.32], [-60 5 NaN -60 5], 'k:');  ylim([-60 5]);  xlim([-2.2 2.2]);  grid on
xlabel('Distance from slot centre (MHz)');  ylabel('Level (dB)');  title('Emitter: four sub-carriers');
P.delayRms = 200e-9;  tt = {'16-QAM, no echoes','16-QAM, 200 ns of echoes'};
for k = 1:2
    if k == 1, o = clean; else, o = on; end
    W = sim_waveform(P, need(2,1)+10, 1, o);
    subplot(1,3,1+k);  plot(real(W.y), imag(W.y), '.', 'Color', C(1,:), 'MarkerSize', 6);  hold on
    plot(real(W.s), imag(W.s), '+', 'Color', C(2,:), 'MarkerSize', 7, 'LineWidth', 1.5);
    axis([-1.6 1.6 -1.6 1.6]);  axis square;  grid on;  xlabel('I');  ylabel('Q');  title(tt{k});
end
save_fig(f1, 'fig1_waveforms.png');

fprintf('\n=== CHECK: complete waveform against the fast model, no echoes ===\n');
for m = 1:2
    P = params(modes{m}, 5, 2);  e = 0;
    for k = 1:nCheck, W = sim_waveform(P, need2(m,1), 250, clean);  e = e + W.fer/nCheck;  end
    fprintf('  %-5s at %.1f dB: waveform loses %.2f %% of the frames, fast model 1.00 %%\n', modes{m}, need2(m,1), 100*e);
end

fprintf('\n=== ECHOES: frames lost although the signal is 10 dB above the limit (K = 5) ===\n');
fprintf('  "chosen": for each frame the pod keeps the equaliser only if it does better on the known symbols.\n');
spread = [0 50 100 200 400 1000];  f5 = fig();
for m = 1:2
    subplot(1,2,m);
    for nTx = 1:2
        P = params(modes{m}, 5, nTx);  F = zeros(3,numel(spread));
        for k = 1:numel(spread)
            P.delayRms = spread(k)*1e-9;
            for j = 1:nCheck, W = sim_waveform(P, need(m,1)+10, 250, on);  F(:,k) = F(:,k) + [W.fer; W.ferEq; W.ferAuto]/nCheck;  end
            fprintf('  %-5s Tx=%d echo spread %4d ns: %6.2f %% lost without equaliser, %6.2f %% with, %6.2f %% chosen\n', modes{m}, nTx, spread(k), 100*F(:,k));
        end
        if nTx == 2
            low = 0.5/(250*nCheck);                          % "nothing lost" is drawn at the bottom
            semilogy(spread, max(F(1,:),low), '-o', 'Color', C(1,:), 'LineWidth', 1.5);  hold on
            semilogy(spread, max(F(3,:),low), '-s', 'Color', C(2,:), 'LineWidth', 1.5);
        end
    end
    ylim([1e-4 1]);  grid on;  xlabel('Echo spread, rms (ns). Lowest points: nothing lost');  ylabel('Share of frames lost');
    title(sprintf('%s, two antennas, 10 dB of margin', modes{m}));  legend('no equaliser','equaliser, chosen per frame','Location','southeast');
end
save_fig(f5, 'fig5_echoes.png');
fprintf('  Weak signal, no echoes (level where the plain receiver loses 1 %%): the equaliser costs something\n');
for m = 1:2
    P = params(modes{m}, 5, 2);  F = [0; 0; 0];
    for j = 1:nCheck, W = sim_waveform(P, need2(m,1), 250, clean);  F = F + [W.fer; W.ferEq; W.ferAuto]/nCheck;  end
    fprintf('  %-5s %6.2f %% lost without equaliser, %6.2f %% with, %6.2f %% chosen\n', modes{m}, 100*F);
end
fprintf('  Does more power help? 16-QAM, two antennas, 200 ns of echoes:\n');
P = params('16QAM', 5, 2);  P.delayRms = 200e-9;
for up = [5 10 20 30]
    F = [0; 0; 0];
    for j = 1:nCheck, W = sim_waveform(P, need(2,1)+up, 250, on);  F = F + [W.fer; W.ferEq; W.ferAuto]/nCheck;  end
    fprintf('  %2d dB above the limit: %6.2f %% lost without equaliser, %6.2f %% with, %6.2f %% chosen\n', up, 100*F);
end
fprintf('\n=== EQUALISER ON THE HSP: estimated load ===\n');
hsp_cost(params('QPSK', 5, 2));

% ----------------------------------------------------------------- 6. range
f4 = fig();  d = logspace(0.5, 2.7, 200);  sty = {'-','--',':'};
P = params();
for b = 1:3
    L = link_budget(P, d, 0, bodies{b,2});  semilogx(d, L.prx, sty{b}, 'Color', C(1,:), 'LineWidth', 1.5);  hold on
end
s1 = L.noise + need(1,1);  s2 = L.noise + need(2,1);
semilogx(d, s1*ones(size(d)), '-', 'Color', C(2,:), 'LineWidth', 1.5);  semilogx(d, s2*ones(size(d)), '--', 'Color', C(2,:), 'LineWidth', 1.5);
grid on;  xlim([3 500]);  xlabel('Distance in open air (m)');  ylabel('Average received level (dBm)');  title('Received level against distance');
ylim([-120 -20]);
text(12, -36, 'body: average direction');  text(12, -56, 'body: study assumption');  text(5, -72, 'body: worst direction');
text(3.4, s1-4, 'below this line QPSK stops');  text(3.4, s2+4, 'below this line 16-QAM stops');
save_fig(f4, 'fig4_range.png');

% ------------------------------------------------------- 7. a 30-minute show
fprintf('\n=== A 30-MINUTE SHOW (test of LNK-2 and LNK-3), performer walking, K = 5 ===\n');
fprintf('  Fades only: the distortion by echoes seen above comes on top.\n');
fprintf('  %-22s %-34s %-5s %-3s %-9s %8s %9s %9s %9s\n','place','body','mode','Tx','fading','margin','cuts','silence','longest');
f6 = fig();  mins = 30;
for a = 1:2, for b = 1:3, for m = 1:2, for nTx = 1:2, for fad = 1:2
    if a == 2 && b ~= 3, continue, end                           % the two places are nearly the same
    if fad == 1, K = -Inf; fn = 'echoes'; else, K = 6; fn = 'direct'; end
    P = params(modes{m}, 5, nTx);
    S = sim_show(P, SNR0(a,b), curve{m,1}, mins, K);
    fprintf('  %-22s %-34s %-5s %-3d %-9s %5.1f dB %9d %7.2f s %6.0f ms\n', places{a,1}, bodies{b,1}, modes{m}, nTx, fn, ...
        SNR0(a,b)-need(m,1), S.cuts, S.silence, 1e3*S.longest);
    if a==1 && b==2 && m==1 && fad==1
        subplot(2,1,nTx);  k = 1:20000;  plot(S.t(k), S.snr(k), 'Color', C(1,:), 'LineWidth', 1);  hold on
        z = S.snr(k);  z(~S.mute(k)) = NaN;  plot(S.t(k), z, '.', 'Color', C(2,:), 'MarkerSize', 8);
        plot([0 20], need(1,1)*[1 1], 'k:', 'LineWidth', 1);  ylim([0 45]);  grid on
        ylabel('E_s/N_0 (dB)');  title(sprintf('%d emitter antenna(s): %d cuts in %d min', nTx, S.cuts, mins));
    end
end, end, end, end, end
subplot(2,1,2);  xlabel('Time (s)');
save_fig(f6, 'fig6_show.png');
fprintf('\nDone. Figures and trace.txt are in %s\n', pwd);
diary off
end

function x = snr_for(R, target)
% Signal-to-noise ratio giving the wanted loss, read on the simulated curve
g = R.fer > 0;  y = log10(R.fer(g));  s = R.snr(g);  t = log10(target);
i = find(y <= t, 1);
if isempty(i), x = NaN; elseif i == 1, x = s(1); else
    x = s(i-1) + (t-y(i-1))*(s(i)-s(i-1))/(y(i)-y(i-1)); end
end
function [f,a] = spectrum(x, fs)
n = 512;  w = 0.5-0.5*cos(2*pi*(0:n-1)'/n);  a = zeros(n,1);
for k = 1:floor(numel(x)/n*2)-1, i = (k-1)*n/2; a = a + abs(fft(x(i+(1:n)).*w)).^2; end
a = fftshift(a);  a = 10*log10(a/max(a));  f = (-n/2:n/2-1)'*fs/n;
end
function f = fig()
if exist('OCTAVE_VERSION','builtin'), f = figure('visible','off'); else, f = figure; end
end
function save_fig(f, name)
if exist('OCTAVE_VERSION','builtin')                         % Octave draws the titles too high
    ax = findobj(f, 'type', 'axes', '-not', 'tag', 'legend');
    for k = 1:numel(ax), p = get(ax(k),'position'); set(ax(k),'position',[p(1) p(2)+0.02 p(3) p(4)*0.9]); end
end
set(f, 'PaperUnits', 'inches', 'PaperPosition', [0 0 10 4.4]);
print(f, '-dpng', '-r130', name);
end
