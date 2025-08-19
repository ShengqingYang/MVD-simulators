function [L_trans, R_trans] = transformer_params_calc(primaryVoltage, secondaryVoltage, I, f, x_r, ita, numLevels, impedanzStochastikProzent)
%TRANSFORMER_PARAMS_CALC 此处显示有关此函数的摘要
%   此处显示详细说明
imagRealRatio = x_r(1);
magnetImagRealRatio = x_r(2);

equivalentTransformerImpedanceRatio = ita(1);
magnetequivalentTransformerImpedanceRatio = ita(2);

equivalentTransformerImpedance = primaryVoltage / (sqrt(3) * I);
actualTransformerImpedance = equivalentTransformerImpedance * equivalentTransformerImpedanceRatio;
primaryRealImpedance = actualTransformerImpedance / sqrt(imagRealRatio ^ 2 + 1);
primaryImagImpedance = imagRealRatio * primaryRealImpedance;

zigzagResistance    = primaryRealImpedance / 2;
zigzagInductance    = primaryImagImpedance / (4 * pi * f);
secondaryResistance = (secondaryVoltage / primaryVoltage) ^ 2 * zigzagResistance * 2 * 3;
secondaryInductance = (secondaryVoltage / primaryVoltage) ^ 2 * zigzagInductance * 2 * 3;

magnetImpedance     = primaryVoltage / sqrt(3) / (magnetequivalentTransformerImpedanceRatio * I);
magnetRealImpedance = magnetImpedance / sqrt(magnetImagRealRatio ^ 2 + 1);
magnetImagImpedance = magnetImagRealRatio * magnetRealImpedance;
magnetInductance    = magnetImagImpedance / (2 * pi * f);
magnetRealImpedance = magnetImagImpedance ^ 2 / magnetRealImpedance;

l_trans = [zigzagInductance * (3 * numLevels), zigzagInductance * (3 * numLevels), secondaryInductance, magnetInductance * (3 * numLevels)];
r_trans = [zigzagResistance * (3 * numLevels), zigzagResistance * (3 * numLevels), secondaryResistance, magnetRealImpedance * (3 * numLevels)];

L_trans = zeros(3, numLevels, 4);
R_trans = zeros(3, numLevels, 4);

for i = 1 : 3
  for j = 1 : numLevels
    for k = 1 : 4
      L_trans(i, j, k) = l_trans(k) * (1 + impedanzStochastikProzent * (2 * rand(1) - 1));
      R_trans(i, j, k) = r_trans(k) * (1 + impedanzStochastikProzent * (2 * rand(1) - 1));
    end
  end
end

