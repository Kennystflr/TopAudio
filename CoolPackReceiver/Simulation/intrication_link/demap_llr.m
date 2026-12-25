function llr = demap_llr(y, bps, N0)
%DEMAP_LLR  Symbols to soft bits. N0 = noise power on each symbol (same size as y or scalar).
if isscalar(N0), N0 = N0*ones(size(y)); end
if bps == 2
    llr = zeros(2*size(y,1), size(y,2));
    llr(1:2:end,:) = 2*sqrt(2)*real(y)./N0;
    llr(2:2:end,:) = 2*sqrt(2)*imag(y)./N0;
else
    llr = zeros(4*size(y,1), size(y,2));
    for k = 1:2
        if k == 1, x = sqrt(10)*real(y); else, x = sqrt(10)*imag(y); end
        a = abs(x);
        big = a > 2;
        l = 4*x;  l(big) = 8*x(big) - 8*sign(x(big));
        llr(k:4:end,:)   = l./(10*N0);          % sign bit
        llr(k+2:4:end,:) = (8 - 4*a)./(10*N0);  % amplitude bit
    end
end
end
