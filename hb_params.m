clear;
close all;
warning('off');
% bdclose('all');
restoredefaultpath;
savepath;
info = rendererinfo;
close all;
if ~contains(info.Vendor, "NVIDIA")
  set(0, 'DefaultFigureRenderer', 'painters');
end
restoredefaultpath;
%% loading path
addpath("h_bridge");
addpath("power_cell");
addpath("params_of_load");
addpath("loss_calculation");
addpath("transformer");
addpath("simulink_models");
addpath("spectral_analysis");
addpath("alternative_funcs");
addpath("device_params");
%% Set operation system type
osType                           = get_os_type();
%% load simulation parameters
[outputVoltages, outputCurrents, transformerCapacities, minSci, maxSci, busCap, dataLen] = read_sim_params("device_params.xlsx");
%% Parametereinstellung fuer das ganze GeraetratedTHDMax * 1e2
seriesResistancePowerCell        = 3.75e-5;
seriesInductancePowerCell        = 4.28e-8;
parallelResistancePowerCell      = 0.1e-9;
parallelInductancePowerCell      = 4.7e-10;

seriesResistanceMachineInput     = 1e-9;
seriesInductanceMachineInput     = 1e-9;
parallelResistanceMachineInput   = 1e-9;
parallelCapacitanceMachineInput  = 0;

seriesResistanceMachineOutput    = 1e-9;
seriesInductanceMachineOutput    = 1e-9;
parallelResistanceMachineOutput  = 1e-9;
parallelCapacitanceMachineOutput = 0;

snubberResistanceIGBT            = 1e4;
snubberCapacitanceIGBT           = inf;
snubberResistanceFWD             = 1e4;
snubberCapacitanceFWD            = inf;
snubberResistanceRect            = 1e4;
snubberCapacitanceRect           = inf;
%% Parameters for power devices
forwardingVoltageIGBT            = 0.01;
forwardingVoltageFWD             = 0.01;
forwardingVoltageRect            = 0.01;

slopeResistanceIGBT              = 1e-4;
slopeResistanceFWD               = 1e-4;
slopeResistanceRect              = 1.75e-4;

%% configuration
enableTransPhasesCalc         = 4;     % 1: generate new unbalanced transformer phases    2: load existing transformer phases 3: use parameters from manufacturers 4: ideal parameters
enableTransParamsCalc         = 4;     % 1: generate new unbalanced transformer impedance 2: load existing impedance          3. use parameters from manufacturers 4: ideal parameters

ifplot                        = 0;

secondaryVoltageGenMeothod    = 4;
secondaryVoltageTolerance     = 10e-2;
transformerCalcM              = 2;
pickTimeParamsters            = 2;
%% Temporal parameters:
switch pickTimeParamsters
  case 1 % Current analysis
    T_start                = 0;
    T_end                  = 3.2; % For special working condition, This shall be 0.13
    plotRetard             = 3.0;
    plotPreact             = 0;
    fs                     = 173011;
  case 2 % General parameter analysis
    T_start                = 0;
    T_end                  = 0.26; % For special working condition, This shall be 0.13
    plotRetard             = 0.22;
    plotPreact             = 0;
    fs                     = 13371; % 11371
  case 3 % Output voltage analysis, used for severe operating condition
    T_start                = 0;
    T_end                  = 0.042; % For special working condition, This shall be 0.13
    plotRetard             = 0.02;
    plotPreact             = 0;
    fs                     = 573011;
end
dt                     = 1 / fs;
T_step                 = 0.0001;
deadTime               = 8;  % us
% T_step                 = 100;
%% Power source parameters
ovc                    = 1;
tapping                = 0; % Percentage

gridPhases             = [0, 120, 240] + 99;
gridFreq               = 50;                        % [Hz]  frequency of grid electicity

igbtParallelNum        = 1;
fwdParallelNum         = igbtParallelNum;

voltCalibratingRef     = 2800;   % This refers to voltage sustainability of IGBT of 4500V.
%% Modulation parameters
harmonicWaveInjection                = 1;
modulationDegree                     = 1.15;   % power factor = 0.88
loadStrengthen                       = 1; % power factor = 0.88
% modulationDegree                     = 0.99;
% loadStrengthen                       = 1.015;
outputFreq                           = 50;
triangleWaveFreq                     = 610;
deltaPhaseBaseWave                   = 0;
deltaPhaseTriangleWave               = 0;
%% Mains capacitor parameter
capacitanceAmpereRatio = 20;
equiResistanceBusCap   = 1e-4;

dischargeResistance    = 18e3;
%% Switch loss parameters
% minimum value for switch loss
switchOnLossThreshold  = 0;
switchOffLossThreshold = 0;
recoveryLossThreshold  = 0;
%% Load parameters
L            = 6.4e-3;

simLength    = dataLen;

powerFactors = zeros(simLength, 1);

for powerfactorId = 1 : simLength
  powerFactors(powerfactorId) = (powerfactorId - 1) * 1 / (simLength - 1);
end

