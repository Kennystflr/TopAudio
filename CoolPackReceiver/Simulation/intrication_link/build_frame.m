function [tx1, tx2, s, b] = build_frame(N, P)
%BUILD_FRAME  N random frames, ready for the two emitter antennas (550 symbols x N).
% s = data symbols before Alamouti coding, b = information bits.
b = double(rand(P.nInfo, N) > 0.5);  b(end-P.K+2:end,:) = 0;
s = map_bits(fec_encode(b,P), P.bps);
A = zeros(2, P.nPairs, N);
A(:,P.iKnown,:) = repmat(known_pairs(P), [1 1 N]);
A(:,P.iData,:)  = reshape(s, 2, P.nData, N);
% Alamouti:   antenna 1 sends s1, then -conj(s2)
%             antenna 2 sends s2, then  conj(s1)
a1 = zeros(size(A));  a2 = a1;
a1(1,:,:) = A(1,:,:);   a1(2,:,:) = -conj(A(2,:,:));
a2(1,:,:) = A(2,:,:);   a2(2,:,:) =  conj(A(1,:,:));
g = 1/sqrt(P.nTx);                                  % the total power stays the same
tx1 = g*reshape(a1, P.nSym, N);
tx2 = g*reshape(a2, P.nSym, N)*(P.nTx == 2);        % antenna 2 silent if nTx = 1
end
