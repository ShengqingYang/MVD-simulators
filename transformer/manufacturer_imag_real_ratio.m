function [equiTransImpedance, equiTransOpenCircuitImpedance, imagRealRatio] = manufacturer_imag_real_ratio(numLevels)
switch numLevels
  case 3
    equiTransImpedance              = 6.28;
    equiTransOpenCircuitImpedance   = 0.61;
    imagRealRatio                   = [2.678, 3.322];
  case 5
    equiTransImpedance              = 6.28;
    equiTransOpenCircuitImpedance   = 0.61;
    imagRealRatio                   = [2.678, 3.322];
  
end