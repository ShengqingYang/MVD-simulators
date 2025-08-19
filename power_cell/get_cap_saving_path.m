function [filePathCap, filePathLoss, filePathTrans] = get_cap_saving_path(enableTransParamsCalc, osType)
if enableTransParamsCalc == true
  capFileName  = "capInfosTransParams1.xlsx";
else
  capFileName  = "capInfosTransParams2.xlsx";
end
if osType == "windows"
  lossFilePath  = "simulation_results\LossFiles";
  capFilePath   = "simulation_results\capacitorFiles";
  transFilePath = "simulation_results\transformerFiles";
  filePath      = strcat(pwd, '\', capFilePath);
  filePathCap   = strcat(pwd, '\', capFilePath, '\', capFileName);
  filePathLoss  = strcat(pwd, '\', lossFilePath);
  filePathTrans = strcat(pwd, '\', transFilePath);
elseif osType == "linux"
  lossFilePath  = "simulation_results/LossFiles";
  capFilePath   = "simulation_results/capacitorFiles";
  transFilePath = "simulation_results/transformerFiles";
  filePath      = strcat(pwd, '/', capFilePath);
  filePathCap   = strcat(pwd, '/', capFilePath, '/', capFileName);
  filePathLoss  = strcat(pwd, '/', lossFilePath);
  filePathTrans = strcat(pwd, '/', transFilePath);
end
if ~exist(filePath, 'dir')
  mkdir(filePath);
end
end
