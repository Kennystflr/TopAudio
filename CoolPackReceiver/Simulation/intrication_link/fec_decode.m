function b = fec_decode(llr, P)
%FEC_DECODE  Viterbi decoder with soft inputs (llr > 0 means "bit 0 more likely").
T = trellis(P);  S = 2^(P.K-1);  L = P.nInfo;  N = size(llr,2);
x = zeros(P.nCoded, N);  x(P.perm,:) = llr;             % undo the interleaver
keep = repmat(P.punct(:), L/size(P.punct,2), 1) == 1;
y = zeros(2*L, N);  y(keep,:) = x(1:sum(keep),:);       % 0 = "erased", no opinion
metric = -1e9*ones(S, N);  metric(1,:) = 0;             % we know we start in state 0
choice = false(S, N, L);
for t = 1:L
    y1 = y(2*t-1,:);  y2 = y(2*t,:);
    m1 = metric(T.prev(:,1),:) + T.o1(:,1)*y1 + T.o2(:,1)*y2;
    m2 = metric(T.prev(:,2),:) + T.o1(:,2)*y1 + T.o2(:,2)*y2;
    c = m2 > m1;  choice(:,:,t) = c;
    metric = max(m1, m2);
end
b = zeros(L, N);  s = ones(1, N);  col = 0:N-1;         % we know we end in state 0
for t = L:-1:1                                          % walk back along the best path
    b(t,:) = T.bit(s);
    c = choice(:,:,t);
    k = c(s + col*S);
    s = T.prev(s + k*S);
end
end
