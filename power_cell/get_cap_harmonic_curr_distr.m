function get_cap_harmonic_curr_distr(numLevels, structParams, tout, outputFreq, outputCurr, osType, filepath, plotInfo, lengthHeader, lengthEnd, plotCurrVal)
structsCapacitor       = structParams.("structsCapacitor");
currHarmonics          = [];

% outputFreq             = outputFreq;

timeSeqLen             = length(tout);
outputStartTimepoint   = floor(timeSeqLen * lengthHeader(2));
outputEndTimepoint     = floor(timeSeqLen * lengthEnd(2));

tout                   = tout(outputStartTimepoint : outputEndTimepoint);

freqHub                = 5;
spectralFreqThreshold  = 0;
thdOrderNum            = 180;

for numPhase = 1 : 3
  structCapacitor      = structsCapacitor(numPhase);
  for numLevel = 1 : numLevels
    
    currKeyName          = sprintf("capCurr%d", numLevel);
    % currVarName  = sprintf("transformerCurrent%s%d%s", phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
    currVariable         = structCapacitor.(currKeyName);
    currVariable         = currVariable(outputStartTimepoint : outputEndTimepoint);
    % Get THD
    currSpectral         = fourier_spectrum(currVariable, tout);
    figure;
    subplot(2, 1, 1);
    plot(tout, currVariable);
    grid on;
    xlabel("Time [s]");
    ylabel("Amplitude [A]");
    xlim([tout(1), tout(end)]);
    title("Current waveform in time domain", "FontWeight", "bold");
    subplot(2, 1, 2);
    plot(currSpectral(:, 1), currSpectral(:, 3));
    grid on;
    xlabel("Frequency [Hz]");
    ylabel("Amplitude [A]");
    xlim([currSpectral(1, 1), currSpectral(end, 1)]);
    title("Current spectral in frequency domain", "FontWeight", "bold");
    [totalEffectiveValue, equivalentCurrCap, currHarmonic] = get_thd(currSpectral, outputFreq - freqHub, outputFreq + freqHub, spectralFreqThreshold, thdOrderNum, 2);
    currHarmonics        = [currHarmonics, currHarmonic]; %#ok<*AGROW>
  end
end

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
figHandle = figure;
switch plotCurrVal
  case 0
    title_main = sprintf("Harmonic distribution of capacitor current");
  case 1
    title_main = sprintf("Harmonic distribution of capacitor current \n Total effective value is %.2fA", totalEffectiveValue);
  case 2
    title_main = sprintf("Harmonic distribution of capacitor current \n Percentage of effective current against output current is %.2f%%", totalEffectiveValue / outputCurr * 1e2);
  
end
if plotCurrVal ~= 0
  sgtitle(title_main, "FontWeight", "bold");
  subplot(2, 1, 1);
  plot(orderNums, equivalentCurrCap, "*");
  grid on;
  xlim([orderNums(1), orderNums(end)]);
  ylim([0, inf]);
  xlabelContent = sprintf("Order number with base frequency %dHz", outputFreq);
  xlabel(xlabelContent);
  ylabel("Amplitude [A]");
  title("Harmonic current distribution");
  subplot(2, 1, 2);
  plot(orderNums, currHarmonic * 1e2, "*");
  grid on;
  xlim([orderNums(1), orderNums(end)]);
  ylim([0, inf]);
  xlabelContent = sprintf("Order number with base frequency %dHz", outputFreq);
  xlabel(xlabelContent);
  ylabel("THD [%]");
  title("Harmonic current percentage in total");
  title_main = "bus capacitor";
else
  sgtitle(title_main, "FontWeight", "bold");
  subplot(3, 1, 1);
  norminalCurrVariable = currVariable / max(abs(currVariable));
  plot(tout, norminalCurrVariable);
  grid on;
  xlabel("Time [s]");
  ylabel("Nominal amplitude");
  xlim([tout(1), tout(end)]);
  title("Nominal current waveform in time domain", "FontWeight", "bold");
  subplot(3, 1, 2);
  norminalCurrSpectral         = fourier_spectrum(norminalCurrVariable, tout);
  plot(norminalCurrSpectral(:, 1), norminalCurrSpectral(:, 3));
  grid on;
  xlabel("Frequency [Hz]");
  ylabel("Amplitude [A]");
  xlim([-2000, 2000]);
  title("Nominal current spectral in frequency domain", "FontWeight", "bold");
  subplot(3, 1, 3);
  plot(orderNums, currHarmonic * 1e2, "*");
  grid on;
  xlim([orderNums(1), orderNums(end)]);
  ylim([0, inf]);
  xlabelContent = sprintf("Order number with base frequency %dHz", outputFreq);
  xlabel(xlabelContent);
  ylabel("THD [%]");
  title("Harmonic current percentage in total");
  title_main = "bus capacitor";
end
% Write THD to picture
switch plotInfo(1)
  case 1
    subDirName = sprintf("figuresQchange%dLevels%.2fA", numLevel, plotInfo(2));
  case 2
    subDirName = sprintf("figuresCurrChange%dLevels%.2fA", numLevel, plotInfo(2));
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
    subDirName = sprintf("thdsQchange%dLevels%dA", numLevel, plotInfo(2));
  case 2
    subDirName = sprintf("thdsCurrChange%dLevels%dA", numLevel, plotInfo(2));
end

if osType == "windows"
  dirName     = sprintf("%s\\simulation_results\\THDs\\%s\\", filepath, subDirName);
elseif osType == "linux"
  dirName     = sprintf("%s/simulation_results/THDs/%s/", filepath, subDirName);
end

if ~exist(dirName, 'dir')
  mkdir(dirName);
end

sheetName = "equivalentCurrent";
dataTable = table(equivalentCurrCap);
fileName     = sprintf('THDs of %s with %d levels.xlsx', title_main, numLevel);
writetable(dataTable, strcat(dirName, fileName), 'Sheet', sheetName);


sheetName = "harmonics";
dataTable = table(currHarmonic);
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

function [totalEffectiveValue, equivalentCurr, Harmonics] = get_thd(sp_I, hamming_low_fg, hamming_up_fg, spectralThreshold, thdOrderNum, filterCat)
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