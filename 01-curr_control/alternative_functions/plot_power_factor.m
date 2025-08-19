function powerFactor = plot_power_factor(workspaceName, numLevels, avrPower)
phaseMarks   = ['A', 'B', 'C'];
powerfactors = [];
for phaseNum = 1 : 3
    for levelNum = 1 : numLevels
        currVarName = sprintf("powerFactor%s%d", phaseMarks(phaseNum), levelNum);
        currVariable = evalin(workspaceName, currVarName);
        powerfactors = [powerfactors, currVariable]; %#ok<*AGROW>
    end
end

[pfRows, pfCols] = size(powerfactors);
powerFactor = zeros(pfRows, 1);
for pfCol = 1 : pfCols
    powerFactor = powerFactor + powerfactors(:, pfCol);
end

powerFactor = powerFactor / pfCols;

powerfactor = mean(powerFactor(floor(length(powerFactor)) : end));

timeSeq = evalin(workspaceName, "tout");
figure;
plot(timeSeq, powerFactor);
grid on;
xlim([timeSeq(1), timeSeq(end)]);
xlabel("Time [s]");
ylabel("Power factor");
titContent = sprintf("Average power factor is %.2f with input power %.2fMW", powerfactor, avrPower * 1e-6);
title(titContent, "FontWeight", "bold");
end

