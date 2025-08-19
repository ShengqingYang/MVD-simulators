function [Pr, Pl, Pc] = get_load_power(Vrms, Irms, Q)
Q = real(Q);
if Q >= 1
    Q = 1;
elseif Q <= -1
    Q = -1;
end
 S = sqrt(3) * Vrms * Irms;
 Pr = S * Q;
 % Pl = S * sin(acos(Q));
 % Pc = 0;
 Pl = S / 2 + S * sin(acos(Q)) / 2;
 Pc = S / 2 - S * sin(acos(Q)) / 2;
end