function [resistance, inductance] = get_load_params(loadVoltage, outputCurrent, outputFreq, originalPowerFactor, powerFactor, loadStrengthen, connection)

Z = loadVoltage / (outputCurrent  * loadStrengthen * sqrt(3));

switch connection
  case 1
    inductance = Z / (2 * pi * outputFreq * sin(acos(originalPowerFactor)));
    resistance = 2 * pi * outputFreq * inductance * tan(acos(powerFactor));
  case 2
    resistance = Z * powerFactor;
    inductance = Z * sin(acos(powerFactor)) / (2 * pi * outputFreq);
end
end