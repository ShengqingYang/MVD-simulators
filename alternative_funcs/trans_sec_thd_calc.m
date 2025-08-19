function avrTHDs = trans_sec_thd_calc(secTHDsTotal, secSkinTotal, secCurrTotal, simLength, numLevels, capacitanceAmpereRatios, ratedCAR, enableCARCalc, ifplot)
avrTHDs          = zeros(simLength, 1);
avrSkins         = zeros(simLength, 1);
avrCurrs         = zeros(simLength, 1);
avrModifiedCurrs = zeros(simLength, 1);
maxTHDs    = zeros(simLength, 1);
for numSim = 1 : simLength
  secTHDs  = secTHDsTotal(numSim);
  secSkins = secSkinTotal(numSim);
  secCurrs = secCurrTotal(numSim);
  avrTHDsSingleSim          = [];
  avrSkinsSingleSim         = [];
  avrCurrsSingleSim         = [];
  avrModifiedCurrsSingleSim = [];
  maxTHD           = 0;
  for numPhase = 1 : 3
    for numLevel = 1 : numLevels
      secTHDsKey                = sprintf("phase%dlevel%d", numPhase, numLevel);
      secTHDsLevel              = secTHDs.(secTHDsKey);
      secSkinLevel              = secSkins.(secTHDsKey);
      secCurrLevel              = secCurrs.(secTHDsKey);
      avrTHDsSingleSim          = [avrTHDsSingleSim, secTHDsLevel];
      avrSkinsSingleSim         = [avrSkinsSingleSim, secSkinLevel];
      avrCurrsSingleSim         = [avrCurrsSingleSim, secCurrLevel];
      avrModifiedCurrsSingleSim = [avrModifiedCurrsSingleSim, secSkinLevel .* secCurrLevel];
      maxTHD                    = max([maxTHD, secTHDsLevel]);
    end
  end
  avrTHDs(numSim)          = sqrt(mean(avrTHDsSingleSim .^ 2));
  avrSkins(numSim)         = sqrt(mean(avrSkinsSingleSim .^ 2));
  avrCurrs(numSim)         = sqrt(mean(avrCurrsSingleSim .^ 2));
  avrModifiedCurrs(numSim) = sqrt(mean(avrModifiedCurrsSingleSim .^ 2));
  maxTHDs(numSim)          = maxTHD;
end

%% get rated THD
if capacitanceAmpereRatios(end) <= ratedCAR
  ratedTHDAvr       = avrTHDs(end);
  ratedTHDMax       = maxTHDs(end);
  ratedSkin         = avrSkins(end);
  ratedCurr         = avrCurrs(end);
  ratedModifiedCurr = avrModifiedCurrs(end);
else
  for i = 1 : simLength - 1
    if capacitanceAmpereRatios(i) <= ratedCAR && capacitanceAmpereRatios(i + 1) > ratedCAR
      ratedTHDAvr       = avrTHDs(i);
      ratedTHDMax       = maxTHDs(i);
      ratedSkin         = avrSkins(i);
      ratedCurr         = avrCurrs(i);
      ratedModifiedCurr = avrModifiedCurrs(i);
    end
  end
end
%% Plotter
if ifplot == 0
  tstcFigHandle = figure('Position', [0, 0, 800, 600], "Visible", "off");
else
  tstcFigHandle = figure('Position', [0, 0, 800, 600], "Visible", "on");
end
switch enableCARCalc
  case 0
    sgtitle("THD distribution under different loading rate", "FontWeight", "bold");
  case 1
    sgtitle("THD distribution under different CAR", "FontWeight", "bold");
  case 2
    sgtitle("THD distribution under different transformer impedances", "FontWeight", "bold");
end
subplot(2, 1, 1);
plot(capacitanceAmpereRatios, avrTHDs * 1e2);
grid on;
switch enableCARCalc
  case 0
    titContent = sprintf("Average THD at rated loading rate = %.2f%%", ratedTHDAvr * 1e2);
    xlabel("Loading rate [%]");
  case 1
    titContent = sprintf("Average THD at rated CAR = %.2f%%", ratedTHDAvr * 1e2);
    xlabel("Capacitance-Ampere ratio [uF/A]");
  case 2
    titContent = sprintf("Average THD at rated tansformer impedances = %.2f%%", ratedTHDAvr * 1e2);
    xlabel("Transformer impedance [%]");
