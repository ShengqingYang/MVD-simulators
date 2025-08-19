clc;
clear;
warning('off');
info = rendererinfo;
close all;
if ~contains(info.Vendor, "NVIDIA")
  % fprintf("aaa");
  set(0, 'DefaultFigureRenderer', 'painters');
end
% tic;
%%
osType                           = "linux";
%% loading path
addpath("h_bridge");
addpath("power_cell");
addpath("params_of_load");
addpath("loss_calculation");
addpath("transformer");
addpath("simulink_models");
addpath("spectral_analysis");
addpath("alternative_functions");
%% Parametereinstellung fuer das ganze Geraet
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
%%
unbalanceResistance              = [8, 6, 11];
unbalanceInductance              = [8e-4, 6e-4, 1.1e-3];
%% Parameters for power devices

forwardingVoltageIGBT            = 0.5;
forwardingVoltageFWD             = 1.38;
forwardingVoltageRect            = 1.38;

slopeResistanceIGBT              = 4.39e-4;
slopeResistanceFWD               = 4.47e-4;
slopeResistanceRect              = 4.47e-4;

busVoltageInit                   = 0 * sqrt(2);
%% configuration
enableTransPhasesCalc         = 4;     % 1: generate new unbalanced transformer phases    2: load existing transformer phases 3: use parameters from manufacturers 4: ideal parameters
enableTransParamsCalc         = 4;     % 1: generate new unbalanced transformer impedance 2: load existing impedance          3. use parameters from manufacturers 4: ideal parameters
transformerImpedanceSelection = 2;
powerControl                  = 1;
secondaryVoltageGenMeothod    = 4;
transformerCalcM              = 2;
pickTimeParamsters            = 1;
%%
enableLoadVolumeCalc          = false;
enablePassTransVolume         = true;
enablePassGridVoltage         = false;
breakerTrigger                = false;
enableCARCalc                 = true;
% enableSrcControl              = true;
%% PID controlling parameters

proportionalCurrMod          = 1;
integralCurrMod              = 50;
derivativeCurrMod            = 0;
filterCoeffCurrMod           = 1e3;
%%
secondaryVoltageTolerance     = 10e-2;

%% Temporal parameters:
switch pickTimeParamsters
  case 1 % Current analysis
    T_start                = 0;
    T_end                  = 0.6; % For special working condition, This shall be 0.13
    plotRetard             = 0.4; % 0.52
    plotPreact             = 0;

    fs                     = 136301;
    % fs                     = 57301;
    
  case 2 % General parameter analysis
    T_start                = 0;
    T_end                  = 0.6; % For special working condition, This shall be 0.13
    plotRetard             = 0.4;
    plotPreact             = 0;
    fs                     = 10301;
  case 3 % Output voltage analysis, used for severe operating condition
    T_start                = 0;
    T_end                  = 0.12; % For special working condition, This shall be 0.13
    plotRetard             = 0.04;
    plotPreact             = 0;
    fs                     = 573011;
end
dt                     = 1 / fs;
T_step                 = 0.01;
% T_precharge            = 0.3;
T_precharge            = T_step;
% T_step                 = 100;
%% Power source parameters
ovc                    = 1;
tapping                = 0; % Percentage
numLevels              = 3;

ratedVoltage           = 10e3;

ratedGridVoltage       = 10e3 * (1 + tapping * 1e-2);

if enablePassGridVoltage == true
  gridVoltageEffect    = ratedGridVoltage;
else
  gridVoltageEffect    = 10e3;
end

gridVoltageAmplitude   = gridVoltageEffect * sqrt(2) / sqrt(3);

inputEffectiveVoltage  = 1850;

U = inputEffectiveVoltage * sqrt(2) * numLevels;    % [V]   Amplitude of U-phase from grid
V = inputEffectiveVoltage * sqrt(2) * numLevels;    % [V]   Amplitude of V-phase from grid
W = inputEffectiveVoltage * sqrt(2) * numLevels;    % [V]   Amplitude of W-phase from grid

