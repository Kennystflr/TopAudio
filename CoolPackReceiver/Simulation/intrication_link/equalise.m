function [y, N0eff] = equalise(r, P)
%EQUALISE  Undo the echoes, written the way the pod's HSP would do it.
% r = received symbols after frequency correction (550 x N).
% Only real matrices in 32-bit floats, the format of the HSP library.
% Each pair of data symbols is rebuilt from its own pair of received symbols and P.eqSide
% pairs on each side. Real and imaginary parts are separate inputs, so the conjugates sent
% by Alamouti need no special treatment.
%   Pass 1: weights learned on the 41 known pairs (least squares).
%   Pass 2: the symbols just found are used as extra known pairs: 275 instead of 41.
if P.nTx == 1, [y, N0eff] = equalise_ref(r, P); return, end
N = size(r,2);  w = 2*(2*P.eqSide+1);  nc = 2*w;           % nc real weights per output
R = single([zeros(2*P.eqSide,N); r; zeros(2*P.eqSide,N)]);
at = 2*(0:P.nPairs-1)' + (1:w);
k = known_pairs(P);  D = single([real(k.') imag(k.')]);    % wanted outputs: Re s1, Re s2, Im s1, Im s2
y = zeros(2*P.nData, N);  N0eff = y;
for n = 1:N
    x = R(:,n);  X = x(at);  X = [real(X) imag(X)];
    A = X(P.iKnown,:);
    [Wt, v] = learn(A, D, P.eqRidge);
    if P.eqPasses == 2
        T = zeros(P.nPairs, 4, 'single');
        T(P.iKnown,:) = D;  T(P.iData,:) = slice(X(P.iData,:)*Wt, P.bps);
        [Wt, v] = learn(X, T, P.eqRidge*numel(P.iKnown)/P.nPairs);
    end
    z = double(X(P.iData,:)*Wt);
    y(1:2:end,n) = z(:,1) + 1j*z(:,3);  y(2:2:end,n) = z(:,2) + 1j*z(:,4);
    N0eff(:,n) = v;
end
end

function [Wt, v] = learn(A, D, ridge)
G = A'*A;  nc = size(G,1);                                 % 12 x 12, or 20 x 20 with a wider window
G = G + ridge*trace(G)/nc*eye(nc,'single');                % keeps the weights small when noise is high
Wt = G\(A'*D);
E = A*Wt - D;
v = double(sum(E(:).^2)/(2*max(size(A,1)-nc,1)));          % error left, used to weight the soft bits
end
function s = slice(z, bps)
if bps == 2, s = sign(z)/sqrt(single(2)); return, end      % QPSK
s = (2*min(max(round((z*sqrt(single(10))+3)/2),0),3)-3)/sqrt(single(10));   % 16-QAM levels
end
