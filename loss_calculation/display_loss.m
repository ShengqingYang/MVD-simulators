function totalLoss = display_loss(structLossInfo, numLevels)
%% 
for numPhase = 1 : 3
    condLoss = 0;
    switchLoss = 0;
    for numLevel = 1 : numLevels
        for numIgbt = 1 : 4
            igbtCondLossKey = sprintf("condLossIgbt%d", numLevel);
            fprintf(">> Conduction loss of IGBT %d%d is %f. \n", numLevel, numIgbt, structLossInfo.(igbtCondLossKey)(numIgbt));
            condLoss = condLoss + structLossInfo.(igbtCondLossKey)(numIgbt);
            igbtSwitchLossKey = sprintf("switchLossIgbt%d", numLevel);
            fprintf(">> Switch loss of IGBT %d%d is %f. \n", numLevel, numIgbt, structLossInfo.(igbtSwitchLossKey)(numIgbt));
            switchLoss = switchLoss + structLossInfo.(igbtSwitchLossKey)(numIgbt);
            fprintf(">> \n");
        end

        for numFwd = 1 : 4
            fwdCondLossKey = sprintf("condLossFwd%d", numLevel);
            fprintf(">> Conduction loss of free wheeling diode %d%d is %f. \n", numLevel, numFwd, structLossInfo.(fwdCondLossKey)(numFwd));
            condLoss = condLoss + structLossInfo.(fwdCondLossKey)(numFwd);
            fwdSwitchLossKey = sprintf("switchLossFwd%d", numLevel);
            fprintf(">> Switch loss of free wheeling diode %d%d is %f. \n", numLevel, numFwd, structLossInfo.(fwdSwitchLossKey)(numFwd));
            switchLoss = switchLoss + structLossInfo.(fwdSwitchLossKey)(numFwd);
            fprintf(">> \n");
        end

        for numRect = 1 : 6
            rectCondLossKey = sprintf("condLossRect%d", numLevel);
            fprintf(">> Conduction loss of rectifier diode %d%d is %f. \n", numLevel, numRect, structLossInfo.(rectCondLossKey)(numRect));
            condLoss = condLoss + structLossInfo.(rectCondLossKey)(numRect);
            fprintf(">> \n");
        end
    end
    fprintf(">> \n");
end
%% 
totalLoss = condLoss + switchLoss;
fprintf(">> Total loss is %f. \n", totalLoss);
disp(">> ");
end