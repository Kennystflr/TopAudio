function [y, N0eff] = equalise_ref(r, P)
%EQUALISE_REF  First pass of the equaliser with complex numbers and double precision (reference).
% r = received symbols after frequency correction (550 x N).
% Each pair of data symbols is rebuilt from 6 received symbols (its own pair, the pair before
% and the pair after) and from their conjugates, because Alamouti sends conjugates.
% The 12 weights are the least-squares solution on the 41 known pairs.
N = size(r,2);  w = 6;
if P.nTx == 2, nc = 2*w; else, nc = w; end                 % no conjugates needed with one antenna
R = [zeros(2,N); r; zeros(2,N)];
at = 2*(0:P.nPairs-1)' + (1:w);                            % the 6 positions used for each pair
ref = known_pairs(P);
if P.nTx == 1, ref(2,:) = -conj(ref(2,:)); end             % what antenna 1 really sends
y = zeros(2*P.nData, N);  N0eff = y;
for n = 1:N
    x = R(:,n);  X = x(at);
    if P.nTx == 2, X = [X conj(X)]; end
    A = X(P.iKnown,:);  B = ref.';
    ridge = P.eqRidge*real(trace(A'*A))/nc;                % keeps the weights small when noise is high
    W = (A'*A + ridge*eye(nc))\(A'*B);
    e = A*W - B;
    v = sum(abs(e(:)).^2)/(2*max(numel(P.iKnown)-nc,1));   % error left, used to weight the soft bits
    z = X(P.iData,:)*W;
    if P.nTx == 1, z(:,2) = -conj(z(:,2)); end
    y(1:2:end,n) = z(:,1);  y(2:2:end,n) = z(:,2);  N0eff(:,n) = v;
end
end