end
title(titContent, "FontWeight", "bold");

ylabel("THD [%]");
subplot(2, 1, 2);
plot(capacitanceAmpereRatios, maxTHDs * 1e2);
grid on;
switch enableCARCalc
  case 0
    titContent = sprintf("Maximal THD at rated loading rate = %.2f%%", ratedTHDMax * 1e2);
    xlabel("Loading rate [%]");
  case 1
    titContent = sprintf("Maximal THD at rated CAR = %.2f%%", ratedTHDMax * 1e2);
    xlabel("Capacitance-Ampere ratio [uF/A]");
  case 2
    titContent = sprintf("Maximal THD at rated transformer impedances = %.2f%%", ratedTHDMax * 1e2);
    xlabel("Transformer impedance [%]");
end
title(titContent, "FontWeight", "bold");

ylabel("THD [%]");

graficName = "Maximal and average THD of power cell";
print(tstcFigHandle, '-djpeg', graficName);
%%
if ifplot == 0
  tstcFigHandle = figure('Position', [0, 0, 800, 600], "Visible", "off");
else
  tstcFigHandle = figure('Position', [0, 0, 800, 600], "Visible", "on");
end
plot(capacitanceAmpereRatios, avrSkins);
grid on;
switch enableCARCalc
  case 0
    titContent = sprintf("Average skin at rated loading rate = %.2f", ratedSkin);
    xlabel("Loading rate [%]");
  case 1
    titContent = sprintf("Average skin factor at rated CAR = %.2f", ratedSkin);
    xlabel("Capacitance-Ampere ratio [uF/A]");
  case 2
    titContent = sprintf("Average skin factor at rated transformer impedance = %.2f", ratedSkin);
    xlabel("Capacitance-Ampere ratio [uF/A]");
end
title(titContent, "FontWeight", "bold");

ylabel("Skin factor");

graficName = "Maximal and average Skin factor of power cell";
print(tstcFigHandle, '-djpeg', graficName);
%%
if ifplot == 0
  tstcFigHandle = figure('Position', [0, 0, 800, 600], "Visible", "off");
else
  tstcFigHandle = figure('Position', [0, 0, 800, 600], "Visible", "on");
end

switch enableCARCalc
  case 0
    sgtitle("Effective current value distribution under different loading rate", "FontWeight", "bold");
  case 1
    sgtitle("Effective current value distribution under different CAR", "FontWeight", "bold");
  case 2
    sgtitle("Effective current value distribution under different transformer impedances", "FontWeight", "bold");
end
subplot(2, 1, 1);
plot(capacitanceAmpereRatios, avrCurrs);
grid on;
switch enableCARCalc
  case 0
    titContent = sprintf("Average effective current value at rated loading rate = %.2fA", ratedCurr);
    xlabel("Loading rate [%]");
  case 1
    titContent = sprintf("Average effective current value at rated CAR = %.2fA", ratedCurr);
    xlabel("Capacitance-Ampere ratio [uF/A]");
  case 2
    titContent = sprintf("Average effective current value at rated transformer impedances = %.2fA", ratedCurr);
    xlabel("Trnasformer impedance [%]");
end
title(titContent, "FontWeight", "bold");

ylabel("Amplitude [A]");
subplot(2, 1, 2);
plot(capacitanceAmpereRatios, avrModifiedCurrs);
grid on;
switch enableCARCalc
  case 0
    titContent = sprintf("Modified average effective current value at rated loading rate = %.2fA", ratedModifiedCurr);
    xlabel("Loading rate [%]");
  case 1
    titContent = sprintf("Modified average effective current value at rated CAR = %.2fA", ratedModifiedCurr);
    xlabel("Capacitance-Ampere ratio [uF/A]");
  case 2
    titContent = sprintf("Modified average effective current value at rated transformer impedances = %.2fA", ratedModifiedCurr);
    xlabel("Trnasformer impedance [%]");
end
title(titContent, "FontWeight", "bold");

ylabel("THD [%]");

graficName = "Current of power cell";
print(tstcFigHandle, '-djpeg', graficName);
end