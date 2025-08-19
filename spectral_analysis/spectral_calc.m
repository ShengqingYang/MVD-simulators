function [thdInputCurr, thdOutputCurr, thdOutputVolt, effectiveValues] = spectral_calc(structParams, tout, numPowerFactor, freq_grenze, hamming_fg, plot_which, ...
                                                                                       outputFreq, gridFreq, filepath, numLevel, shortVolRatio, lengthHeader, lengthEnd, ...
                                                                                       plotInfo, filterParams)
ostype                     = evalin("base", "osType");

harmonicSignatures           = ["U", "V", "W"];
transformerSignatures        = ["U", "V", "W"];
structParamsTotalHarmonic    = structParams.("structTotalHarmonic");
structParamsTransformer      = structParams.("structsTransformer");
structParamsTotalTransformer = structParams.("structTotalTransformer");
% transTotalPower              = zeros(3, 1);
% totalOutPower                = zeros(3, 1);
inputCurrents              = [];
outputCurrents             = [];
outputVoltages             = [];
timeSeqLen                 = length(tout);
inputStartTimepoint        = floor(timeSeqLen * lengthHeader(1));
outputStartTimepoint       = floor(timeSeqLen * lengthHeader(2));
inputEndTimepoint          = floor(timeSeqLen * lengthEnd(2));
outputEndTimepoint         = floor(timeSeqLen * lengthEnd(2));

filteredOutputVoltages     = [];
filteredCurrVors           = [];
filteredCurrNachs          = [];
filteredCurrZwischenCaps   = [];
%% Input start and end
%% Unpack current parameters
for numTransMain = 1 : 3
    currKeyName  = sprintf("inputCurr%s", harmonicSignatures(numTransMain));
    inputCurrVariable = structParamsTotalHarmonic.(currKeyName);
    inputCurrVariable = inputCurrVariable(inputStartTimepoint:inputEndTimepoint);

    if ~iscolumn(inputCurrVariable)
      inputCurrVariable = inputCurrVariable';
    end

    inputCurrents = [inputCurrents, inputCurrVariable]; %#ok<*AGROW> 
    
       
    voltKeyName  = sprintf("outputVolt%s", harmonicSignatures(numTransMain));
    outputVoltVariable = structParamsTotalHarmonic.(voltKeyName);
    outputVoltVariable = outputVoltVariable(outputStartTimepoint:outputEndTimepoint);

    if ~iscolumn(outputVoltVariable)
      outputVoltVariable = outputVoltVariable';
    end

    outputVoltages = [outputVoltages, outputVoltVariable];
    
    currKeyName  = sprintf("outputCurr%s", harmonicSignatures(numTransMain));
    outputCurrVariable = structParamsTotalHarmonic.(currKeyName);
    outputCurrVariable = outputCurrVariable(outputStartTimepoint:outputEndTimepoint);

    if ~iscolumn(outputCurrVariable)
      outputCurrVariable = outputCurrVariable';
    end

    outputCurrents = [outputCurrents, outputCurrVariable];

    filteredVoltKeyName  = sprintf("transVoltOut%s", harmonicSignatures(numTransMain));
    filteredVoltVariable = structParamsTotalTransformer.(filteredVoltKeyName);
    filteredVoltVariable = filteredVoltVariable(outputStartTimepoint:outputEndTimepoint);

    if ~iscolumn(filteredVoltVariable)
      filteredVoltVariable = filteredVoltVariable';
    end

    filteredOutputVoltages = [filteredOutputVoltages, filteredVoltVariable];

    filteredCurrVorKeyName  = sprintf("transCurrMain%sVorfilter", harmonicSignatures(numTransMain));
    filteredCurrVorVariable = structParamsTotalTransformer.(filteredCurrVorKeyName);
    filteredCurrVorVariable = filteredCurrVorVariable(inputStartTimepoint:inputEndTimepoint);

    if ~iscolumn(filteredCurrVorVariable)
      filteredCurrVorVariable = filteredCurrVorVariable';
    end

    filteredCurrVors = [filteredCurrVors, filteredCurrVorVariable];

    filteredCurrNachKeyName  = sprintf("transCurrMain%sNachfilter", harmonicSignatures(numTransMain));
    filteredCurrNachVariable = structParamsTotalTransformer.(filteredCurrNachKeyName);
    filteredCurrNachVariable = filteredCurrNachVariable(inputStartTimepoint:inputEndTimepoint);

    if ~iscolumn(filteredCurrNachVariable)
      filteredCurrNachVariable = filteredCurrNachVariable';
    end

    filteredCurrNachs = [filteredCurrNachs, filteredCurrNachVariable];

    filteredZwischenCapKeyName  = sprintf("transCurrMain%sZwischenCap", harmonicSignatures(numTransMain));
    filteredZwischenCapVariable = structParamsTotalTransformer.(filteredZwischenCapKeyName);
    filteredZwischenCapVariable = filteredZwischenCapVariable(inputStartTimepoint:inputEndTimepoint);

    if ~iscolumn(filteredCurrNachVariable)
      filteredZwischenCapVariable = filteredZwischenCapVariable';
    end

    filteredCurrZwischenCaps = [filteredCurrZwischenCaps, filteredZwischenCapVariable];

