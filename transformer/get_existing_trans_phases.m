function transformerPhaseShifts = get_existing_trans_phases(osType, savepath, databankPath, transName)
if osType == "windows"
  savepath = sprintf("%s\\transformer\\%s\\", databankPath, transName);
elseif osType == "linux"
  savepath = sprintf("%s/transformer/%s/", databankPath, transName);
end

if ~exist(savepath, 'dir')
  mkdir(savepath)
end
transformerPhaseShifts = load(savepath + "transformerPhaseShifts.mat");
end