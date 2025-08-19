function [outputVoltage, outputCurrent, capacity, minSci, maxSci, busCap, dataLen] = read_sim_params(fileName)
[num, ~, ~]   = xlsread(fileName);

outputVoltage = num(:, 1);
outputCurrent = num(:, 2);
capacity      = num(:, 4);
minSci        = num(:, 5);
maxSci        = num(:, 6);
busCap        = num(:, 7);

dataLen       = length(capacity);

end