end


%% Data processing

timeSeqIn        = tout(inputStartTimepoint:inputEndTimepoint);
timeSeqOut       = tout(outputStartTimepoint:outputEndTimepoint);

maxVoltage      = max([max(outputVoltages(:, 1)), max(outputVoltages(:, 2)), max(outputVoltages(:, 3))]);
% inputTotalLen   = length(timeSeqIn);
outputTotalLen  = length(timeSeqOut);
inputTotalNum   = 0;
outputTotalNum  = 0;
dt         = timeSeqIn(2) - timeSeqIn(1);

effectiveVoltages        = zeros(3, 1);
effectiveInCurrs         = zeros(3, 1);
effectiveOutCurrs        = zeros(3, 1);
effectiveFilteredVoltage = zeros(3, 1);
inputTotalLen   = length(timeSeqIn);
for valueIndex = 1 : inputTotalLen
  
  effectiveInCurrs(1) = effectiveInCurrs(1) + inputCurrents(valueIndex, 1) ^ 2 * dt;
  effectiveInCurrs(2) = effectiveInCurrs(2) + inputCurrents(valueIndex, 2) ^ 2 * dt;
  effectiveInCurrs(3) = effectiveInCurrs(3) + inputCurrents(valueIndex, 3) ^ 2 * dt;
  
  inputTotalNum       = inputTotalNum + dt;
end

for valueIndex = 1 : outputTotalLen
  effectiveVoltages(1) = effectiveVoltages(1) + outputVoltages(valueIndex, 1) ^ 2 * dt;
  effectiveVoltages(2) = effectiveVoltages(2) + outputVoltages(valueIndex, 2) ^ 2 * dt;
  effectiveVoltages(3) = effectiveVoltages(3) + outputVoltages(valueIndex, 3) ^ 2 * dt;

  effectiveOutCurrs(1) = effectiveOutCurrs(1) + outputCurrents(valueIndex, 1) ^ 2 * dt;
  effectiveOutCurrs(2) = effectiveOutCurrs(2) + outputCurrents(valueIndex, 2) ^ 2 * dt;
  effectiveOutCurrs(3) = effectiveOutCurrs(3) + outputCurrents(valueIndex, 3) ^ 2 * dt;

  effectiveFilteredVoltage(1) = effectiveFilteredVoltage(1) + filteredOutputVoltages(valueIndex, 1) ^ 2 * dt;
  effectiveFilteredVoltage(2) = effectiveFilteredVoltage(2) + filteredOutputVoltages(valueIndex, 2) ^ 2 * dt;
  effectiveFilteredVoltage(3) = effectiveFilteredVoltage(3) + filteredOutputVoltages(valueIndex, 3) ^ 2 * dt;
  outputTotalNum       = outputTotalNum + dt;
end

