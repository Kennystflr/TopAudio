function S = sim_show(P, meanSnr_dB, ferCurve, minutes, KdB)
%SIM_SHOW  A performer walks for some minutes at a fixed average signal level.
% Every 1 ms frame is kept or lost according to its own fade. A cut also lasts until the
% codec can restart (next 10 ms group). This is the test written in LNK-2 and LNK-3.
n  = round(minutes*60/P.Tframe);
fd = P.speed*P.f_MHz*1e6/3e8;                                % Doppler shift, Hz
g  = abs(fading(n, P.Tframe, fd, KdB)).^2;
if P.nTx == 2, g = (g + abs(fading(n, P.Tframe, fd, KdB)).^2)/2; end
snr  = meanSnr_dB + 10*log10(g);
lost = rand(1,n) < fer_lookup(ferCurve, snr);
% extend each loss to the end of its 10 ms group (codec restart)
grp = 10;  m = floor(n/grp)*grp;  L = reshape(lost(1:m), grp, []);
mute = cumsum(L,1) > 0;  mute = mute(:)';
d = diff([0 mute 0]);  a = find(d==1);  b = find(d==-1);  len = (b-a)*P.Tframe;
S.lostFrames = sum(lost);  S.frames = n;
S.cuts = numel(a);  S.silence = sum(len);  S.longest = max([len 0]);
S.t = (1:m)*P.Tframe;  S.snr = snr(1:m);  S.mute = mute;
end
