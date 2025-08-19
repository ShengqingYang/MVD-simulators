function secondaryVoltage       = get_secondary_voltage(secondaryVoltageGenMeothod, savepath, secondaryVoltageTolerance, ratedSecondaryVoltage, numLevels)
secondaryVoltage = zeros(3, numLevels);
switch secondaryVoltageGenMeothod
  case 1
    for phaseNum = 1 : 3
      for levelNum = 1 : numLevels
        secondaryVoltage(phaseNum, levelNum) = ratedSecondaryVoltage * (1 + secondaryVoltageTolerance * (2 * rand(1) - 1));
      end
    end
    save(savepath + "voltTrans.mat", "secondaryVoltage");
  case 2
    load(savepath + "voltTrans.mat");
  case 3
  case 4
    for phaseNum = 1 : 3
      for levelNum = 1 : numLevels
        secondaryVoltage(phaseNum, levelNum) = ratedSecondaryVoltage;
      end
    end
end
end