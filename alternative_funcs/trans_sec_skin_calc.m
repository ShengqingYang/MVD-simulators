function avrTHDs = trans_sec_skin_calc(secTHDsTotal, simLength, numLevels, capacitanceAmpereRatios, ratedCAR, enableCARCalc)
%TRANS_SEC_THD_CALC 此处显示有关此函数的摘要
%   此处显示详细说明
avrTHDs    = zeros(simLength, 1);
maxTHDs    = zeros(simLength, 1);
for numSim = 1 : simLength
  secTHDs = secTHDsTotal(numSim);
  avrTHDsSingleSim = [];
  maxTHD           = 0;
  for numPhase = 1 : 3
    for numLevel = 1 : numLevels
      secTHDsKey        = sprintf("phase%dlevel%d", numPhase, numLevel);
      secTHDsLevel      = secTHDs.(secTHDsKey);
      avrTHDsSingleSim  = [avrTHDsSingleSim, secTHDsLevel];
      maxTHD            = max([maxTHD, secTHDsLevel]);
    end
  end
  avrTHDs(numSim) = sqrt(mean(avrTHDsSingleSim .^ 2));
  maxTHDs(numSim) = maxTHD;
end

%% get rated THD
if capacitanceAmpereRatios(end) <= ratedCAR
  ratedTHDAvr = avrTHDs(end);
  ratedTHDMax = maxTHDs(end);
else
  for i = 1 : simLength - 1
    if capacitanceAmpereRatios(i) <= ratedCAR && capacitanceAmpereRatios(i + 1) > ratedCAR
      ratedTHDAvr = avrTHDs(i);
      ratedTHDMax = maxTHDs(i);
    end
  end
end
%% Plotter
tstcFigHandle = figure;
sgtitle("THD distribution under different CAR", "FontWeight", "bold");
subplot(2, 1, 1);
plot(capacitanceAmpereRatios, avrTHDs * 1e2);
grid on;
if enableCARCalc == true
  titContent = sprintf("Average THD at rated CAR = %.2f%%", ratedTHDAvr * 1e2);
  xlabel("Capacitance-Ampere ratio [uF/A]");
else
  titContent = sprintf("Average THD at rated loading rate = %.2f%%", ratedTHDAvr * 1e2);
  xlabel("Loading rate [%]");
end
title(titContent, "FontWeight", "bold");

ylabel("THD [%]");
subplot(2, 1, 2);
plot(capacitanceAmpereRatios, maxTHDs * 1e2);
grid on;
if enableCARCalc == true
  titContent = sprintf("Maximal THD at rated CAR = %.2f%%", ratedTHDMax * 1e2);
  xlabel("Capacitance-Ampere ratio [uF/A]");
else
  titContent = sprintf("Maximal THD at rated loading rate = %.2f%%", ratedTHDMax * 1e2);
  xlabel("Loading rate [%]");
end
title(titContent, "FontWeight", "bold");

ylabel("THD [%]");

graficName = "Maximal and average THD of power cell";
print(tstcFigHandle, '-djpeg', graficName);

end