maxVoltCap           = zeros(size(powerFactors));
minVoltCap           = zeros(size(powerFactors));
avrVoltCap           = zeros(size(powerFactors));
percOver2800         = zeros(size(powerFactors));
percOver3000         = zeros(size(powerFactors));

structLossA          = [];
structLossB          = [];
structLossC          = [];

transTotalPowers     = [];
totalOutPowers       = [];
totalEffectiveValues = [];
%% working simulation
originalmodulationDegree = modulationDegree;
originalOutputFreq       = outputFreq;
originalPowerFactor      = 0.88;
originalEquiImpedance    = [6, 9];

originalplotRetard       = plotRetard;
originalplotPreact       = plotPreact;
originalT_end            = T_end;

originalCapacitanceAmpereRatio = capacitanceAmpereRatio;
capacitanceAmpereRatios = zeros(simLength, 1);
loadingPercentages      = zeros(simLength, 1);
simNameVec              = [];
%% Running!
for numSim = 1 : simLength
  clc;
  for numSci = 1 : 2
    ratedVoltage           = outputVoltages(numSim) * 1e3;
    if ratedVoltage == 6.6e3
      numLevels              = 5;
      inputEffectiveVoltage  = 740;
    elseif ratedVoltage == 11e3
      numLevels              = 9;
      inputEffectiveVoltage  = 720;
    end
    busVoltageInit           = inputEffectiveVoltage * sqrt(2);
    simName      = sprintf("hb_simulink_%d_level.slx", numLevels);
    if numSim > 1 && (isempty(simNameVec) || simNameVec(end) ~= simName)
      simNameVec   = [simNameVec, simName];
    end
    [baseWavePhases, triangleWavePhases] = get_modulation_phases(deltaPhaseBaseWave, deltaPhaseTriangleWave, numLevels);
    ratedGridVoltage       = ratedVoltage * (1 + tapping * 1e-2);
    gridVoltageEffect      = ratedGridVoltage;
    ratedSecondaryVoltage  = inputEffectiveVoltage * gridVoltageEffect / ratedGridVoltage;
  
    gridVoltageAmplitude   = gridVoltageEffect * sqrt(2) / sqrt(3);
  
    primaryVoltage         = gridVoltageAmplitude / sqrt(2) * sqrt(3);

    U = inputEffectiveVoltage * sqrt(2) * numLevels;    % [V]   Amplitude of U-phase from grid
    V = inputEffectiveVoltage * sqrt(2) * numLevels;    % [V]   Amplitude of V-phase from grid
    W = inputEffectiveVoltage * sqrt(2) * numLevels;    % [V]   Amplitude of W-phase from grid

    gridAmplitudes         = [gridVoltageAmplitude, gridVoltageAmplitude, gridVoltageAmplitude];
    if ifplot == 0 && numSim == simLength
      ifplot = 1;
    end
    
    outputCurrent                = outputCurrents(numSim);
    capacitanceBusCap            = busCap(numSim) * 1e-6;
    capacitanceAmpereRatio       = busCap(numSim) / outputCurrent;
    powerFactor                  = originalPowerFactor;
    modulationDegree             = originalmodulationDegree;
  
    [T_start, T_end, lengthHeader, lengthEnd] = sim_temporal_params_calc(T_start, T_end, plotRetard, plotPreact, gridFreq, outputFreq);
    loadVoltage                    = ratedVoltage;
    transformerDeltaPhase           = 0;

    if numSci == 1
      equiTransImpedance            = minSci(numSim);
    else
      equiTransImpedance            = maxSci(numSim);
    end

    equiTransOpenCircuitImpedance = 0.7;
    imagRealRatio                 = [2.32, 3.24];
    equiTransImpedances           = [equiTransImpedance * 1e-2, equiTransOpenCircuitImpedance * 1e-2];
    loadingPercentage             = 1;
    [loadResistance, loadInductance, performanceVector] = load_params_calc(loadVoltage, outputCurrent, loadingPercentage, outputFreq);
%% Transformer parameters
  
    transName                         = "BD20000";
    [databankPath, saveFilePath]      = get_loss_path(pwd, inputEffectiveVoltage, outputCurrent, equiTransImpedance, numLevels);

    secondaryVoltage                  = get_secondary_voltage(secondaryVoltageGenMeothod, savepath, secondaryVoltageTolerance, ratedSecondaryVoltage, numLevels);

    switch enableTransPhasesCalc
      case 1 % generate new parameters
        trPhaseStochastikAngle        = 40e-2;
        transformerPhaseShifts        = get_transformer_phases(transformerDeltaPhase, numLevels, true, trPhaseStochastikAngle);
        save_trans_params(transformerPhaseShifts, databankPath, transName, numLevels, 2);
      case 2 % load existing parameters
        if osType == "windows"
          savepath = sprintf("%s\\transformer\\%s\\", databankPath, transName);
        elseif osType == "linux"
          savepath = sprintf("%s/transformer/%s/", databankPath, transName);
        end

        if ~exist(savepath, 'dir')
          mkdir(savepath)
        end
        load(savepath + "transformerPhaseShifts.mat");
      case 3 % use manufacturer's parameters
        useRealVals                   = true;
        pickWhich                     = 2;
        plusOrMinus                   = 1;
        transformerPhaseShifts        = manufacturer_transformer_phases(numLevels, useRealVals, pickWhich, plusOrMinus);
      case 4 % use ideal configuration
        trPhaseStochastikAngle        = 2;
        transformerPhaseShifts        = get_transformer_phases(transformerDeltaPhase, numLevels, true, trPhaseStochastikAngle);
    end

    transformerNominalPower         = transformerCapacities(numSim);

    impedanzStochastikProzent     = 0;
    [L_trans_Dayu, R_trans_Dayu]  = transformer_params_calc(primaryVoltage, ratedSecondaryVoltage, outputCurrent, gridFreq, imagRealRatio, ...
                                                              equiTransImpedances, numLevels, impedanzStochastikProzent);
    save_trans_params([L_trans_Dayu, R_trans_Dayu], databankPath, transName, numLevels, 1);

