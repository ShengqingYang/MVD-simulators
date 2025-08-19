function [inductance, resistance, alpha] = get_operating_point(powerFactorInductance, ...
  ratedPowerFactor, ratedCurrent, ratedVoltage, ratedFreq, loadStrengthen)
%   Detailed explanation goes here
ratedVoltage    = ratedVoltage / sqrt(3);
kappa           = sqrt(1 / powerFactorInductance ^ 2 - 1);
alpha           = 2 * acos(sin(acos(powerFactorInductance) - acos(ratedPowerFactor)));
resistance      = powerFactorInductance * ratedVoltage * sin(alpha) / ...
                  (ratedCurrent * loadStrengthen  * sin(acos(powerFactorInductance) - acos(ratedPowerFactor)));
inductance      = kappa * resistance / (ratedFreq * 2 * pi);
alpha           = 180 - alpha / pi * 180;
end

