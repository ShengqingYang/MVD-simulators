function [L_trans, R_trans]  = manufacturer_transformer_impedances(primaryVoltage, secondaryVoltage, originalOutputCurr, gridFreq, imagRealRatio, ...
                                                                   equiTransImpedances, numLevels, calibratingFactor)


switch numLevels
  case 3
    equiTransShortImpedance       = [ 7.09, 6.06, 5.21, 4.52, 3.98;
                                      3.46, 3.28, 3.23, 3.32, 3.55;
                                      6.97, 5.97, 5.14, 4.46, 3.94];
  case 5
    equiTransShortImpedance       = [ 7.09, 6.06, 5.21, 4.52, 3.98;
                                      3.46, 3.28, 3.23, 3.32, 3.55;
                                      6.97, 5.97, 5.14, 4.46, 3.94];
  case 8
    equiTransShortImpedance       = [ 5.84, 5.42, 5.03, 4.63, 4.33, 4.07, 3.84, 3.64;
                                      3.30, 3.27, 3.25, 3.20, 3.19, 3.24, 3.28, 3.32;
                                      3.64, 3.87, 4.13, 4.36, 4.67, 5.06, 5.43, 5.88];
    
end


[~, cols]                  = size(equiTransShortImpedance);

minEquiImpedance           = min(min(equiTransShortImpedance));
equiTransShortImpedance    = (equiTransShortImpedance - minEquiImpedance) / (cols * calibratingFactor);
averageEquiImpedance       = max(max(equiTransShortImpedance)) / 2;

equiTransShortImpedance    = equiTransShortImpedance - averageEquiImpedance + equiTransImpedances(1) * 1e2;


impedanzStochastikProzent  = 0;

L_trans = zeros(3, 5, 4);
R_trans = zeros(3, 5, 4);

L_trans_4 = 0;
R_trans_4 = 0;
counter   = 0;

for phaseNum = 1 : 3
  for levelNum = 1 : numLevels
    equiTransImpedances(1) = equiTransShortImpedance(phaseNum, levelNum) * 1e-2;
    [l_trans, r_trans]     = transformer_params_calc(primaryVoltage, secondaryVoltage, originalOutputCurr, gridFreq, imagRealRatio, ...
                                                              equiTransImpedances, numLevels, impedanzStochastikProzent);
    for num = 1 : 3
      L_trans(phaseNum, levelNum, num) = l_trans(phaseNum, levelNum, num);
      R_trans(phaseNum, levelNum, num) = r_trans(phaseNum, levelNum, num);
    end
    L_trans_4 = L_trans_4 + l_trans(phaseNum, levelNum, 4);
    R_trans_4 = R_trans_4 + r_trans(phaseNum, levelNum, 4);
    counter   = counter + 1;
  end
end

for phaseNum = 1 : 3
  for levelNum = 1 : numLevels
    L_trans(phaseNum, levelNum, 4) = L_trans_4 / counter;
    R_trans(phaseNum, levelNum, 4) = R_trans_4 / counter;
  end
end

end