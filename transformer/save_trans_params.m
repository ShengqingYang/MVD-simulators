function save_trans_params(transParams, databankPath, transName, numLevels, saveWho)
ostype         = evalin("base", "osType");
if ostype == "windows"
  if ~exist(databankPath + "\transformer\" + transName, 'dir')
    mkdir(databankPath + "\transformer\" + transName)
  end
  switch saveWho
    case 1
      L_trans_Dayu = transParams(:, 1 : numLevels, :);
      R_trans_Dayu = transParams(:, numLevels + 1 : 2 * numLevels, :);
      save(databankPath + "\transformer\" + transName + "\lTrans.mat", "L_trans_Dayu");
      save(databankPath + "\transformer\" + transName + "\rTrans.mat", "R_trans_Dayu");
    case 2
      transformerPhaseShifts = transParams;
      save(databankPath + "\transformer\" + transName + "\transformerPhaseShifts.mat", "transformerPhaseShifts");
  end
else
  if ~exist(databankPath + "/transformer/" + transName, 'dir')
    mkdir(databankPath + "/transformer/" + transName)
  end
  switch saveWho
    case 1
      L_trans_Dayu = transParams(:, 1 : numLevels, :);
      R_trans_Dayu = transParams(:, numLevels + 1 : 2 * numLevels, :);
      save(databankPath + "/transformer/" + transName + "/lTrans.mat", "L_trans_Dayu");
      save(databankPath + "/transformer/" + transName + "/rTrans.mat", "R_trans_Dayu");
    case 2
      transformerPhaseShifts = transParams;
      save(databankPath + "/transformer/" + transName + "/transformerPhaseShifts.mat", "transformerPhaseShifts");
  end
end
end