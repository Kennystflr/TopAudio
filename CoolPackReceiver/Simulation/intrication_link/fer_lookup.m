function f = fer_lookup(C, snr)
%FER_LOOKUP  Read a simulated FER curve; above the last point, prolong its last slope.
ok = C.fer > 0;  x = C.snr(ok);  y = log10(C.fer(ok));
f = interp1(x, y, min(max(snr, x(1)), x(end)));
up = snr > x(end);
slope = min((y(end)-y(end-1))/(x(end)-x(end-1)), -0.5);
f(up) = y(end) + slope*(snr(up)-x(end));
f = 10.^f;  f(snr < x(1)) = 1;
end