effVolt         = sqrt(mean(effectiveVoltages) / outputTotalNum);
effInCurr       = sqrt(mean(effectiveInCurrs) / inputTotalNum);
effOutCurr      = sqrt(mean(effectiveOutCurrs) / outputTotalNum);
effFiltVolt     = sqrt(mean(effectiveFilteredVoltage) / outputTotalNum);
effectiveValues = [effVolt, effInCurr, effOutCurr, effFiltVolt];
%%
effVolts        = sqrt(effectiveVoltages / outputTotalNum);
effInCurrs      = sqrt(effectiveInCurrs / inputTotalNum);
effOutCurrs     = sqrt(effectiveOutCurrs / outputTotalNum);
%% Analysis in time domain
voltageTitle = sprintf("Voltage with maximum value %.2fV and \n effective value %.2fV", maxVoltage, effVolt);
inCurrTitle  = sprintf("Input current with effective value = %.2fA", effInCurr);
outCurrTitle = sprintf("Output current with effective value = %.2fA", effOutCurr);
filterVoltTitle = sprintf("Filtered output voltage effective value = %.2fV", effFiltVolt);

switch plotInfo(1)
  case 1
    subDirName = sprintf("figuresQchange%dLevels%.2fA", numLevel, plotInfo(2));
  case 2
    subDirName = sprintf("figuresCurrChange%dLevels%.2fA", numLevel, plotInfo(2));
end
if ostype == "windows"
  dirName    = sprintf("%s\\simulation_results\\figures\\%s\\", filepath, subDirName);
elseif ostype == "linux"
  dirName    = sprintf("%s/simulation_results/figures/%s/", filepath, subDirName);
end

if ~exist(dirName, 'dir')
  mkdir(dirName);
end

inCurrFgHandle = figure;
sgtitle(inCurrTitle, "FontWeight", 'b')
subplot(3, 1, 1);
plot(timeSeqIn, inputCurrents(:, 1));
grid on;
xlim([timeSeqIn(1), timeSeqIn(end)]);
xlabel("Time [s]");
ylabel("Amplitude [A]");
titleContent = sprintf("Effective value of input current U is %.2fA", effInCurrs(1));
title(titleContent);
subplot(3, 1, 2);
plot(timeSeqIn, inputCurrents(:, 2));
grid on;
xlim([timeSeqIn(1), timeSeqIn(end)]);
xlabel("Time [s]");
ylabel("Amplitude [A]");
titleContent = sprintf("Effective value of input current V is %.2fA", effInCurrs(2));
title(titleContent);
subplot(3, 1, 3);
plot(timeSeqIn, inputCurrents(:, 3));
grid on;
xlim([timeSeqIn(1), timeSeqIn(end)]);
xlabel("Time [s]");
ylabel("Amplitude [A]");
titleContent = sprintf("Effective value of input current W is %.2fA", effInCurrs(3));
title(titleContent);

if ostype == "windows"
  graficName = sprintf("%s\\Input current wave %d.jpg", dirName, numPowerFactor);
elseif ostype == "linux"
  graficName = sprintf("%s/Input current wave %d.jpg", dirName, numPowerFactor);
end
print(inCurrFgHandle, '-djpeg', graficName);

outCurrFgHandle = figure;
sgtitle(outCurrTitle, "FontWeight", 'b')
subplot(3, 1, 1);
plot(timeSeqOut, outputCurrents(:, 1));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [A]");
titleContent = sprintf("Effective value of output current U is %.2fA", effOutCurrs(1));
title(titleContent);
subplot(3, 1, 2);
plot(timeSeqOut, outputCurrents(:, 2));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [A]");
titleContent = sprintf("Effective value of output current V is %.2fA", effOutCurrs(2));
title(titleContent);
subplot(3, 1, 3);
plot(timeSeqOut, outputCurrents(:, 3));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [A]");
titleContent = sprintf("Effective value of output current W is %.2fA", effOutCurrs(3));
title(titleContent);

if ostype == "windows"
  graficName = sprintf("%s\\Output current wave %d.jpg", dirName, numPowerFactor);
elseif ostype == "linux"
  graficName = sprintf("%s/Output current wave %d.jpg", dirName, numPowerFactor);
end
print(outCurrFgHandle, '-djpeg', graficName);

