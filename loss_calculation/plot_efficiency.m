function plot_efficiency(powerControl, simLen, filePath, numLevels, plotInfo)
%PLOT_EFFICIENCY 此处显示有关此函数的摘要
%   此处显示详细说明

ostype         = evalin("base", "osType");

%% Get m
% dm = 1 / simLen;
m  = zeros(simLen, 1);
for i = 1 : simLen
    m(i) = i / simLen;
end
if powerControl == 3
    for im = 1 : simLen
        m(im) = m(im) ^ 2 * 1e2;
    end
end
%% load data
if ostype == "windows"
  transMatPath  = "simulation_results\transformerMats";
  transFilePath = "simulation_results\transformerFiles";
  switch plotInfo(1)
    case 1
      dirPathTrans  = sprintf("%s\\%s\\efficienciesQchange%dLevels%dA\\", filePath, transMatPath, numLevels, plotInfo(2));
      filePathTrans = sprintf("%s\\%s\\efficienciesQchange%dLevels%dA\\", filePath, transFilePath, numLevels, plotInfo(2));
    case 2
      dirPathTrans  = sprintf("%s\\%s\\efficienciesCurrChange%dLevels%dA\\", filePath, transMatPath, numLevels, plotInfo(2));
      filePathTrans = sprintf("%s\\%s\\efficienciesCurrChange%dLevels%dA\\", filePath, transFilePath, numLevels, plotInfo(2));
  end
elseif ostype == "linux"
  transMatPath  = "simulation_results/transformerMats";
  transFilePath = "simulation_results/transformerFiles";
  switch plotInfo(1)
    case 1
      dirPathTrans  = sprintf("%s/%s/efficienciesQchange%dLevels%dA/", filePath, transMatPath, numLevels, plotInfo(2));
      filePathTrans = sprintf("%s/%s/efficienciesQchange%dLevels%dA/", filePath, transFilePath, numLevels, plotInfo(2));
    case 2
      dirPathTrans  = sprintf("%s/%s/efficienciesCurrChange%dLevels%dA/", filePath, transMatPath, numLevels, plotInfo(2));
      filePathTrans = sprintf("%s/%s/efficienciesCurrChange%dLevels%dA/", filePath, transFilePath, numLevels, plotInfo(2));
  end
end

if ~exist(dirPathTrans, "dir")
  mkdir(dirPathTrans);
end


if ~mat_generator(filePathTrans, dirPathTrans, ostype)
    namelist = dir(dirPathTrans + '*.mat');
    file_name{1} = namelist(1).name;
    loadData = load(dirPathTrans + file_name{1});
    data = loadData.data;
    transformerEffeciency = cell2mat(data(:, 2));
    inverterEffeciency    = cell2mat(data(:, 3));
    wholeDeviceEffeciency = cell2mat(data(:, 4));
    for i = 1 : simLen
        transformerEffeciency(i) = transformerEffeciency(i) * 1e2;
        inverterEffeciency(i)    = inverterEffeciency(i) * 1e2;
        wholeDeviceEffeciency(i) = wholeDeviceEffeciency(i) * 1e2;
    end
    efficiencyFgHandle = figure;
    sgtitle("Efficiency curves");
    subplot(2, 1, 1);
    plot(m, inverterEffeciency);
    title("Efficiency curve of inverter");
    grid on;
    xlabel("Loading percentage [%]");
    ylabel("Efficiency [%]");
    subplot(2, 1, 2);
    plot(m, transformerEffeciency);
    grid on;
    hold on;
    plot(m, wholeDeviceEffeciency);
    xlabel("Loading percentage [%]");
    ylabel("Efficiency [%]");
    title("Efficiency curve of transformer and whole device");
    legend("Tranformer", "Whole device");

    switch plotInfo(1)
      case 1
        subDirName = sprintf("efficienciesQchange%dLevels%dA", numLevels, plotInfo(2));
      case 2
        subDirName = sprintf("efficienciesChange%dLevels%dA", numLevels, plotInfo(2));
    end
    if ostype == "windows"
      dirName    = sprintf("%s\\simulation_results\\figures\\%s\\", filePath, subDirName);
    elseif ostype == "linux"
      dirName    = sprintf("%s/simulation_results/figures/%s/", filePath, subDirName);
    end

    if ~exist(dirName, 'dir')
      mkdir(dirName);
    end
    if ostype == "windows"
      graficName = sprintf("%s\\efficiencyFDiagram.jpg", dirName);
    elseif ostype == "linux"
      graficName = sprintf("%s/efficiencyFDiagram.jpg", dirName);
    end
    print(efficiencyFgHandle, '-djpeg', graficName);
end
end

function status = mat_generator(transFilePath, transMatPath, ostype)
if ostype == "windows"
  command = "python mat_generator_windows.py " + transFilePath + " " + transMatPath;
elseif ostype == "linux"
  command = "/home/shengqing/anaconda3/bin/python mat_generator_linux.py " + transFilePath + " " + transMatPath;
end
status = system(command);
end