gridAmplitudes         = [gridVoltageAmplitude, gridVoltageAmplitude, gridVoltageAmplitude];
% gridAmplitudes         = [U, V, W]  + randi(180) + (1000 - randi(2000)) / 1000;
gridPhases             = [0, 120, 240] + 99;
gridFreq               = 50;                        % [Hz]  frequency of grid electicity

primaryVoltage         = gridVoltageAmplitude / sqrt(2) * sqrt(3);
% primaryVoltage         = U / sqrt(2) * sqrt(3);
ratedSecondaryVoltage  = inputEffectiveVoltage * gridVoltageEffect / ratedGridVoltage; 


outputCurrent          = 1250;
igbtParallelNum        = 1;
fwdParallelNum         = igbtParallelNum;

voltCalibratingRef     = 1800;
powerFactor            = 0.85;
ratedPowerFactor       = powerFactor;
%% parameter configuration
enableSrcControl         = false;
voltageSink              = 0;
powerFactorInductance    = 0.01;
% ratedPowerFactor         = 0.85;
ratedCurrent             = outputCurrent;
voltageUt                = ratedVoltage;
voltageSrc               = ratedVoltage;
ratedFreq                = 50;

%% Modulation parameters
harmonicWaveInjection                = 1;
modulationDegree                     = 1.13;
if breakerTrigger == true
  loadStrengthen                     = 1;
else
  loadStrengthen                     = 0.99;
end
outputFreq                           = 50;
triangleWaveFreq                     = 305;
deltaPhaseBaseWave                   = 0;
deltaPhaseTriangleWave               = 0;
[baseWavePhases, triangleWavePhases] = get_modulation_phases(deltaPhaseBaseWave, deltaPhaseTriangleWave, numLevels);

%% Mains capacitor parameter
capacitanceAmpereRatio = 8;
equiResistanceBusCap   = 1e-4;

dischargeResistance    = 18e3;
%% Conduction loss parameters

% All parameters above are set for simulation model
%% Switch loss parameters
% minimum value for switch loss
switchOnLossThreshold  = 0;
switchOffLossThreshold = 0;
recoveryLossThreshold  = 0;
%% Load parameters
L            = 6.4e-3;
ifplot       = true;

simLength    = 1;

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
%% start simulation
simName = sprintf("hb_simulink_%d_level.slx", numLevels);
%% working simulation
originalmodulationDegree = modulationDegree;
originalOutputFreq       = outputFreq;
originalPowerFactor      = powerFactor;

originalOutputCurr       = outputCurrent;
originalplotRetard       = plotRetard;
originalplotPreact       = plotPreact;
originalT_end            = T_end;

