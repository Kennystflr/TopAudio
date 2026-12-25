function c = fec_encode(b, P)
%FEC_ENCODE  Convolutional code, puncturing, interleaving. One column = one frame.
b(end-P.K+2:end,:) = 0;                    % closing zeros: the code ends in state 0
c1 = mod(filter(P.gen(1,:), 1, b), 2);
c2 = mod(filter(P.gen(2,:), 1, b), 2);
[L,N] = size(b);
all2 = zeros(2*L, N);  all2(1:2:end,:) = c1;  all2(2:2:end,:) = c2;
keep = repmat(P.punct(:), L/size(P.punct,2), 1) == 1;
c = zeros(P.nCoded, N);                    % unused positions stay at 0
c(1:sum(keep),:) = all2(keep,:);
c = c(P.perm,:);
end
