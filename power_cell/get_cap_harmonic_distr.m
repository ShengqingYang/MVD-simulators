function get_cap_harmonic_distr(numLevels, structParams, tout, outputFreq, outputVoltCurr, osType, filepath, sysParams, plotInfo, lengthHeader, lengthEnd, plotCurrVal)
structsCapacitor       = structParams.("structsCapacitor");
currHarmonics          = [];

  

ifplot                 = plotInfo(2);
voltCurr               = plotInfo(3);
voltCurrUnit           = ["A", "V"];

if voltCurr == 1
  voltCurrPrefix        = "current";
  voltCurrCapitalPrefix = "Current";
  capKeyCapitalPrefix   = "Curr";
else
  voltCurrPrefix        = "voltage";
  voltCurrCapitalPrefix = "Voltage";
  capKeyCapitalPrefix   = "Volt";
end

if ifplot == true
  visibility = "on";
else
  visibility = "off";
end

% outputFreq             = outputFreq;

timeSeqLen             = length(tout);
outputStartTimepoint   = floor(timeSeqLen * lengthHeader(2));
outputEndTimepoint     = floor(timeSeqLen * lengthEnd(2));

tout                   = tout(outputStartTimepoint : outputEndTimepoint);

freqHub                = 25;
spectralFreqThreshold  = 0;
thdOrderNum            = 180;

effVals                = zeros(3 * numLevels, 1);