originalCapacitanceAmpereRatio = capacitanceAmpereRatio;
%% Running!
for numSim = 1 : simLength
    % powerFactor = powerFactors(numPowerFactor);
  
  if simLength == 1 || enableCARCalc == false
    capacitanceAmpereRatio     = originalCapacitanceAmpereRatio;
  else
    capacitanceAmpereRatio     = (50 - 15) / (simLength - 1) * numSim + 15 - (50 - 15) / (simLength - 1);
  end

  capacitanceBusCap          = capacitanceAmpereRatio * 1e-6 * outputCurrent;
  
  close all;
  switch powerControl    
    case 1      % Control power factor
      if simLength == 1
        powerFactor                = originalPowerFactor;
      else
        slope                      = (1 - 0.1) / (simLength - 1);
        bias                       = 0.1 - slope;
        powerFactor                = originalPowerFactor * (numSim * slope + bias);
      end
      outputCurrent                = originalOutputCurr;
      modulationDegree             = originalmodulationDegree;
    case 2      % Control load rate
      powerFactor                  = originalPowerFactor;
      
      outputCurrent                = originalOutputCurr;
      modulationDegree             = originalmodulationDegree;
    case 3      % Control Voltage based on V/F
      powerFactor                  = originalPowerFactor;
      outputCurrent                = originalOutputCurr;
      modulationDegree             = originalmodulationDegree * numSim / simLength;
  end
  
  [T_start, T_end, lengthHeader, lengthEnd] = sim_temporal_params_calc(T_start, T_end, plotRetard, plotPreact, gridFreq, outputFreq);
  
  if enableLoadVolumeCalc == true
    loadVoltage                    = sqrt(3) * ratedSecondaryVoltage * numLevels * modulationDegree;
  else
    loadVoltage                    = ratedVoltage;
  end

  transformerDeltaPhase           = 0;
  switch transformerImpedanceSelection
    case 1
      [equiTransImpedance, equiTransOpenCircuitImpedance, imagRealRatio] = manufacturer_imag_real_ratio(numLevels);
    case 2
      equiTransImpedance              = 8;
      equiTransOpenCircuitImpedance   = 0.7;
      imagRealRatio                   = [5, 10];
  end

  equiTransImpedances             = [equiTransImpedance * 1e-2, equiTransOpenCircuitImpedance * 1e-2];

  if powerControl == 2
    if enableCARCalc == false
      loadingPercentage           = numSim / simLength;
    else
      loadingPercentage           = 1;
    end
    [loadResistance, loadInductance, performanceVector] = load_params_calc(loadVoltage, outputCurrent, loadingPercentage, outputFreq);
    modulationDegree              = originalmodulationDegree * (1 - equiTransImpedance * 1e-2 * 0.88) / ...
                                   (1 - equiTransImpedance * 1e-2 * performanceVector(2) * performanceVector(3) / outputCurrent);
    % performanceVector(4)n
  else
    % [loadResistance, loadInductance] = get_load_params(loadVoltage, outputCurrent, outputFreq, originalPowerFactor, powerFactor, loadStrengthen, 2);
    % [loadInductance, loadResistance, sollPhaseUt] = get_inductor_params(powerFactorInductance, powerFactor, ratedCurrent, voltageUt, ratedFreq, loadStrengthen);
    [loadInductance, loadResistance, sollPhaseUt] = get_operating_point(powerFactorInductance, powerFactor, ratedCurrent, voltageUt, ratedFreq, loadStrengthen);
    % loadInductance = 2e-3;
    % sollPhaseUt    = 10;
    % loadResistance = 0.628;
  end
%% Transformer parameters
  
  transName                         = "BD20000";
  [databankPath, saveFilePath]      = get_loss_path(pwd, inputEffectiveVoltage, outputCurrent, powerControl, numLevels);

  secondaryVoltage                  = get_secondary_voltage(secondaryVoltageGenMeothod, savepath, secondaryVoltageTolerance, ratedSecondaryVoltage, numLevels);

  switch enableTransPhasesCalc
    case 1 % generate new parameters
      trPhaseStochastikProzent      = 40e-2;
      transformerPhaseShifts        = get_transformer_phases(transformerDeltaPhase, numLevels, true, trPhaseStochastikProzent);
      % save(databankPath + "transformerPhaseShifts.mat", "transformerPhaseShifts");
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
      trPhaseStochastikProzent      = 0;
      transformerPhaseShifts        = get_transformer_phases(transformerDeltaPhase, numLevels, true, trPhaseStochastikProzent);
  end

  

  if enablePassTransVolume == true
    [Pr_Dayu, Pl_Dayu, Pc_Dayu]     = get_load_power(loadVoltage, outputCurrent, powerFactor);
    transformerNominalPower         = sqrt(Pr_Dayu ^ 2 + abs(Pl_Dayu - Pc_Dayu) ^ 2) * 1.25;
  else
    transformerNominalPower         = 950e3;
  end

  % get loss path
  
  
  % impedanzStochastikProzent       = 0;
  switch enableTransParamsCalc
    case 1
      impedanzStochastikProzent     = 0;
      [L_trans_Dayu, R_trans_Dayu]  = transformer_params_calc(primaryVoltage, ratedSecondaryVoltage, originalOutputCurr, gridFreq, imagRealRatio, ...
                                                              equiTransImpedances, numLevels, impedanzStochastikProzent);
    
      save_trans_params([L_trans_Dayu, R_trans_Dayu], databankPath, transName, numLevels, 1);
    case 2
      [L_trans_Dayu, R_trans_Dayu]  = load_trans_params(databankPath, transName);
    case 3
      calibratingFactor             = 0.294;
      % calibratingFactor             = 0.22;
      [L_trans_Dayu, R_trans_Dayu]  = manufacturer_transformer_impedances(primaryVoltage, ratedSecondaryVoltage, originalOutputCurr, gridFreq, imagRealRatio, ...
                                                                   equiTransImpedances, numLevels, calibratingFactor);

      save_trans_params([L_trans_Dayu, R_trans_Dayu], databankPath, transName, numLevels, 1);
    case 4
      impedanzStochastikProzent     = 0;
      [L_trans_Dayu, R_trans_Dayu]  = transformer_params_calc(primaryVoltage, ratedSecondaryVoltage, originalOutputCurr, gridFreq, imagRealRatio, ...
                                                              equiTransImpedances, numLevels, impedanzStochastikProzent);
      % transName                     = "BD20000";
      save_trans_params([L_trans_Dayu, R_trans_Dayu], databankPath, transName, numLevels, 1);
  end
  
