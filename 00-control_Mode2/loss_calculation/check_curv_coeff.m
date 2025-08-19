function check_curv_coeff(p)
x = 0:0.01:6000;
if p(end) == 0
    y = p(1) * x + p(2) * x .^ (1 / 2) + p(3) * x .^ (1 / 3) + p(4) * x .^ (1 / 4);
elseif p(end) == 1
    y = p(1) * x .^ (1 / 2) + p(2) * x + p(3) * x .^ (2) + p(4) * x .^ (3);
elseif p(end) == 2
    y = p(1) * x + p(2) * x .^ (1 / 2) + p(3) * x .^ (1 / 3) + p(4) * x .^ (1 / 4) + p(5) * x .^ (1 / 5);
else
    y = zeros(size(x));
end
for i = 1:length(x)
    if y(i) < 0
        y(i) = 0;
    end
end
% figure;
plot(x, y);
grid on;
xlabel("Current [A]");
end