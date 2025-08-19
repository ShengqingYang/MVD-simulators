function [maxVoltageCap, minVoltageCap, averageVoltageCap, percentageOver2800, percentageOver3000] = plot_mains_capacitor_voltage(tout, cap_volt_ser_dayu, powerFactor, capacitanceAmpereRatio, ovc, ifplot, overVoltagePoint, filepath)
%PLOT_MAINS_CAPACITORS_PARAMS 此处显示有关此函数的摘要
%   此处显示详细说明

ostype         = evalin("base", "osType");

dt             = tout(end) - tout(end - 1);
freq_grenz     = 0;

% cap_volt_ser_dayu = CAP_VOLT_11_A_Dayu;
% 
% cap_t = tout;

volt_max     = max(cap_volt_ser_dayu);
volt_min     = min(cap_volt_ser_dayu);

tBeleg2800     = 0;
tBeleg3000     = 0;
tBeleg2800_1_1 = 0;
tBeleg3000_1_1 = 0;

capVoltage     = 0;
timeDuration   = 0;
overVoltCap    = overVoltagePoint(1);
overVoltPoc    = overVoltagePoint(2);

for i = 1:length(cap_volt_ser_dayu)
    capVoltage   = capVoltage + cap_volt_ser_dayu(i) * dt;
    timeDuration = timeDuration + dt;
    if cap_volt_ser_dayu(i) > overVoltCap && cap_volt_ser_dayu(i) < overVoltCap * 1.1
        tBeleg2800 = tBeleg2800 + 1;
    elseif cap_volt_ser_dayu(i) > overVoltCap * 1.1
        tBeleg2800_1_1 = tBeleg2800_1_1 + 1;
    end

    if cap_volt_ser_dayu(i) > overVoltPoc && cap_volt_ser_dayu(i) < overVoltPoc * 1.1
        tBeleg3000 = tBeleg3000 + 1;
    elseif cap_volt_ser_dayu(i) > overVoltPoc * 1.1
        tBeleg3000_1_1 = tBeleg3000_1_1 + 1;
    end
end

percentageOver2800 = (tBeleg2800 + tBeleg2800_1_1) * 100 / length(cap_volt_ser_dayu);
percentageOver3000 = (tBeleg3000 + tBeleg3000_1_1) * 100 / length(cap_volt_ser_dayu);

if ifplot == true
    fgHandle = figure;
    subplot(2, 1, 1);
    plot(tout, cap_volt_ser_dayu);
    grid on;
    tit_name = sprintf("Voltage on Bus-Capacitor: V_m_a_x = %.2fV and V_m_i_n = %.2fV", volt_max, volt_min);
    title("\bf" + tit_name);
    sbtit_1 = sprintf("V = %.2fV, V_a_v_r = %.2fV, ", (volt_max - volt_min), (volt_max + volt_min) / 2);
    xlabel("Time [s]");
    sbtit_2 = sprintf("V/V = %.2f%%", (volt_max - volt_min) / ((volt_max + volt_min) / 2) * 1e2);
    sbtit_3 = sprintf(", Q = %.2f, CAR = %.2f,\n OV = %.1f. ", powerFactor, capacitanceAmpereRatio, ovc);
    sbtit_4 = sprintf("About %.2f%% of H_w > %.2fV and %.2f%% of H_w > %.2fV.", ...
        (tBeleg2800 + tBeleg2800_1_1) * 100 / length(cap_volt_ser_dayu), overVoltCap, ...
        (tBeleg3000 + tBeleg3000_1_1) * 100 / length(cap_volt_ser_dayu), overVoltPoc);
    ylabel("Amplitude V");
    xlim([tout(1), tout(end)]);
    ylim([0, inf]);
    subtitle("\Delta" + sbtit_1 + "\Delta" + sbtit_2 + sbtit_3 + sbtit_4);
    if ostype == "windows"
      dirName    = sprintf("%s\\simulation_results\\figures", filepath);
      graficName = sprintf("%s\\mainsCapacitorVoltage.jpg", dirName);
    elseif ostype == "linux"
      dirName    = sprintf("%s/simulation_results/figures", filepath);
      graficName = sprintf("%s/mainsCapacitorVoltage.jpg", dirName);
    end
    if ~exist(dirName, 'dir')
      mkdir(dirName);
    end
    subplot(2, 1, 2);
    spectralInfo = fourier_spectrum(cap_volt_ser_dayu, tout);
    spectralInfo = hamming_fenster(spectralInfo, freq_grenz);
    plot(spectralInfo(:, 1), spectralInfo(:, 3));
    grid on;
    xlabel("frequency [Hz]");
    ylabel("Amplitude [W]");
    xlim([-2e3, 2e3]);
    print(fgHandle, '-djpeg', graficName);
end
maxVoltageCap = volt_max;
minVoltageCap = volt_min;
averageVoltageCap = capVoltage / timeDuration;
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