%% Simulation and calibration for data processing
  freqSrc                  = ratedFreq;
  freqUt                   = ratedFreq;
  phaseUt                  = sollPhaseUt;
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
  
  dissipation_calc(tout, numLevels, numSim, databankPath, saveFilePath, systemParams, condLossParams, switchLossParams, thresholds, structSimData, lengthHeader, lengthEnd, [igbtParallelNum, fwdParallelNum]);
  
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

  % fprintf(".\n", numPowerFactor);

  plotFreqGrenz         = 1e3;
  hammingFreqGrenz      = 90;
  shortVolRatio         = get_short_volume_ratio(gridVoltageEffect, outputCurrent, equiTransImpedance);
  [thdInputCurr, thdOutputCurr, thdOutputVolt, effectiveValues] = spectral_calc(structSimData, tout, numSim, plotFreqGrenz, hammingFreqGrenz, ...
                                                                                'w', outputFreq, gridFreq, pwd, numLevels, shortVolRatio, lengthHeader, ...
                                                                                lengthEnd, [powerControl, outputCurrent]);
  fprintf(">> Simulation No. %d: Input current = %.2fA, output current = %.2fA, output voltage = %.2fV.\n", numSim, effectiveValues(2), effectiveValues(3), effectiveValues(1));
  totalEffectiveValues  = [totalEffectiveValues; effectiveValues]; %#ok<AGROW> 
  
  %%
  avrPower = avr_power_calculator(inputPower, lengthHeader, lengthEnd);
  plot_power_factor(workspaceName, numLevels, avrPower);
  plot_src_volt_curr(workspaceName, lengthHeader, lengthEnd);
end
%% Pack all data
structLossABC                  = [structLossA; structLossB; structLossC];
[filePathCap, filePathLoss, filePathTrans] = get_cap_saving_path(enableTransParamsCalc, osType);
%% Data saver
save_mains_capacitor_info(powerFactors, maxVoltCap, minVoltCap, avrVoltCap, percOver2800, percOver3000, filePathCap);
save_effective_values(totalEffectiveValues, pwd, numLevels, [powerControl, outputCurrent]);
delete(strcat(simName, "c"));
%% plotters  

readWaveFileOnly = false;

if readWaveFileOnly == true
  numLevels     = 5;
  outputCurrent = 560;
end

% plot_efficiency(powerControl, simLength, ".", numLevels, [powerControl, outputCurrent]);
if simLength > 1
  close all;
end
% toc;