function THD = harmonic_spectral(tout, I_a, I_b, I_c, title_main, freq_grenze, hamming_fg, plot_which, outputFreq, filepath, numLevel, shortVolRatio, plotInfo)
% start_pnt = floor(length(I_a) / 5);
% end_pnt = length(I_a);

ostype                 = evalin("base", "osType");

t = tout;
sp_IA = fourier_spectrum(I_a, t);
sp_IB = fourier_spectrum(I_b, t);
sp_IC = fourier_spectrum(I_c, t);

sp_Ia = hamming_fenster(sp_IA, hamming_fg);
sp_Ib = hamming_fenster(sp_IB, hamming_fg);
sp_Ic = hamming_fenster(sp_IC, hamming_fg);

freqHub               = 20;
spectralFreqThreshold = 0;
thdOrderNum           = 180;

[thdsIa, harmonicPercentageA, equivalentIa, harmonicsIa] = get_thd(sp_IA, outputFreq - freqHub, outputFreq + freqHub, spectralFreqThreshold, thdOrderNum, 2);
[thdsIb, harmonicPercentageB, equivalentIb, harmonicsIb] = get_thd(sp_IB, outputFreq - freqHub, outputFreq + freqHub, spectralFreqThreshold, thdOrderNum, 2);
[thdsIc, harmonicPercentageC, equivalentIc, harmonicsIc] = get_thd(sp_IC, outputFreq - freqHub, outputFreq + freqHub, spectralFreqThreshold, thdOrderNum, 2);

equivalentIa           = sqrt(equivalentIa) / sqrt(2) * shortVolRatio;
equivalentIb           = sqrt(equivalentIb) / sqrt(2) * shortVolRatio;
equivalentIc           = sqrt(equivalentIc) / sqrt(2) * shortVolRatio;

THD                   = [thdsIa, thdsIb, thdsIc, harmonicPercentageA, harmonicPercentageB, harmonicPercentageC, sqrt(sum(equivalentIa .^ 2)), sqrt(sum(equivalentIb .^ 2)), sqrt(sum(equivalentIc .^ 2))];

if plotInfo(3) == 0
  fgHandle = figure("Visible", "off");
else
  fgHandle = figure("Visible", "on");
end
sgtitle(title_main, "FontWeight", 'b');
subplot(3, 1, 1);
tit = sprintf("THD of phase U = %.2f%%", THD(1) * 1e2);

if plot_which == 'd'
    plot(sp_Ia(:, 1), sp_Ia(:, 3));
    ylabel("Amplitude [dB]");
elseif plot_which == 'w'
    plot(sp_Ia(:, 1), sp_Ia(:, 2));
    ylabel("Amplitude [W]");
end
grid on;
title(tit);
xlabel("frequency [Hz]");
xlim([-freq_grenze, freq_grenze]);
subplot(3, 1, 2);
tit = sprintf("THD of phase V = %.2f%%", THD(2) * 1e2);
title(tit);
if plot_which == 'd'
    plot(sp_Ib(:, 1), sp_Ib(:, 3));
    ylabel("Amplitude [dB]");
elseif plot_which == 'w'
    plot(sp_Ib(:, 1), sp_Ib(:, 2));
    ylabel("Amplitude [W]");
end
grid on;
title(tit);
xlabel("frequency [Hz]");
xlim([-freq_grenze, freq_grenze]);
subplot(3, 1, 3);
tit = sprintf("THD of phase W = %.2f%%", THD(3) * 1e2);
title(tit);
if plot_which == 'd'
    plot(sp_Ic(:, 1), sp_Ic(:, 3));
    ylabel("Amplitude [dB]");
elseif plot_which == 'w'
    plot(sp_Ic(:, 1), sp_Ic(:, 2));
    ylabel("Amplitude [W]");
end
grid on;
title(tit);
xlabel("frequency [Hz]");
xlim([-freq_grenze, freq_grenze]);




subDirName = sprintf("figuresSim%dLevels%.2fASCI%.2f%%", numLevel, plotInfo(2), plotInfo(1));

if ostype == "windows"
  dirName    = sprintf("%s\\simulation_results\\figures\\%s\\", filepath, subDirName);
elseif ostype == "linux"
  dirName    = sprintf("%s/simulation_results/figures/%s/", filepath, subDirName);
end

if ~exist(dirName, 'dir')
  mkdir(dirName);
end

if ostype == "windows"
  graficName = sprintf("%s\\%s.jpg", dirName, title_main);
elseif ostype == "linux"
  graficName = sprintf("%s/%s.jpg", dirName, title_main);
end
print(fgHandle, '-djpeg', graficName);

% close fgHandle;


subDirName = sprintf("thdsSim%dLevels%dASCI%.2f%%", numLevel, plotInfo(2), plotInfo(1));


if ostype == "windows"
  dirName     = sprintf("%s\\simulation_results\\THDs\\%s\\", filepath, subDirName);
elseif ostype == "linux"
  dirName     = sprintf("%s/simulation_results/THDs/%s/", filepath, subDirName);
end

if ~exist(dirName, 'dir')
  mkdir(dirName);
end

sheetName = "equivalentCurrent";
dataTable = table(equivalentIa, equivalentIb, equivalentIc);
fileName     = sprintf('THDs of %s with %d levels.xlsx', title_main, numLevel);
writetable(dataTable, strcat(dirName, fileName), 'Sheet', sheetName);


sheetName = "harmonics";
dataTable = table(harmonicsIa, harmonicsIb, harmonicsIc);
fileName     = sprintf('THDs of %s with %d levels.xlsx', title_main, numLevel);
writetable(dataTable, strcat(dirName, fileName), 'Sheet', sheetName);

% THD = [get_thd(sp_IA, hamming_fg),get_thd(sp_IB, hamming_fg), get_thd(sp_IC, hamming_fg)];

end
%% Nebenfunktionen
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

function spectral_info_out = hamming_fenster(spectral_info, freq_grenz)
sp_len = length(spectral_info(:, 1));
for i = 1 : sp_len
    if abs(spectral_info(i, 1)) <= freq_grenz
        spectral_info(i, 2) = 0;
        spectral_info(i, 3) = -100;
    end
end
spectral_info_out = spectral_info;
end

function [thd, harmonicPercentage, equivalentCurr, thds] = get_thd(sp_I, hamming_low_fg, hamming_up_fg, spectralThreshold, thdOrderNum, filterCat)
sp_len              = length(sp_I(:, 1));
equivalentCurr      = zeros(thdOrderNum, 1);
Harmonics           = zeros(thdOrderNum, 1);
harmonicPercentages = zeros(thdOrderNum, 1);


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
            Harmonics(n) = Harmonics(n) + sp_I(i, 2);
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

% fprintf(">> thd = %.2f\n", sqrt(harmonicH / baseH));

totalEnergy   = sum(Harmonics);
totalHarmonic = sum(Harmonics(2 : end)); 
baseHarmonic  = Harmonics(1);

thd  = sqrt(totalHarmonic / baseHarmonic);
thds = zeros(thdOrderNum, 1);

for i = 1 : thdOrderNum
  equivalentCurr(i) = Harmonics(i);
end

for i = 1 : thdOrderNum
  if i == 1
    thds(i) = thd;
  else
    thds(i) = sqrt(Harmonics(i) / baseHarmonic);
  end
  harmonicPercentages(i) = sqrt(Harmonics(i) * sqrt(i) / totalEnergy);
end
% Harmonics = sqrt(Harmonics);
harmonicPercentage = sqrt(sum(harmonicPercentages .^ 2));
end