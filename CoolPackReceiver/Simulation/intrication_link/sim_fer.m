function R = sim_fer(P, snrDB, channel, receiver, nMax, nErrMax)
%SIM_FER  Lost frames against signal-to-noise ratio (symbol level, fast).
% channel  = 'awgn'      steady signal, noise only
%            'rayleigh'  each frame sees a new random fade
% receiver = 'ideal'     perfect knowledge of the channel, no imperfection
%            'real'      channel estimated from pilots, frequency error, EVM
% snrDB = average Es/N0 of one sub-carrier, all emitter antennas together.
if nargin < 6, nErrMax = 100; end
B = 250;                                                     % frames treated at once
for i = 1:numel(snrDB)
    N0 = 10^(-snrDB(i)/10);  nF = 0; eF = 0; eB = 0; raw = 0; nRaw = 0;
    while nF < nMax && eF < nErrMax
        [x1,x2,s,b] = build_frame(B, P);
        if strcmp(channel,'awgn')
            h1 = exp(2j*pi*rand(1,B));  h2 = exp(2j*pi*rand(1,B));
        else
            h1 = (randn(1,B)+1j*randn(1,B))/sqrt(2);  h2 = (randn(1,B)+1j*randn(1,B))/sqrt(2);
        end
        r = h1.*x1 + h2.*x2;
        noise = sqrt(N0/2)*(randn(size(r))+1j*randn(size(r)));
        if strcmp(receiver,'ideal')
            r = r + noise;
            t.h1 = h1;  t.h2 = h2*(P.nTx==2);
            [y,Ne] = receive_frame(r, P, N0, t);
        else
            level = sqrt(mean(abs(r).^2,1));
            r = r + P.evm*level.*(randn(size(r))+1j*randn(size(r)))/sqrt(2) + noise;
            f = P.cfo*(2*rand(1,B)-1);
            r = r.*exp(2j*pi*(1:P.nSym)'*f/P.Rs);
            [y,Ne] = receive_frame(r, P, N0, []);
        end
        llr = demap_llr(y, P.bps, Ne);
        bh  = fec_decode(llr, P);
        bad = bh ~= b;
        eF = eF + sum(any(bad,1));  eB = eB + sum(bad(:));  nF = nF + B;
        hard = map_bits(double(llr<0), P.bps);
        raw = raw + sum(abs(hard(:)-s(:))>1e-6);  nRaw = nRaw + numel(s);
    end
    R.snr(i) = snrDB(i);  R.fer(i) = eF/nF;  R.ber(i) = eB/(nF*P.nInfo);
    R.ser(i) = raw/nRaw;  R.frames(i) = nF;  R.lost(i) = eF;
    fprintf('  %-5s K=%d Tx=%d %-8s %-5s Es/N0 %5.1f dB | %6d frames, %5d lost | FER %.2e  BER %.2e  symbols wrong before decoding %.2e\n', ...
        P.mode, P.K, P.nTx, channel, receiver, snrDB(i), nF, eF, R.fer(i), R.ber(i), R.ser(i));
    if eF == 0, break, end                                   % nothing lost any more: higher levels are useless
end
end
