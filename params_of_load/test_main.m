clc;
clear;
close all;
%%
ratedVoltage          = 6.6e3;
ratedCurrent          = 560;
loadingPercentage     = 0.1:0.01:1;
outputFreq            = 50;
%%
istDrehszahl          = zeros(size(0.1:0.01:1));
curr                  = zeros(size(0.1:0.01:1));
actualPowerFactor     = zeros(size(0.1:0.01:1));
efficiency            = zeros(size(0.1:0.01:1));
%%
for i = 1 : length(loadingPercentage)
  [a, v, performanceVector] = load_params_calc(ratedVoltage, ratedCurrent, loadingPercentage(i), outputFreq);
  istDrehszahl(i)           = performanceVector(1);
  curr(i)                   = performanceVector(2);
  actualPowerFactor(i)      = performanceVector(3);
  efficiency(i)             = performanceVector(4);
end

loadingPercentage = loadingPercentage * 1e2;
figure;
sgtitle("Characteristic curves of motor model", "FontWeight", "bold");
subplot(2, 2, 1)
plot(loadingPercentage, istDrehszahl);
grid on;
title("Rotate speed");
xlabel("loading percentage [%]");
xlim([loadingPercentage(1), loadingPercentage(end)]);
ylabel("min^-^1");
subplot(2, 2, 2)
plot(loadingPercentage, curr);
grid on;
title("Current");
xlabel("loading percentage [%]");
xlim([loadingPercentage(1), loadingPercentage(end)]);
ylabel("Amplitude [A]");
subplot(2, 2, 3)
plot(loadingPercentage, actualPowerFactor);
grid on;
title("Power factor");
xlabel("loading percentage [%]");
xlim([loadingPercentage(1), loadingPercentage(end)]);
subplot(2, 2, 4)
plot(loadingPercentage, efficiency);
grid on;
title("Efficiency");
xlabel("loading percentage [%]");
xlim([loadingPercentage(1), loadingPercentage(end)]);
ylabel("Percentage [%]");