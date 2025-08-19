function [inductance, resistance, phaseSrc] = get_inductor_params(powerFactorInductance, ...
  ratedPowerFactor, ratedCurrent, ratedVoltage, ratedFreq, loadStrengthen)
ratedVoltage    = ratedVoltage / sqrt(3);
% voltageSrc      = voltageSrc / sqrt(3);
sigma           = acos(powerFactorInductance) - acos(ratedPowerFactor);
voltagesynthese = 2 * cos(sigma) * ratedVoltage + sqrt(4 * cos(sigma) ^ 2 * ratedVoltage ^ 2);
voltagesynthese = voltagesynthese / 2;
impedance       = voltagesynthese / (ratedCurrent * loadStrengthen);
complementaryPf = sqrt(1 - powerFactorInductance ^ 2);
inductance      = complementaryPf / (2 * pi * ratedFreq) * impedance;
resistance      = impedance * powerFactorInductance;
phaseSrc        = 180 - 2 * sigma / pi * 180;
end
