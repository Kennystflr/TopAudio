function h = rrc(rolloff, span, sps)
%RRC  Root-raised-cosine filter, "span" symbols long, unit energy.
t = (-span/2*sps:span/2*sps)'/sps;  a = rolloff;  h = zeros(size(t));
for k = 1:numel(t)
    x = t(k);
    if abs(x) < 1e-9
        h(k) = 1 - a + 4*a/pi;
    elseif abs(abs(4*a*x) - 1) < 1e-9
        h(k) = a/sqrt(2)*((1+2/pi)*sin(pi/(4*a)) + (1-2/pi)*cos(pi/(4*a)));
    else
        h(k) = (sin(pi*x*(1-a)) + 4*a*x*cos(pi*x*(1+a)))/(pi*x*(1-(4*a*x)^2));
    end
end
h = h/sqrt(sum(h.^2));
end
