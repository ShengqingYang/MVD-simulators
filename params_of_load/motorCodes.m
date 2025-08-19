% 定义电机参数
P = 4; % 极对数
f = 50; % 电源[频率](https://geek.csdn.net/educolumn/0107aff6559db6ae81100d4beedc65af?spm=1055.2569.3001.10083)
V = 220; % 电源电压
R1 = 1.2; % 定子电阻
X1 = 2.5; % 定子电抗
Xm = 26.3; % 磁阻抗
R2 = 0.8; % 转子电阻
X2 = 1.8; % 转子电抗
s = 0:0.01:1; % 转速范围

% 计算电机参数
w_s = 2 * pi * f / P; % [同步](https://geek.csdn.net/educolumn/2916bbbee01109d1f65d9416147a79f5?spm=1055.2569.3001.10083)转速
Z1 = R1 + X1 * 1i; % 定子阻抗
Z2 = R2 + X2 * 1i; % 转子阻抗
Zm = Xm * 1i; % 磁阻抗
Z = Z1 + Zm; % 总阻抗
I1 = V / Z; % 定子电流
I2 = V / (Z2 + Zm); % 转子电流
Ia = I1 * exp(1i * 0); % A相电流
Ib = I1 * exp(-1i * 2 * pi / 3); % B相电流
Ic = I1 * exp(1i * 2 * pi / 3); % C相电流

% 计算转矩和效率
Te = (3 * abs(I2) ^ 2 * R2 / s) / (w_s * (Z1 + (Z2 + Zm) / (s))); % 电磁转矩
Pout = Te .* s * w_s; % 输出功率
Pin = 3 * V * abs(Ia) .* s; % 输入功率
eff = Pout ./ Pin; % 效率

% 绘制转矩-转速曲线和效率-转速曲线
figure;
plot(s, Te);
xlabel('转速比');
ylabel('电磁转矩(N.m)');
title('三相异步电动机转矩-转速曲线');
figure;
plot(s, eff);
xlabel('转速比');
ylabel('效率');
title('三相异步电动机效率-转速曲线');
