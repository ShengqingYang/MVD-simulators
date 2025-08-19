function [equiLoadResistance, equiLoadInductance, performanceVector] = load_params_calc(ratedVoltage, ratedCurrent, loadPercentage, outputFreq)
phaseVoltage          = ratedVoltage / sqrt(3);
totalEfficiency       = 0.687;
% totalEfficiency       = 0.709;
loadPower             = ratedVoltage * ratedCurrent * sqrt(3) * loadPercentage * totalEfficiency;

bremseCurrFactor      = 2.2;
bremseCurrent         = ratedCurrent * bremseCurrFactor;

bremsePowerfactor     = 0.99;
bremsePfWinkel        = acos(bremsePowerfactor);

bremseImpedance       = ratedVoltage / (sqrt(3) * bremseCurrent);
bremseRealImpedance   = bremsePowerfactor * bremseImpedance;
bremseImagImpedance   = sin(bremsePfWinkel) * bremseImpedance;

nullCurrRate          = 0.49;
% nullCurrRate          = 0.69;
nullLoadCurrent       = ratedCurrent * nullCurrRate;
nullLoadPowerFactor   = 0.1;
nullLoadPfWinkel      = acos(nullLoadPowerFactor);

nullLoadImpedance     = ratedVoltage / (sqrt(3) * nullLoadCurrent);
nullRealImpedance     = nullLoadPowerFactor * nullLoadImpedance;
nullImagImpedance     = sin(nullLoadPfWinkel) * nullLoadImpedance;
%%
rotorEquiImpedance    = (bremseRealImpedance - nullRealImpedance) * nullImagImpedance / (nullImagImpedance - bremseImagImpedance);
zwischenImagImpedance = bremseImagImpedance - rotorEquiImpedance ^ 2 * (nullImagImpedance - bremseImagImpedance) / (nullImagImpedance ^ 2);
statorRealImpedance   = nullRealImpedance;
statorImagImpedance   = zwischenImagImpedance / (1 + sqrt((nullImagImpedance - zwischenImagImpedance) / nullImagImpedance));
rotorImagImpedance    = statorImagImpedance;
magneticImagImpedance = nullImagImpedance - statorImagImpedance;
%%
coeffAlpha   = (statorRealImpedance + 1i * statorImagImpedance) ^ 2 - magneticImagImpedance ^ 2 + 2i * magneticImagImpedance * (statorRealImpedance + 1i * statorImagImpedance);
coeffBeta    = 2i * (rotorImagImpedance + magneticImagImpedance) * (statorRealImpedance + 1i * statorImagImpedance) ^ 2 - 2i * rotorImagImpedance * magneticImagImpedance ^ 2 - ...
               2 * magneticImagImpedance * (statorRealImpedance + 1i * statorImagImpedance) * (2 * rotorImagImpedance + magneticImagImpedance) + 3 * (magneticImagImpedance * phaseVoltage) ^ 2 / (loadPower);
coeffTheta   = -(statorRealImpedance + 1i * statorImagImpedance) ^ 2 * (rotorImagImpedance + magneticImagImpedance) ^ 2 + magneticImagImpedance ^ 2 * rotorImagImpedance ^ 2 - ...
               2i * magneticImagImpedance * rotorImagImpedance * (statorRealImpedance + 1i * statorImagImpedance) * (rotorImagImpedance + magneticImagImpedance);
%%
r2_s_complex          = (-coeffBeta - sqrt(coeffBeta ^ 2 - 4 * coeffAlpha * coeffTheta)) / (2 * coeffAlpha);
s                     = rotorEquiImpedance / abs(r2_s_complex);

r2_s                  = real(r2_s_complex);
rotorImagImpedance    = rotorImagImpedance + imag(r2_s_complex);
%%
totalImpedance        = statorRealImpedance + 1i * statorImagImpedance + 1i * magneticImagImpedance  * (r2_s + 1i * rotorImagImpedance) / (r2_s + 1i * (rotorImagImpedance + magneticImagImpedance));
equiLoadResistance    = real(totalImpedance);
equiLoadInductance    = imag(totalImpedance) / (2 * pi * outputFreq);
%%
istDrehszahl          = 1000 * (1 - s);
curr                  = abs(ratedVoltage / totalImpedance / sqrt(3));
actualPowerFactor     = real(totalImpedance) / abs(totalImpedance);
efficiency            = totalEfficiency * loadPercentage * ratedCurrent / (actualPowerFactor * curr) * 1e2;
performanceVector     = [istDrehszahl, curr, actualPowerFactor, efficiency];
%%
fprintf(">> Loading percentage is %.2f%%, actual current is %.2fA, actual power factor is %.2f, motor efficiency is %.2f%%.\n", loadPercentage * 1e2, curr, actualPowerFactor, efficiency);
fprintf(">> Tatsaechliche Drehzahl ist %.2f/min.\n", istDrehszahl);
end