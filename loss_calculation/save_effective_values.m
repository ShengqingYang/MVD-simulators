function save_effective_values(totalEffectiveValues, filepath, numLevel, plotInfo)
%SAVE_TRANS_INFO Summary of this function goes here
%   Detailed explanation goes here
ostype         = evalin("base", "osType");
switch plotInfo(1)
  case 1
    subDirName = sprintf("effectiveValuesQchange%dLevels%.2fA", numLevel, plotInfo(2));
  case 2
    subDirName = sprintf("effectiveValuesCurrChange%dLevels%.2fA", numLevel, plotInfo(2));
end
if     ostype == "windows"
  dirName     = sprintf("%s\\simulation_results\\effectiveValues\\%s\\", filepath, subDirName);
elseif ostype == "linux"
  dirName     = sprintf("%s/simulation_results/effectiveValues/%s/", filepath, subDirName);
end

if ~exist(dirName, 'dir')
  mkdir(dirName);
end

sheetName = "effective values";
effectiveVoltage = totalEffectiveValues(:, 1);
effectiveInCurr  = totalEffectiveValues(:, 2);
effectiveOutCurr = totalEffectiveValues(:, 3);

dataTable        = table(effectiveVoltage, effectiveInCurr, effectiveOutCurr);
fileName         = sprintf('Effective values with %d levels.xlsx', numLevel);
writetable(dataTable, strcat(dirName, fileName), 'Sheet', sheetName);
end