%% Simulation and calibration for data processing
    tic;
    sim(simName, [T_start, T_end]);
    toc;
%% Gather data and parameters
    projectName                    = "GenVII";
    workspaceName                  = "base";
    structSimData                  = gather_data_from_workspace(workspaceName, numLevels, transformerCalcM);

    condLossParams                 = [forwardingVoltageIGBT, forwardingVoltageFWD, forwardingVoltageRect, ...
                                    0, 0, 0];
    thresholds                     = [-1, 10];
    systemParams                   = [dt, powerFactor];
    switchLossParams               = [switchOnLossThreshold, switchOffLossThreshold, recoveryLossThreshold, inputEffectiveVoltage * sqrt(2) / voltCalibratingRef];
    startCurrThreshold             = 0;
    % Calculating
  
    dissipation_calc(tout, ...
      numLevels, ...
      numSim, ...
      databankPath, ...
      saveFilePath, ...
      systemParams, ...
      condLossParams, ...
      switchLossParams, ...
      thresholds, ...
      structSimData, ...
      lengthHeader, ...
      lengthEnd, ...
      [igbtParallelNum, fwdParallelNum]);
  
    % Capacitor analysis
    timeSeriesForCapCalc           = tout(floor(length(tout) * lengthHeader(2)) : end);
    cap_volt_ser                   = CAP_VOLT_11_A(floor(length(CAP_VOLT_11_A) * lengthHeader(2)) : end);

    % thdMainsCapacitor    = single_phase_spectral(timeSeriesForCapCalc, cap_volt_ser_dayu, 'w', 1e4, 0);
    [maxVoltageCap, minVoltageCap, averageVoltageCap, percentageOver2800, percentageOver3000] = plot_mains_capacitor_voltage(timeSeriesForCapCalc,   ...
                                                                                                                           cap_volt_ser,           ...
                                                                                                                           powerFactor,            ...
                                                                                                                           capacitanceAmpereRatio, ...
                                                                                                                           ovc,                    ...
                                                                                                                           ifplot,                 ...
                                                                                                                           [1200, 1700],           ...
                                                                                                                           pwd);
    % clear structSimData structPolynoms;
    maxVoltCap(numSim)   = maxVoltageCap;
    minVoltCap(numSim)   = minVoltageCap;
    avrVoltCap(numSim)   = averageVoltageCap;
    percOver2800(numSim) = percentageOver2800;
    percOver3000(numSim) = percentageOver3000;
%%
    plotFreqGrenz         = 1e3;
    hammingFreqGrenz      = 90;
    shortVolRatio         = sqrt(2);
    [secTHDs, secSkins, secCurr, thdInputCurr, thdOutputCurr, thdOutputVolt, effectiveValues] = spectral_calc(structSimData, tout, numSim, plotFreqGrenz, hammingFreqGrenz, ...
                                                                                'w', outputFreq, gridFreq, pwd, numLevels, shortVolRatio, lengthHeader, ...
                                                                                lengthEnd, [equiTransImpedance, outputCurrent, ifplot]);
  %%
    get_cap_harmonic_curr_distr(numLevels, structSimData, tout, outputFreq, effectiveValues(3), osType, pwd, [equiTransImpedance, outputCurrent, ifplot], lengthHeader, lengthEnd, 0);
    fprintf(">> Simulation No. %d: Input current = %.2fA, output current = %.2fA, output voltage = %.2fV.\n", numSim, effectiveValues(2), effectiveValues(3), effectiveValues(1));
    totalEffectiveValues  = [totalEffectiveValues; effectiveValues]; %#ok<*AGROW>
  end
end
%% Pack all data
[filePathCap, ~, ~] = get_cap_saving_path(enableTransParamsCalc, osType);
%% Data saver
save_mains_capacitor_info(powerFactors, maxVoltCap, minVoltCap, avrVoltCap, percOver2800, percOver3000, filePathCap);
save_effective_values(totalEffectiveValues, pwd, numLevels, [powerControl, outputCurrent]);
for simNameNum = 1 : 2
  simName = simNameVec(simNameNum);
  delete(strcat(simName, "c"));
end
