function s = map_bits(c, bps)
%MAP_BITS  Bits to QPSK or 16-QAM symbols (Gray mapping, average power 1).
if bps == 2
    s = ((1-2*c(1:2:end,:)) + 1j*(1-2*c(2:2:end,:)))/sqrt(2);
else
    s = ((1-2*c(1:4:end,:)).*(1+2*c(3:4:end,:)) + ...
      1j*(1-2*c(2:4:end,:)).*(1+2*c(4:4:end,:)))/sqrt(10);
end
end