voltFgHandle = figure;
sgtitle(voltageTitle, "FontWeight", 'b')
subplot(3, 1, 1);
plot(timeSeqOut, outputVoltages(:, 1));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [V]");
titleContent = sprintf("Effective value of output voltage U is %.2fV", effVolts(1));
title(titleContent);
subplot(3, 1, 2);
plot(timeSeqOut, outputVoltages(:, 2));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [V]");
titleContent = sprintf("Effective value of output voltage V is %.2fV", effVolts(2));
title(titleContent);
subplot(3, 1, 3);
plot(timeSeqOut, outputVoltages(:, 3));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [V]");
titleContent = sprintf("Effective value of output voltage W is %.2fV", effVolts(3));
title(titleContent);

if ostype == "windows"
  graficName = sprintf("%s\\Output voltage wave %d.jpg", dirName, numPowerFactor);
elseif ostype == "linux"
  graficName = sprintf("%s/Output voltage wave %d.jpg", dirName, numPowerFactor);
end
print(voltFgHandle, '-djpeg', graficName);

filteredVoltFgHandle = figure;
sgtitle(filterVoltTitle, "FontWeight", 'b')
subplot(3, 1, 1);
plot(timeSeqOut, filteredOutputVoltages(:, 1));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [V]");
subplot(3, 1, 2);
plot(timeSeqOut, filteredOutputVoltages(:, 2));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [V]");
subplot(3, 1, 3);
plot(timeSeqOut, filteredOutputVoltages(:, 3));
grid on;
xlim([timeSeqOut(1), timeSeqOut(end)]);
xlabel("Time [s]");
ylabel("Amplitude [V]");

if ostype == "windows"
  graficName = sprintf("%s\\Filtered output voltage wave %d.jpg", dirName, numPowerFactor);
elseif ostype == "linux"
  graficName = sprintf("%s/Filtered output voltage wave %d.jpg", dirName, numPowerFactor);
end
print(filteredVoltFgHandle, '-djpeg', graficName);

%% Analysis in frequency domain
title_main    = sprintf("Input current %d", numPowerFactor);
thdInputCurr  = harmonic_spectral(timeSeqIn, inputCurrents(:, 1), inputCurrents(:, 2), inputCurrents(:, 3), ...
                title_main, freq_grenze, hamming_fg, plot_which, gridFreq, filepath, numLevel, shortVolRatio, plotInfo, []);
title_main    = sprintf("Output current %d", numPowerFactor);
thdOutputCurr = harmonic_spectral(timeSeqOut, outputCurrents(:, 1), outputCurrents(:, 2), outputCurrents(:, 3), ...
                title_main, freq_grenze, hamming_fg, plot_which, outputFreq, filepath, numLevel, shortVolRatio, plotInfo, []);
title_main    = sprintf("Output voltage %d", numPowerFactor);
thdOutputVolt = harmonic_spectral(timeSeqOut, outputVoltages(:, 1), outputVoltages(:, 2), outputVoltages(:, 3), ...
                title_main, freq_grenze, hamming_fg, plot_which, outputFreq, filepath, numLevel, shortVolRatio, plotInfo, []);
title_main    = sprintf("Filtered output voltage %d", numPowerFactor);
harmonic_spectral(timeSeqOut, filteredOutputVoltages(:, 1), filteredOutputVoltages(:, 2), filteredOutputVoltages(:, 3), ...
                title_main, freq_grenze, hamming_fg, plot_which, outputFreq, filepath, numLevel, shortVolRatio, plotInfo, []);
title_main    = sprintf("Input current with pre-filter %d", numPowerFactor);
harmonic_spectral(timeSeqIn, filteredCurrVors(:, 1), filteredCurrVors(:, 2), filteredCurrVors(:, 3), ...
                title_main, freq_grenze, hamming_fg, plot_which, gridFreq, filepath, numLevel, shortVolRatio, plotInfo, filterParams);
title_main    = sprintf("Input current after pre-filter %d", numPowerFactor);
harmonic_spectral(timeSeqIn, filteredCurrNachs(:, 1), filteredCurrNachs(:, 2), filteredCurrNachs(:, 3), ...
                title_main, freq_grenze, hamming_fg, plot_which, gridFreq, filepath, numLevel, shortVolRatio, plotInfo, filterParams);
