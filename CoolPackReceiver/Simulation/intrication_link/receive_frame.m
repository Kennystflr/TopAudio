function [y, N0eff, H, pilotErr] = receive_frame(r, P, N0, ideal)
%RECEIVE_FRAME  Channel and frequency estimation from known symbols, then Alamouti combining.
% r = received symbols (550 x N).  ideal = [] or struct with true h1, h2 (1 x N).
N = size(r,2);  R = reshape(r, 2, P.nPairs, N);
ref = known_pairs(P)/sqrt(P.nTx);
if isempty(ideal)
    H = estimate_h(R(:,P.iPre,:), ref(:,1:P.nPre), P);
    % Phase of every known pair against the first estimate -> frequency error
    s1 = ref(1,:).';  s2 = ref(2,:).';
    y1 = s1*H.h1 + s2*H.h2;   y2 = -conj(s2)*H.h1 + conj(s1)*H.h2;
    k = P.iKnown;  nk = numel(k);
    c = reshape(R(1,k,:),nk,N).*conj(y1) + reshape(R(2,k,:),nk,N).*conj(y2);
    c = [sum(c(1:P.nPre,:),1); c(P.nPre+1:end,:)];          % the preamble counts as one point
    t = [mean(2*P.iPre-0.5); 2*P.iPil-0.5];                  % time of each point, in symbols
    ph = unwrap(angle(c), [], 1);
    w = abs(c);  W = sum(w,1);  tm = sum(w.*t,1)./W;  pm = sum(w.*ph,1)./W;
    slope = sum(w.*(t-tm).*(ph-pm),1)./sum(w.*(t-tm).^2,1);  % straight-line fit, rad per symbol
    n = (1:P.nSym)';
    R = reshape(r.*exp(-1j*(n*slope)), 2, P.nPairs, N);
    H = estimate_h(R(:,k,:), ref, P);                        % second estimate, with every known pair
    H.slope = slope;
else
    H = ideal;
end
g = 1/sqrt(P.nTx);  h1 = g*H.h1;  h2 = g*H.h2;
G = abs(h1).^2 + abs(h2).^2;                                 % the two paths add up: diversity
r1 = reshape(R(1,P.iData,:), P.nData, N);  r2 = reshape(R(2,P.iData,:), P.nData, N);
y = zeros(2*P.nData, N);
y(1:2:end,:) = (conj(h1).*r1 + h2.*conj(r2))./G;
y(2:2:end,:) = (conj(h2).*r1 - h1.*conj(r2))./G;
N0eff = repmat(N0./G, 2*P.nData, 1);
% Error left on the known symbols: used to choose between this result and the equaliser
kn = P.iKnown;  k1 = reshape(R(1,kn,:), numel(kn), N);  k2 = reshape(R(2,kn,:), numel(kn), N);
e1 = (conj(h1).*k1 + h2.*conj(k2))./G - ref(1,:).'*sqrt(P.nTx);
e2 = (conj(h2).*k1 - h1.*conj(k2))./G - ref(2,:).'*sqrt(P.nTx);
if P.nTx == 1, e2 = 0*e2; end
pilotErr = (sum(abs(e1).^2,1) + sum(abs(e2).^2,1))/(numel(kn)*P.nTx);
end

function H = estimate_h(R, ref, P)
% Least squares on known pairs
n = size(ref,2);  N = size(R,3);
s1 = ref(1,:).';  s2 = ref(2,:).';  E = sum(abs(s1).^2 + abs(s2).^2);
r1 = reshape(R(1,:,:), n, N);  r2 = reshape(R(2,:,:), n, N);
H.h1 = sum(r1.*conj(s1) - r2.*s2, 1)/E;
H.h2 = sum(r1.*conj(s2) + r2.*s1, 1)/E;
if P.nTx == 1, H.h2 = zeros(1,N); end
end
