function L = link_budget(P, d_m, extraLoss_dB, body_dB)
%LINK_BUDGET  Received power and average Es/N0 of one sub-carrier.
% body_dB = effect of the body and of the pod's antenna together, against a dipole (negative).
fspl      = 20*log10(d_m) + 20*log10(P.f_MHz) - 27.55;       % free-space loss, dB
L.eirp    = 10*log10(P.erpTotal/4) + 2.15;                   % one of four sub-carriers, dBm
L.prx     = L.eirp - fspl - extraLoss_dB + 2.15 + body_dB;   % dBm
L.noise   = -174 + 10*log10(P.Rs) + P.NF;                    % dBm in the matched filter
L.snr     = L.prx - L.noise;                                 % average Es/N0, dB
L.fspl    = fspl;
end
