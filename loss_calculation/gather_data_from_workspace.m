function structParams = gather_data_from_workspace(workspaceName, numLevels, transformerCalcM)
%GATHER_DATA_FROM_WAORKSPACE 此处显示有关此函数的摘要
%   此处显示详细说明
structParams = struct();
% dataNames = {};

structsInverter = [];
structsRectifer = [];
structsCapacitor = [];
structsTransformer = [];

phaseSignatures       = ["A", "B", "C"];
transformerSignatures = ["U", "V", "W"];

for numPhase = 1 : 3
    structInverter    = struct();
    structRectifier   = struct();
    structCapacitor   = struct();
    structTransformer = struct();
    for numLevel = 1 : numLevels
        for numIgbt = 1 : 4
            currKeyName  = sprintf("I_%d%d", numLevel, numIgbt);
            currVarName  = sprintf("I_IGBT_%d%d_%s", numLevel, numIgbt, phaseSignatures(numPhase));
            currVariable = evalin(workspaceName, currVarName);
            structInverter.(currKeyName) = currVariable;
            clearExpression = sprintf('clear("%s")', currVarName);
            evalin('base', clearExpression);

            voltKeyName  = sprintf("V_%d%d", numLevel, numIgbt);
            voltVarName  = sprintf("V_IGBT_%d%d_%s", numLevel, numIgbt, phaseSignatures(numPhase));
            voltVariable = evalin(workspaceName, voltVarName);
            structInverter.(voltKeyName) = voltVariable;
            clearExpression = sprintf('clear("%s")', voltVarName);
            evalin('base', clearExpression);
        end

        for numFwd = 1 : 4
            currKeyName  = sprintf("I_DIODE_%d%d", numLevel, numFwd);
            currVarName  = sprintf("I_DIODE_%d%d_%s", numLevel, numFwd, phaseSignatures(numPhase));
            currVariable = evalin(workspaceName, currVarName);
            structInverter.(currKeyName) = currVariable;
            clearExpression = sprintf('clear("%s")', currVarName);
            evalin('base', clearExpression);

            voltKeyName  = sprintf("V_DIODE_%d%d", numLevel, numFwd);
            voltVarName  = sprintf("V_DIODE_%d%d_%s", numLevel, numFwd, phaseSignatures(numPhase));
            voltVariable = evalin(workspaceName, voltVarName);
            structInverter.(voltKeyName) = voltVariable;
            clearExpression = sprintf('clear("%s")', voltVarName);
            evalin('base', clearExpression);
        end

        for numRect = 1 : 6
            currKeyName  = sprintf("I_DIODE_%d%d", numLevel, numRect);
            currVarName  = sprintf("RECT_%d%d_%s", numLevel, numRect, phaseSignatures(numPhase));
            currVariable = evalin(workspaceName, currVarName);
            structRectifier.(currKeyName) = currVariable;
            clearExpression = sprintf('clear("%s")', currVarName);
            evalin('base', clearExpression);

            voltKeyName  = sprintf("V_DIODE_%d%d", numLevel, numRect);
            voltVarName  = sprintf("V_RECT_%d%d_%s", numLevel, numRect, phaseSignatures(numPhase));
            voltVariable = evalin(workspaceName, voltVarName);
            structRectifier.(voltKeyName) = voltVariable;
            clearExpression = sprintf('clear("%s")', voltVarName);
            evalin('base', clearExpression);
        end

        
        currKeyName  = sprintf("capCurr%d", numLevel);
        % currVarName  = sprintf("transformerCurrent%s%d%s", phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
        currVarName  = sprintf("CAP_CURR_%d_%s", numLevel, phaseSignatures(numPhase));
        currVariable = evalin(workspaceName, currVarName);
        structCapacitor.(currKeyName) = currVariable;
        clearExpression = sprintf('clear("%s")', currVarName);
        evalin('base', clearExpression);

        voltKeyName  = sprintf("capVolt%d", numLevel);
        voltVarName  = sprintf("CAP_VOLT_%d_%s", numLevel, phaseSignatures(numPhase));
        voltVariable = evalin(workspaceName, voltVarName);
        structCapacitor.(voltKeyName) = voltVariable;
        clearExpression = sprintf('clear("%s")', voltVarName);
        evalin('base', clearExpression);


        for numTrans = 1 : 3
            currKeyName  = sprintf("transCurr%d%s", numLevel, transformerSignatures(numTrans));
            if transformerCalcM == 1
              currVarName  = sprintf("transformerCurrent%s%d%s", phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
            else
              currVarName  = sprintf("transformerCurrent%d%d%s", numLevel, numTrans, phaseSignatures(numPhase));
            end
            currVariable = evalin(workspaceName, currVarName);
            structTransformer.(currKeyName) = currVariable;
            clearExpression = sprintf('clear("%s")', currVarName);
            evalin('base', clearExpression);

            voltKeyName  = sprintf("transVolt%d%s", numLevel, transformerSignatures(numTrans));
            voltVarName  = sprintf("transformerVoltage%s%d%s", phaseSignatures(numPhase), numLevel, transformerSignatures(numTrans));
            % voltVarName  = sprintf("transformerVoltage%d%d%s", numPhase, numLevel, phaseSignatures(numPhase));
            voltVariable = evalin(workspaceName, voltVarName);
            structTransformer.(voltKeyName) = voltVariable;
            clearExpression = sprintf('clear("%s")', voltVarName);
            evalin('base', clearExpression);
        end
    end
    structsInverter    = [structsInverter, structInverter];       %#ok<AGROW> 
    % structRectifier
    structsRectifer    = [structsRectifer, structRectifier];      %#ok<AGROW> 
    % structTransformer
    structsCapacitor   = [structsCapacitor, structCapacitor];     %#ok<AGROW> 
    structsTransformer = [structsTransformer, structTransformer]; %#ok<AGROW> 
end

% for numPhase

structTotalTransformer = struct();

for numTransMain = 1 : 3
    currKeyName  = sprintf("transCurrMain%s", transformerSignatures(numTransMain));
    currVarName  = sprintf("transformerCurrentMain%s", transformerSignatures(numTransMain));
    currVariable = evalin(workspaceName, currVarName);
    structTotalTransformer.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    voltKeyName  = sprintf("transVoltMain%s", transformerSignatures(numTransMain));
    voltVarName  = sprintf("transformerVoltageMain%s", transformerSignatures(numTransMain));
    voltVariable = evalin(workspaceName, voltVarName);
    structTotalTransformer.(voltKeyName) = voltVariable;
    clearExpression = sprintf('clear("%s")', voltVarName);
    evalin('base', clearExpression);

    currKeyName  = sprintf("transCurrOut%s", transformerSignatures(numTransMain));
    currVarName  = sprintf("transformerCurrentOut%s", transformerSignatures(numTransMain));
    currVariable = evalin(workspaceName, currVarName);
    structTotalTransformer.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    voltKeyName  = sprintf("transVoltOut%s", transformerSignatures(numTransMain));
    voltVarName  = sprintf("transformerVoltageOut%s", transformerSignatures(numTransMain));
    voltVariable = evalin(workspaceName, voltVarName);
    structTotalTransformer.(voltKeyName) = voltVariable;
    clearExpression = sprintf('clear("%s")', voltVarName);
    evalin('base', clearExpression);

    currKeyName  = sprintf("transCurrMain%sNachfilter", transformerSignatures(numTransMain));
    currVarName  = sprintf("transformerCurrentMain%sNachfilter", transformerSignatures(numTransMain));
    currVariable = evalin(workspaceName, currVarName);
    structTotalTransformer.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    voltKeyName  = sprintf("transVoltMain%sNachfilter", transformerSignatures(numTransMain));
    voltVarName  = sprintf("transformerVoltageMain%sNachfilter", transformerSignatures(numTransMain));
    voltVariable = evalin(workspaceName, voltVarName);
    structTotalTransformer.(voltKeyName) = voltVariable;
    clearExpression = sprintf('clear("%s")', voltVarName);
    evalin('base', clearExpression);

    currKeyName  = sprintf("transCurrMain%sVorfilter", transformerSignatures(numTransMain));
    currVarName  = sprintf("transformerCurrentMain%sVorfilter", transformerSignatures(numTransMain));
    currVariable = evalin(workspaceName, currVarName);
    structTotalTransformer.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    voltKeyName  = sprintf("transVoltMain%sVorfilter", transformerSignatures(numTransMain));
    voltVarName  = sprintf("transformerVoltageMain%sVorfilter", transformerSignatures(numTransMain));
    voltVariable = evalin(workspaceName, voltVarName);
    structTotalTransformer.(voltKeyName) = voltVariable;
    clearExpression = sprintf('clear("%s")', voltVarName);
    evalin('base', clearExpression);

    currKeyName  = sprintf("transCurrMain%sZwischenCap", transformerSignatures(numTransMain));
    currVarName  = sprintf("transformerCurrentMain%sZwischenCap", transformerSignatures(numTransMain));
    currVariable = evalin(workspaceName, currVarName);
    structTotalTransformer.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    voltKeyName  = sprintf("transVoltMain%sZwischenCap", transformerSignatures(numTransMain));
    voltVarName  = sprintf("transformerVoltageMain%sZwischenCap", transformerSignatures(numTransMain));
    voltVariable = evalin(workspaceName, voltVarName);
    structTotalTransformer.(voltKeyName) = voltVariable;
    clearExpression = sprintf('clear("%s")', voltVarName);
    evalin('base', clearExpression);
end

structTotalHarmonic = struct();

for numHarmonicNum = 1 : 3

    currKeyName  = sprintf("inputCurr%s", transformerSignatures(numHarmonicNum));
    currVarName  = sprintf("inputCurrent%s", transformerSignatures(numHarmonicNum));
    currVariable = evalin(workspaceName, currVarName);
    structTotalHarmonic.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

    voltKeyName  = sprintf("outputVolt%s", transformerSignatures(numHarmonicNum));
    voltVarName  = sprintf("outputVoltage%s", transformerSignatures(numHarmonicNum));
    voltVariable = evalin(workspaceName, voltVarName);
    structTotalHarmonic.(voltKeyName) = voltVariable;
    clearExpression = sprintf('clear("%s")', voltVarName);
    evalin('base', clearExpression);

    currKeyName  = sprintf("outputCurr%s", transformerSignatures(numHarmonicNum));
    currVarName  = sprintf("outputCurrent%s", transformerSignatures(numHarmonicNum));
    currVariable = evalin(workspaceName, currVarName);
    structTotalHarmonic.(currKeyName) = currVariable;
    clearExpression = sprintf('clear("%s")', currVarName);
    evalin('base', clearExpression);

end

structParams.("structsInverter")        = structsInverter;
structParams.("structsRectifer")        = structsRectifer;
structParams.("structsCapacitor")       = structsCapacitor;
structParams.("structsTransformer")     = structsTransformer;
structParams.("structTotalTransformer") = structTotalTransformer;
structParams.("structTotalHarmonic")    = structTotalHarmonic;
end

