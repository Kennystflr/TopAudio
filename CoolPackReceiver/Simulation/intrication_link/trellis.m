function T = trellis(P)
%TRELLIS  Tables used by the Viterbi decoder.
% State = the last K-1 bits, most recent bit first.
K = P.K;  S = 2^(K-1);  n = (0:S-1)';
w = 2.^(K-1:-1:0);
for j = 1:2                                % the two ways of reaching state n
    r = 2*n + (j-1);                       % register content before the shift
    T.prev(:,j) = mod(r, S) + 1;           % state we come from
    T.bit = floor(r/S);                    % input bit (same for both ways)
    B = mod(floor(r*(1./w)), 2);           % register written in binary
    T.o1(:,j) = 1 - 2*mod(B*P.gen(1,:)', 2);   % expected outputs, as +1 / -1
    T.o2(:,j) = 1 - 2*mod(B*P.gen(2,:)', 2);
end
end
