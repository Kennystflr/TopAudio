function s = known_pairs(P)
%KNOWN_PAIRS  Reference QPSK symbols sent in the preamble and the pilots (2 x number of pairs).
n = 2*numel(P.iKnown);
x = zeros(2*n,1);  reg = [1 0 1 1 0 0 1 1 1];       % small shift register, always the same
for k = 1:2*n
    x(k) = reg(end);  reg = [xor(reg(5),reg(9)) reg(1:8)];
end
s = reshape(map_bits(x,2), 2, []);
end