for numPhase = 1 : 3
  structCapacitor      = structsCapacitor(numPhase);
  for numLevel = 1 : numLevels
    
    voltCurrKeyName          = sprintf("cap%s%d", capKeyCapitalPrefix, numLevel);
    % currVarName  = sprintf("transformerCurrent%s%d%s", phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
    voltCurrVariable         = structCapacitor.(voltCurrKeyName);
    voltCurrVariable         = voltCurrVariable(outputStartTimepoint : outputEndTimepoint);
    % Get THD
    currSpectral         = fourier_spectrum(voltCurrVariable, tout);
    if ifplot
      figure;
      subplot(2, 1, 1);
      plot(tout, voltCurrVariable);
      grid on;
      xlabel("Time [s]");
      ylabel("Amplitude [A]");
      xlim([tout(1), tout(end)]);
      titContent = sprintf("%s waveform in time domain", voltCurrCapitalPrefix);
      title(titContent, "FontWeight", "bold");
      subplot(2, 1, 2);
      plot(currSpectral(:, 1), currSpectral(:, 3));
      grid on;
      xlabel("Frequency [Hz]");
      ylabel("Amplitude [A]");
      xlim([currSpectral(1, 1), currSpectral(end, 1)]);
      titContent = sprintf("%s spectral in frequency domain", voltCurrCapitalPrefix);
      title(titContent, "FontWeight", "bold");
    end
    [totalEffectiveValue, equivalentVoltCurrCap, voltCurrHarmonic] = get_thd(currSpectral, outputFreq - freqHub, outputFreq + freqHub, spectralFreqThreshold, thdOrderNum, 2, voltCurr);
    currHarmonics        = [currHarmonics, voltCurrHarmonic]; %#ok<*AGROW>
    effVals((numPhase - 1) * numLevels + numLevel) = get_eff_val(voltCurrVariable);
  end
end

fprintf(">> root mean square value of capacitor %s : %.2f%s. \n", voltCurrPrefix, sqrt(mean(effVals .^ 2)), voltCurrUnit(voltCurr));
% Get avr value
finalThdCapCurr = zeros(thdOrderNum, 1);
[rows, cols]    = size(currHarmonics);

for row = 1 : rows
  for col = 1 : cols
    finalThdCapCurr(row) = finalThdCapCurr(row) + currHarmonics(row, col) ^ 2;
  end
  finalThdCapCurr(row)   = sqrt(finalThdCapCurr(row) / cols);
end

orderNums = 1 : thdOrderNum;

% Plot THD
figHandle = figure("Visible", visibility);
switch plotCurrVal
  case 0
    title_main = sprintf("Harmonic distribution of capacitor %s", voltCurrPrefix);
  case 1
    title_main = sprintf("Harmonic distribution of capacitor %s \n Total effective value is %.2fA", voltCurrPrefix, totalEffectiveValue);
  case 2
    title_main = sprintf("Harmonic distribution of capacitor %s \n Percentage of effective %s against output %s is %.2f%%", voltCurrPrefix, voltCurrPrefix, voltCurrPrefix, totalEffectiveValue / outputVoltCurr * 1e2);
  
end
if plotCurrVal ~= 0
  sgtitle(title_main, "FontWeight", "bold");
  subplot(2, 1, 1);
  plot(orderNums, equivalentVoltCurrCap, "*");
  grid on;
  xlim([orderNums(1), orderNums(end)]);
  ylim([0, inf]);
  xlabelContent = sprintf("Order number with base frequency %dHz", outputFreq);
  xlabel(xlabelContent);
  ylabel("Amplitude [A]");
  titContent = sprintf("Harmonic %s distribution", voltCurrPrefix);
  title(titContent);
  subplot(2, 1, 2);
  plot(orderNums, voltCurrHarmonic * 1e2, "*");
  grid on;
  xlim([orderNums(1), orderNums(end)]);
  ylim([0, inf]);
  xlabelContent = sprintf("Order number with base frequency %dHz", outputFreq);
  xlabel(xlabelContent);
  ylabel("THD [%]");
  titContent = sprintf("Harmonic %s percentage in total", voltCurrPrefix);
  title(titContent, "FontWeight", "bold");
  title_main = sprintf("%s of bus capacitor", voltCurrCapitalPrefix);
else
  sgtitle(title_main, "FontWeight", "bold");
  subplot(3, 1, 1);
  norminalCurrVariable = voltCurrVariable / max(abs(voltCurrVariable));
  plot(tout, norminalCurrVariable);
  grid on;
  xlabel("Time [s]");
  ylabel("Nominal amplitude");
  xlim([tout(1), tout(end)]);
  titContent = sprintf("Normalized %s in time domain", voltCurrPrefix);
  title(titContent, "FontWeight", "bold");
  subplot(3, 1, 2);
  norminalCurrSpectral         = fourier_spectrum(norminalCurrVariable, tout);
  plot(norminalCurrSpectral(:, 1), norminalCurrSpectral(:, 3));
  grid on;
  xlabel("Frequency [Hz]");
  ylabel("Amplitude [A]");
  xlim([-2000, 2000]);
  titContent = sprintf("Normalized %s in time domain", voltCurrPrefix);
  title(titContent, "FontWeight", "bold");
  subplot(3, 1, 3);
  plot(orderNums, voltCurrHarmonic * 1e2, "*");
  grid on;
  xlim([orderNums(1), orderNums(end)]);
  ylim([0, inf]);
  xlabelContent = sprintf("Order number with base frequency %dHz", outputFreq);
  xlabel(xlabelContent);
  ylabel("THD [%]");
  titContent = sprintf("Harmonic %s percentage in total", voltCurrPrefix);
  title(titContent, "FontWeight", "bold");
  title_main = sprintf("%s of bus capacitor", voltCurrCapitalPrefix);
end
% Write THD to picture
switch plotInfo(1)
  case 1
    subDirName = sprintf("figuresQchange%dLevels%.2fA", numLevel, sysParams(1));
  case 2
    subDirName = sprintf("figuresCurrChange%dLevels%.2fA", numLevel, sysParams(1));
end

if osType == "windows"
  dirName    = sprintf("%s\\simulation_results\\figures\\%s\\", filepath, subDirName);
elseif osType == "linux"
  dirName    = sprintf("%s/simulation_results/figures/%s/", filepath, subDirName);
end

if ~exist(dirName, 'dir')
  mkdir(dirName);
end

if osType == "windows"
  graficName = sprintf("%s\\%s.jpg", dirName, title_main);
elseif osType == "linux"
  graficName = sprintf("%s/%s.jpg", dirName, title_main);
end

print(figHandle, '-djpeg', graficName);


% Write THD to file
switch plotInfo(1)
  case 1
    subDirName = sprintf("thdsQchange%dLevels%dA", numLevel, sysParams(1));
  case 2
    subDirName = sprintf("thdsCurrChange%dLevels%dA", numLevel, sysParams(1));
end

if osType == "windows"
  dirName     = sprintf("%s\\simulation_results\\THDs\\%s\\", filepath, subDirName);
elseif osType == "linux"
  dirName     = sprintf("%s/simulation_results/THDs/%s/", filepath, subDirName);
end

if ~exist(dirName, 'dir')
  mkdir(dirName);
end

sheetName = sprintf("equivalent%s", voltCurrCapitalPrefix);
dataTable = table(equivalentVoltCurrCap);
fileName     = sprintf('THDs of %s with %d levels.xlsx', title_main, numLevel);
writetable(dataTable, strcat(dirName, fileName), 'Sheet', sheetName);


sheetName = sprintf("harmonics%s", voltCurrCapitalPrefix);
dataTable = table(voltCurrHarmonic);
fileName     = sprintf('THDs of %s with %d levels.xlsx', title_main, numLevel);
writetable(dataTable, strcat(dirName, fileName), 'Sheet', sheetName);

sheetName = sprintf("timeDomain%s", voltCurrCapitalPrefix);
if ~iscolumn(tout)
  tout = tout';
end
if ~iscolumn(voltCurrVariable)
  voltCurrVariable = voltCurrVariable';
end
dataTable = table(tout, voltCurrVariable);
fileName     = sprintf('THDs of %s with %d levels.xlsx', title_main, numLevel);
writetable(dataTable, strcat(dirName, fileName), 'Sheet', sheetName);

end
%%
function spectralInfo = fourier_spectrum(signal, tout)
timeLen                = length(tout);
T_start                = tout(1);
T_end                  = tout(end);
freqSeq                = (- timeLen / 2 + 1 : timeLen / 2) / (T_end - T_start);
freqShift              = (freqSeq(1) + freqSeq(end));
if mod(length(freqSeq), 2) == 1
  freqShift            = freqShift / 2;
end
freqSeq                = freqSeq - freqShift;
fourierSpectral        = (abs(fftshift(fft(signal)) / timeLen) .^ 2);
fourierSpectralDecibel = 10 * log10(fourierSpectral);

spectralInfo           = [freqSeq', fourierSpectral, fourierSpectralDecibel, fft(signal)];
end

function [totalEffectiveValue, equivalentCurr, Harmonics] = get_thd(sp_I, hamming_low_fg, hamming_up_fg, spectralThreshold, thdOrderNum, filterCat, voltCurr)
sp_len           = length(sp_I(:, 1));
equivalentCurr   = zeros(thdOrderNum, 1);

Harmonics        = zeros(thdOrderNum, 1);



if hamming_low_fg >= hamming_up_fg
  hamming_low_fg = 0;
end


baseH     = 0;
harmonicH = 0;

for i = 1 : sp_len
  % total_energy = total_energy + sp_I(i, 2);
  if voltCurr == 1
    for n = 1 : thdOrderNum
      switch filterCat
        case 1
          if abs(sp_I(i, 1)) < n * hamming_up_fg && abs(sp_I(i, 1)) > n * hamming_low_fg  % Bandpass filter
            if sp_I(i, 2) > spectralThreshold
              Harmonics(n) = Harmonics(n) + sp_I(i, 2) ;
            end
          end
        case 2
          frequenzHub = (hamming_up_fg - hamming_low_fg) / 2;
          centralFreq = (hamming_up_fg + hamming_low_fg) / 2;
          if abs(sp_I(i, 1)) < n * centralFreq + frequenzHub && abs(sp_I(i, 1)) > n * centralFreq - frequenzHub  % Bandpass filter
            if sp_I(i, 2) > spectralThreshold
              Harmonics(n) = Harmonics(n) + sp_I(i, 2);
            end
          end
      end
    end

    if abs(sp_I(i, 1)) < hamming_up_fg && abs(sp_I(i, 1)) > hamming_low_fg  % Bandpass filter
      if sp_I(i, 2) > spectralThreshold
        baseH     = baseH     + sp_I(i, 2);
      end
    else
      if sp_I(i, 2) > spectralThreshold
        harmonicH = harmonicH + sp_I(i, 2);
      end
    end
  else
    for n = 1 : thdOrderNum
      switch filterCat
        case 1
          if abs(sp_I(i, 1)) < (n - 1) * hamming_up_fg && abs(sp_I(i, 1)) > (n - 1) * hamming_low_fg  % Bandpass filter
            if sp_I(i, 2) > spectralThreshold
              Harmonics(n) = Harmonics(n) + sp_I(i, 2) ;
            end
          end
        case 2
          frequenzHub = (hamming_up_fg - hamming_low_fg) / 2;
          centralFreq = (hamming_up_fg + hamming_low_fg) / 2;
          if abs(sp_I(i, 1)) < (n - 1) * centralFreq + frequenzHub && abs(sp_I(i, 1)) > (n - 1) * centralFreq - frequenzHub  % Bandpass filter
            if sp_I(i, 2) > spectralThreshold
              Harmonics(n) = Harmonics(n) + sp_I(i, 2);
            end
          end
      end
    end

    if abs(sp_I(i, 1)) < hamming_up_fg && abs(sp_I(i, 1)) > hamming_low_fg  % Bandpass filter
      if sp_I(i, 2) > spectralThreshold
        baseH     = baseH     + sp_I(i, 2);
      end
    else
      if sp_I(i, 2) > spectralThreshold
        harmonicH = harmonicH + sp_I(i, 2);
      end
    end
  end

end

% totalHarmonic   = sum(Harmonics(2 : end)); 
% baseHarmonic    = Harmonics(1);
% thds = sqrt(totalHarmonic / baseHarmonic);

totalIngredient     = sum(Harmonics(1 : end));
totalEffectiveValue = sqrt(totalIngredient);

for i = 1 : thdOrderNum
  equivalentCurr(i) = sqrt(Harmonics(i));
end

Harmonics = sqrt(Harmonics / totalIngredient);

end

function effVal = get_eff_val(currVariable)
currVarLen = length(currVariable);
effVal     = 0;
calcTimes  = 0;
for i = 1 : currVarLen
  effVal    = effVal + currVariable(i) ^ 2;
  calcTimes = calcTimes + 1;
end
effVal     = sqrt(effVal / calcTimes);
end