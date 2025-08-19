function [databankPath, saveFilePath] = get_loss_path(basePath, outputCurr, powerControl, numLevels)
%% Current level regulating
if outputCurr <= 80
  outputCurr = 80;
elseif outputCurr <= 560
  outputCurr = 560;
elseif outputCurr <= 1250
  outputCurr = 1250;
end
%% get path
ostype         = evalin("base", "osType");
if ostype == "windows"
  databankPath = sprintf('%s\\powerDevices\\%dA\\', basePath, outputCurr);
else
  databankPath = sprintf('%s/powerDevices/%dA/', basePath, outputCurr);
end

switch powerControl
  case 1
    pcMethod = "QChange";
  case 2
    pcMethod = "CurrChange";
end
if ostype == "windows"
  saveFilePath = sprintf("%s\\simulation_results\\LossFiles\\%s%dLevels\\%dA\\", basePath, pcMethod, numLevels, outputCurr);
else
  saveFilePath = sprintf("%s/simulation_results/LossFiles/%s%dLevels/%dA/", basePath, pcMethod, numLevels, outputCurr);
end
end