title_main    = sprintf("Input current through capacitor %d", numPowerFactor);
harmonic_spectral(timeSeqIn, filteredCurrZwischenCaps(:, 1), filteredCurrZwischenCaps(:, 2), filteredCurrZwischenCaps(:, 3), ...
                title_main, freq_grenze, hamming_fg, plot_which, gridFreq, filepath, numLevel, shortVolRatio, plotInfo, filterParams);
%% 
thds         = [];
for numPhase = 1 : 3
  rowNamesTrans  = [];
  
  structTransformerData = structParamsTransformer(numPhase);
  for numLev = 1 : numLevel
    transCurrents       = [];
    effectiveTansCurrs  = zeros(3, 1);
    transTotalNum       = 0;
    for numTrans = 1 : 3
      rowNameTrans  = sprintf("Trans%d%d", numLev, numTrans);
      rowNamesTrans = [rowNamesTrans; rowNameTrans];

      currKeyName  =  sprintf("transCurr%d%s", numLev, transformerSignatures(numTrans));
      currVariable = structTransformerData.(currKeyName);
      currVariable = currVariable(inputStartTimepoint:inputEndTimepoint);
      
      if ~iscolumn(currVariable)
        currVariable = currVariable';
      end
      transCurrents  = [transCurrents, currVariable];
    end
    inputTotalLen   = length(timeSeqIn);
    
    for valueIndex = 1 : inputTotalLen
  
      effectiveTansCurrs(1) = effectiveTansCurrs(1) + transCurrents(valueIndex, 1) ^ 2 * dt;
      effectiveTansCurrs(2) = effectiveTansCurrs(2) + transCurrents(valueIndex, 2) ^ 2 * dt;
      effectiveTansCurrs(3) = effectiveTansCurrs(3) + transCurrents(valueIndex, 3) ^ 2 * dt;

      transTotalNum         = transTotalNum + dt;
    end
    effTransCurr       = sqrt(mean(effectiveTansCurrs) / transTotalNum);
    transCurrTitle = sprintf("Effective value of input current is %.2fA", effTransCurr);
    inCurrFgHandle = figure;
    sgtitle(transCurrTitle, "FontWeight", 'b')
    subplot(3, 1, 1);
    plot(timeSeqIn, transCurrents(:, 1));
    grid on;
    xlim([timeSeqIn(1), timeSeqIn(end)]);
    xlabel("Time [s]");
    ylabel("Amplitude [A]");
    subplot(3, 1, 2);
    plot(timeSeqIn, transCurrents(:, 2));
    grid on;
    xlim([timeSeqIn(1), timeSeqIn(end)]);
    xlabel("Time [s]");
    ylabel("Amplitude [A]");
    subplot(3, 1, 3);
    plot(timeSeqIn, transCurrents(:, 3));
    grid on;
    xlim([timeSeqIn(1), timeSeqIn(end)]);
    xlabel("Time [s]");
    ylabel("Amplitude [A]");

    if ostype == "windows"
      graficName = sprintf("%s\\Transformer output current wave at phase %d and num %d.jpg", dirName, numPhase, numLev);
    elseif ostype == "linux"
      graficName = sprintf("%s/Transformer output current wave at phase %d and num %d.jpg", dirName, numPhase, numLev);
    end
    print(inCurrFgHandle, '-djpeg', graficName);
    title_main    = sprintf("Transformer output current at phase %d and num %d", numPhase, numLev);
    THD = harmonic_spectral(timeSeqIn, ...
                      transCurrents(:, 1), ...  
                      transCurrents(:, 2), ...
                      transCurrents(:, 3), ...
                      title_main, ...
                      freq_grenze, ...
                      hamming_fg, ...
                      plot_which, ...
                      gridFreq, ...
                      filepath, ...
                      numLevel, ...
                      shortVolRatio, ...
                      plotInfo, ...
                      [] ...
                  );
     thds = [thds, THD];
  end
  
end
totalAvrTHDs = zeros(size(thds));
for i = 1 : length(thds)
  totalAvrTHDs(i) = thds(i) ^ 2; 
end
totalAvrTHD  = sqrt(mean(totalAvrTHDs)) ;
fprintf(">> Total average THD of input current to each PoC is %.2f%%.\n", totalAvrTHD * 1e2);
end