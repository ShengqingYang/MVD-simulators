function [databankPath, saveFilePath] = get_loss_path(basePath, inputVoltage, outputCurr, equiSci, numLevels)
%% Current level regulating
if outputCurr <= 80
  outputCurr = 80;
elseif outputCurr <= 560
  outputCurr = 560;
% elseif outputCurr <= 1250
%   outputCurr = 1250;
else
  outputCurr = 1250;
end
%% get path
ostype         = evalin("base", "osType");
if ostype == "windows"
  databankPath = sprintf('%s\\powerDevices\\%dA\\%dV\\', basePath, outputCurr, inputVoltage);
else
  databankPath = sprintf('%s/powerDevices/%dA/%dV/', basePath, outputCurr, inputVoltage);
end


pcMethod       = "sim";

if ostype == "windows"
  saveFilePath = sprintf("%s\\simulation_results\\LossFiles\\%dA\\%s%dLevelsSCI%d%%\\", basePath, outputCurr, pcMethod, numLevels, equiSci);
else
  saveFilePath = sprintf("%s/simulation_results/LossFiles/%dA/%s%dLevelsSCI%d%%/", basePath, outputCurr, pcMethod, numLevels, equiSci);
end
end