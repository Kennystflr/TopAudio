function h = fading(n, dt, fd, KdB)
%FADING  Slow fading seen by a walking performer: n samples, one every dt seconds.
% Sum of 24 waves from random directions. fd = speed * frequency / c.
% KdB = power of the direct path over the echoes; -Inf = no direct path (Rayleigh).
M = 24;  t = (0:n-1)*dt;  h = zeros(1,n);
for m = 1:M
    a = 2*pi*(m - 1 + rand)/M;
    h = h + exp(1j*(2*pi*fd*cos(a)*t + 2*pi*rand));
end
h = h/sqrt(M);
if KdB > -Inf
    K = 10^(KdB/10);
    h = sqrt(K/(K+1))*exp(1j*(2*pi*fd*cos(2*pi*rand)*t + 2*pi*rand)) + h/sqrt(K+1);
end
end
