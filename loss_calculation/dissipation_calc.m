function dissipation_calc(tout, numLevels, numSim, databankPath, saveFilePath, systemParams, condLossParams, switchLossParams, thresholds, structParams, lengthHeader, lengthEnd)
%% Get system type
ostype         = evalin("base", "osType");
%% Set parameters
timeSeqLen       = length(tout);
lengthheader     = min(lengthHeader);
lengthend        = max(lengthEnd);
startTimepoint   = floor(timeSeqLen * lengthheader);
endTimepoint     = floor(timeSeqLen * lengthend);

timeSeries     = tout(startTimepoint : endTimepoint);
timeDuration   = timeSeries(end) - timeSeries(1);
dt             = systemParams(1);

%% Unpack simulated data

structParamsInverter         = structParams.("structsInverter");
structParamsRectifier        = structParams.("structsRectifer");
structParamsCapacitor        = structParams.("structsCapacitor");
structParamsTransformer      = structParams.("structsTransformer");
% structParamsTotalTransformer = structParams.("structTotalTransformer");

%% visit databanks
if ostype == "windows"
  igbtParamsLoc  = databankPath + "\igbts\";
  fwdParamsLoc   = databankPath + "\freeWheelingDiodes\";
  rectParamsLoc  = databankPath + "\rectifierDiodes\";
  capParamsLoc   = databankPath + "\busCapacitors\";
  transParamsLoc = databankPath + "\transformer\";
else
  igbtParamsLoc  = databankPath + "/igbts/";
  fwdParamsLoc   = databankPath + "/freeWheelingDiodes/";
  rectParamsLoc  = databankPath + "/rectifierDiodes/";
  capParamsLoc   = databankPath + "/busCapacitors/";
  transParamsLoc = databankPath + "/transformer/";
end

igbtNameList  = dir(igbtParamsLoc);
fwdNameList   = dir(fwdParamsLoc);
rectNameList  = dir(rectParamsLoc);
capNameList   = dir(capParamsLoc);
transNameList = dir(transParamsLoc);

igbtNlLength  = length(igbtNameList);
fwdNlLength   = length(fwdNameList);
rectNlLength  = length(rectNameList);
capNlLength   = length(capNameList);
transNlLength = length(transNameList);
%% Data distribution

for igbtNameID = 3 : igbtNlLength    % because 1 is '.' while 2 is '..'
  file_name      = igbtNameList(igbtNameID).name;
  paramLoadPath  = igbtParamsLoc + file_name;
  structPolynoms = load_device_parameters(paramLoadPath, 1, ostype);
  if ostype == "windows"
    savePathIgbt   = saveFilePath + "\igbts\" + file_name;
  else
    savePathIgbt   = saveFilePath + "/igbts/" + file_name;
  end
  igbt_loss_calc(structParamsInverter, structPolynoms, condLossParams, switchLossParams, thresholds, numLevels, numSim, savePathIgbt, timeDuration, dt, [startTimepoint, endTimepoint], ostype);
  
end

for fwdNameID = 3 : fwdNlLength      % because 1 is '.' while 2 is '..'
  file_name      = fwdNameList(fwdNameID).name;
  paramLoadPath  = fwdParamsLoc + file_name;
  structPolynoms = load_device_parameters(paramLoadPath, 2, ostype);
  if ostype == "windows"
    savePathFwd    = saveFilePath + "\freeWheelingDiodes\" + file_name;
  else
    savePathFwd    = saveFilePath + "/freeWheelingDiodes/" + file_name;
  end
  fwd_loss_calc(structParamsInverter, structPolynoms, condLossParams, switchLossParams, thresholds, numLevels, numSim, savePathFwd, timeDuration, dt, [startTimepoint, endTimepoint], ostype);
end

for rectNameID = 3 : rectNlLength    % because 1 is '.' while 2 is '..'
  file_name      = rectNameList(rectNameID).name;
  paramLoadPath  = rectParamsLoc + file_name;
  structPolynoms = load_device_parameters(paramLoadPath, 3, ostype);
  if ostype == "windows"
    savePathRect   = saveFilePath + "\rectifierDiodes\" + file_name;
  else
    savePathRect   = saveFilePath + "/rectifierDiodes/" + file_name;
  end
  rect_loss_calc(structParamsRectifier, structPolynoms, condLossParams, numLevels, numSim, savePathRect, dt, [startTimepoint, endTimepoint], ostype);
end

for capNameID = 3 : capNlLength      % because 1 is '.' while 2 is '..'
  file_name      = capNameList(rectNameID).name;
  paramLoadPath  = capParamsLoc + file_name;
  structPolynoms = load_device_parameters(paramLoadPath, 4, ostype);
  if ostype == "windows"
    savePathCap    = saveFilePath + "\busCapacitors\" + file_name;
  else
    savePathCap    = saveFilePath + "/busCapacitors/" + file_name;
  end
  cap_loss_calc(structParamsCapacitor, structPolynoms, numLevels, numSim, savePathCap, dt, [startTimepoint, endTimepoint], ostype);
end

for transNameID = 3 : transNlLength  % because 1 is '.' while 2 is '..'
  file_name      = transNameList(transNameID).name;
  paramLoadPath  = transParamsLoc + file_name;
  structPolynoms = load_device_parameters(paramLoadPath, 5, ostype);
  if ostype == "windows"
    savePathTrans  = saveFilePath + "\transformer\" + file_name;
  else
    savePathTrans  = saveFilePath + "/transformer/" + file_name;
  end
  trans_loss_calc(structParamsTransformer, structPolynoms, numLevels, numSim, savePathTrans, dt, [startTimepoint, endTimepoint], ostype);
end

end

%% Data loader
function structPolynoms = load_device_parameters(filepath, loadWhich, ostype)
structPolynoms = struct();
switch loadWhich
  case 1
    if ostype == "windows"
      polynom                = load(filepath + "\IEGT_vce_ic_p.mat");
      polyForwardingVoltIGBT = polynom.p_iegt_vce_ic;

      polynom                = load(filepath + "\IEGT_eon_ic_p.mat");
      polySwitchOnLossIGBT   = polynom.p_iegt_eon_ic;

      polynom                = load(filepath + "\IEGT_eoff_ic_p.mat");
      polySwitchOffLossIGBT  = polynom.p_iegt_eoff_ic;
    else
      polynom                = load(filepath + "/IEGT_vce_ic_p.mat");
      polyForwardingVoltIGBT = polynom.p_iegt_vce_ic;

      polynom                = load(filepath + "/IEGT_eon_ic_p.mat");
      polySwitchOnLossIGBT   = polynom.p_iegt_eon_ic;

      polynom                = load(filepath + "/IEGT_eoff_ic_p.mat");
      polySwitchOffLossIGBT  = polynom.p_iegt_eoff_ic;
    end
    structPolynoms.("polyForwardingVoltIGBT")    = polyForwardingVoltIGBT;
    structPolynoms.("polySwitchOnLossIGBT")      = polySwitchOnLossIGBT;
    structPolynoms.("polySwitchOffLossIGBT")     = polySwitchOffLossIGBT;
  case 2
    if ostype == "windows"
      polynom                = load(filepath + "\DIODE_vt_It_p.mat");
      polyForwardingVoltFWD  = polynom.p_diode_vf_if;

    
      polynom                = load(filepath + "\DIODE_err_It_p.mat");
      polySwitchOffLossFWD   = polynom.p_diode_err_if;
    else
      polynom                = load(filepath + "/DIODE_vt_It_p.mat");
      polyForwardingVoltFWD  = polynom.p_diode_vf_if;

    
      polynom                = load(filepath + "/DIODE_err_It_p.mat");
      polySwitchOffLossFWD   = polynom.p_diode_err_if;
    end
    structPolynoms.("polyForwardingVoltFWD")     = polyForwardingVoltFWD;
    structPolynoms.("polySwitchOffLossFWD")      = polySwitchOffLossFWD;
  case 3
    if ostype == "windows"
      polynom                 = load(filepath + "\INF_DIODE_p.mat");
    else
      polynom                 = load(filepath + "/INF_DIODE_p.mat");
    end
    polyForwardingVoltRect  = polynom.p2;
    structPolynoms.("polyForwardingVoltageRect") = polyForwardingVoltRect;
  case 4 % capacitor parameters
    if ostype == "windows"
      polynom                 = load(filepath + "\cap_char_p.mat");
    else
      polynom                 = load(filepath + "/cap_char_p.mat");
    end
    polyResCapacitance      = polynom.p2;
    structPolynoms.("polyResCapcitcance")        = polyResCapacitance;
  case 5 % transformer parameters
    if ostype == "windows"
      polynom                 = load(filepath + "\rTrans.mat");
    else
      polynom                 = load(filepath + "/rTrans.mat");
    end
    polyResCapacitance      = polynom.R_trans_Dayu;
    structPolynoms.("polyResTransformer")        = polyResCapacitance;
end


end

%% Calculations

function  igbt_loss_calc   (structParamsInverter, structPolynoms, condLossParams, switchLossParams, thresholds, numLevels, numSim, filepath, timeDuration, dt, timeInterval, ostype)

forwardingVoltageIGBT = condLossParams(1);
slopeResistanceIGBT   = condLossParams(4);
igbtSwitchOnLoss      = switchLossParams(1);
igbtSwitchOffLoss     = switchLossParams(2);

startCurrThreshold    = 0;

startTimepoint = timeInterval(1);
endTimepoint   = timeInterval(2);

if ~exist(filepath, 'dir')
  mkdir(filepath);
end

phaseIDs               = ['A', 'B', 'C'];
condLossIgbt           = zeros(4, 1);
switchLossIgbt         = zeros(4, 1);

polyCondIgbt           = structPolynoms.polyForwardingVoltIGBT;
polySwitchOnIgbt       = structPolynoms.polySwitchOnLossIGBT;
polySwitchOffIgbt      = structPolynoms.polySwitchOffLossIGBT;
for numPhase = 1 : 3
  rowNamesIgbt         = [];
  condLosses           = [];
  switchLosses         = [];
  structInverterData   = structParamsInverter(numPhase);
  for numLevel = 1 : numLevels
    for numIgbt = 1 : 4
      rowNameIgbt = sprintf("IGBT%d%d", numLevel, numIgbt);
      rowNamesIgbt = [rowNamesIgbt; rowNameIgbt]; 

      currKeyName  = sprintf("I_%d%d", numLevel, numIgbt);
            
      currVariable = structInverterData.(currKeyName);
      currVariable = currVariable(startTimepoint : endTimepoint);
      voltKeyName  = sprintf("V_%d%d", numLevel, numIgbt);
      voltVariable = structInverterData.(voltKeyName);
      voltVariable = voltVariable(startTimepoint : endTimepoint);
      condLossIgbt(numIgbt)   = get_conduction_loss(currVariable, polyCondIgbt, forwardingVoltageIGBT, slopeResistanceIGBT, dt, startCurrThreshold);
      switchLossIgbt(numIgbt) = get_switch_loss(voltVariable, currVariable, thresholds, polySwitchOnIgbt, polySwitchOffIgbt, igbtSwitchOnLoss, igbtSwitchOffLoss, timeDuration, 2, false);
    end
    condLosses         = [condLosses; condLossIgbt];
    switchLosses       = [switchLosses; switchLossIgbt];
  end

  dataTable    = table(rowNamesIgbt, condLosses, switchLosses);
  sheetName    = sprintf('Phase %s', phaseIDs(numPhase));
  fileName     = sprintf('LossInfo%d.xlsx', numSim);
  if ostype == "windows"
    writetable(dataTable, strcat(filepath, '\', fileName), 'Sheet', sheetName);
  else
    writetable(dataTable, strcat(filepath, '/', fileName), 'Sheet', sheetName);
  end
end
end

function   fwd_loss_calc   (structParamsInverter, structPolynoms, condLossParams, switchLossParams, thresholds, numLevels, numSim, filepath, timeDuration, dt, timeInterval, ostype)

forwardingVoltageFWD  = condLossParams(2);
slopeResistanceFWD    = condLossParams(5);
fwdRecoveryLoss       = switchLossParams(3);

startCurrThreshold    = 0;

startTimepoint        = timeInterval(1);
endTimepoint          = timeInterval(2);

if ~exist(filepath, 'dir')
  mkdir(filepath);
end

phaseIDs              = ['A', 'B', 'C'];
condLossFwd           = zeros(4, 1);
switchLossFwd         = zeros(4, 1);

p_zeros = [0, 0, 0, 0, 0];

polyCondFwd          = structPolynoms.polyForwardingVoltFWD;
polyRecoveryFwd      = structPolynoms.polySwitchOffLossFWD;
for numPhase = 1 : 3
  rowNamesFwd          = [];
  condLosses           = [];
  switchLosses         = [];
  structInverterData = structParamsInverter(numPhase);
  for numLevel = 1 : numLevels
    
    for numFwd = 1 : 4
      rowNameFwd = sprintf("FWD%d%d", numLevel, numFwd);
      rowNamesFwd = [rowNamesFwd; rowNameFwd]; %#ok<*AGROW>  
      currKeyName  = sprintf("I_DIODE_%d%d", numLevel, numFwd);
      currVariable = structInverterData.(currKeyName);
      currVariable = currVariable(startTimepoint : endTimepoint);
      voltKeyName  = sprintf("V_DIODE_%d%d", numLevel, numFwd);
      voltVariable = structInverterData.(voltKeyName);
      voltVariable = voltVariable(startTimepoint : endTimepoint);
      condLossFwd(numFwd)   = get_conduction_loss(currVariable, polyCondFwd, forwardingVoltageFWD, slopeResistanceFWD, dt, startCurrThreshold);
      switchLossFwd(numFwd) = get_switch_loss(voltVariable, currVariable, thresholds, p_zeros, polyRecoveryFwd, 0, fwdRecoveryLoss, timeDuration, 2, false);
    end
    condLosses         = [condLosses; condLossFwd];
    switchLosses       = [switchLosses; switchLossFwd];
  end
  dataTable    = table(rowNamesFwd, condLosses, switchLosses);
  sheetName    = sprintf('Phase %s', phaseIDs(numPhase));
  fileName     = sprintf('LossInfo%d.xlsx', numSim);
  if ostype == "windows"
    writetable(dataTable, strcat(filepath, '\', fileName), 'Sheet', sheetName);
  else
    writetable(dataTable, strcat(filepath, '/', fileName), 'Sheet', sheetName);
  end
end
end

function  rect_loss_calc  (structParamsRectifier, structPolynoms, condLossParams, numLevels, numSim, filepath, dt, timeInterval, ostype)

forwardingVoltageRect = condLossParams(3);
slopeResistanceRect   = condLossParams(6);

startCurrThreshold    = 0;

startTimepoint = timeInterval(1);
endTimepoint   = timeInterval(2);

if ~exist(filepath, 'dir')
  mkdir(filepath);
end

phaseIDs               = ['A', 'B', 'C'];

condLossRect           = zeros(6, 1);

polyCondRect           = structPolynoms.polyForwardingVoltageRect;

for numPhase = 1 : 3
  structRectifierData  = structParamsRectifier(numPhase);
  rowNamesRect         = [];
  condLosses           = [];
  for numLevel = 1 : numLevels
        
    for numRect = 1 : 6
      rowNameRect = sprintf("Rect%d%d", numLevel, numRect);
      rowNamesRect = [rowNamesRect; rowNameRect];

      currKeyName  = sprintf("I_DIODE_%d%d", numLevel, numRect);
      currVariable = structRectifierData.(currKeyName);
      currVariable = currVariable(startTimepoint:endTimepoint);
      condLossRect(numRect) = get_conduction_loss(currVariable, polyCondRect, forwardingVoltageRect, slopeResistanceRect, dt, startCurrThreshold);
    end
    condLosses         = [condLosses; condLossRect];
  end
  dataTable    = table(rowNamesRect, condLosses);
  sheetName    = sprintf('Phase %s', phaseIDs(numPhase));
  fileName     = sprintf('LossInfo%d.xlsx', numSim);
  if ostype == "windows"
    writetable(dataTable, strcat(filepath, '\', fileName), 'Sheet', sheetName);
  else
    writetable(dataTable, strcat(filepath, '/', fileName), 'Sheet', sheetName);
  end
end
end

function   cap_loss_calc  (structParamsCapacitor, structPolynoms, numLevels, numSim, filepath, dt, timeInterval, ostype)

startTimepoint = timeInterval(1);
endTimepoint   = timeInterval(2);

if ~exist(filepath, 'dir')
  mkdir(filepath);
end

% capPower       = zeros(3, 1);
equiResistance = structPolynoms.polyResCapcitcance;

phaseIDs       = ['A', 'B', 'C'];

for numPhase = 1 : 3
  rowNamesCap  = [];
  capPowers    = [];
  structCapacitorData = structParamsCapacitor(numPhase);
  for numLevel = 1 : numLevels

    rowNameCap  = sprintf("Cap%d", numLevel);
    rowNamesCap = [rowNamesCap; rowNameCap];

    currKeyName  = sprintf("capCurr%d", numLevel);
    currVariable = structCapacitorData.(currKeyName);
    currVariable = currVariable(startTimepoint:endTimepoint);
      
    capPower = get_cap_power(equiResistance, currVariable, dt);

    capPowers = [capPowers; capPower];
  end
  % rowNamesCap
  % capPowers
  dataTable    = table(rowNamesCap, capPowers);
  sheetName    = sprintf('Phase %s', phaseIDs(numPhase));
  fileName     = sprintf('LossInfo%d.xlsx', numSim);
  if ostype == "windows"
    writetable(dataTable, strcat(filepath, '\', fileName), 'Sheet', sheetName);
  else
    writetable(dataTable, strcat(filepath, '/', fileName), 'Sheet', sheetName);
  end
end
end

function trans_loss_calc(structParamsTransformer, structPolynoms, numLevels, numSim, filepath, dt, timeInterval, ostype)

startTimepoint   = timeInterval(1);
endTimepoint     = timeInterval(2);

if ~exist(filepath, 'dir')
  mkdir(filepath);
end

transformerSignatures = ["U", "V", "W"];

transPower       = zeros(3, 1);
equiResistance   = structPolynoms.polyResTransformer;
phaseIDs         = ['A', 'B', 'C'];
for numPhase = 1 : 3
  rowNamesTrans  = [];
  transPowers    = [];
  structTransformerData = structParamsTransformer(numPhase);
  for numLevel = 1 : numLevels

    for numTrans = 1 : 3
      rowNameTrans  = sprintf("Trans%d%d", numLevel, numTrans);
      rowNamesTrans = [rowNamesTrans; rowNameTrans];

      currKeyName  =  sprintf("transCurr%d%s", numLevel, transformerSignatures(numTrans));
      currVariable = structTransformerData.(currKeyName);
      currVariable = currVariable(startTimepoint : endTimepoint);
    
      transPower(numTrans) = get_trans_power(equiResistance(numPhase, numLevel, 3), currVariable, dt);
    end
    transPowers = [transPowers; transPower];
  end
  dataTable    = table(rowNamesTrans, transPowers);
  sheetName    = sprintf('Phase %s', phaseIDs(numPhase));
  fileName     = sprintf('LossInfo%d.xlsx', numSim);
  if ostype == "windows"
    writetable(dataTable, strcat(filepath, '\', fileName), 'Sheet', sheetName);
  else
    writetable(dataTable, strcat(filepath, '/', fileName), 'Sheet', sheetName);
  end
end
end

%% calculating functions
function P = get_conduction_loss(current, polynonCoeff, forwardingVoltageThreshold, slopeResistance, dt, currThreshold)
switchLoss = 0;
duration = 0;
for i = 1:length(current)
    if polynonCoeff(end) == 0
        forwardingVoltage = polynonCoeff(1) * abs(current(i)) + polynonCoeff(2) * abs(current(i)) ^ (1 / 2)  + polynonCoeff(3) * abs(current(i)) ^ (1 / 3) + polynonCoeff(4) * abs(current(i)) ^ (1 / 4);
    elseif polynonCoeff(end) == 1
        forwardingVoltage = polynonCoeff(1) * abs(current(i)) ^ (1 / 2) + polynonCoeff(2) * abs(current(i))  + polynonCoeff(3) * abs(current(i)) ^ (2) + polynonCoeff(4) * abs(current(i)) ^ (3);
    elseif polynonCoeff(end) == 2
        forwardingVoltage = polynonCoeff(1) * abs(current(i)) + polynonCoeff(2) * abs(current(i)) ^ (1 / 2)  + polynonCoeff(3) * abs(current(i)) ^ (1 / 3) + polynonCoeff(4) * abs(current(i)) ^ (1 / 4) + polynonCoeff(5) * abs(current(i)) ^ (1 / 5);
    else
        forwardingVoltage = 0;
    end
    if forwardingVoltage < forwardingVoltageThreshold
        forwardingVoltage = forwardingVoltageThreshold;
    end
    % fprintf(">> Vf is %f. \n", Vf);
    % Vf = p(1);
    if abs(current(i)) > currThreshold
        switchLoss = switchLoss + (abs(current(i)) * forwardingVoltage + current(i) ^ 2 * slopeResistance) *dt;
    else
        switchLoss = switchLoss + abs(current(i)) * forwardingVoltage *dt;
    end
    duration = duration + dt;
end
P = switchLoss / duration;
end


function switch_loss = get_switch_loss(voltage, current, thresholds, polynomSwitchOn, polynomSwitchOff, switchOnThreshold, switchOffThreshold, calcDuration, who, ifprint)
% who = 2;
% p_eon = obj.params;
Aufflanke = [];
Abflanke = [];
threshold = thresholds(1);
I_th = thresholds(2);
if threshold == -1
    threshold = (abs(max(voltage)) + abs(min(voltage))) / 2;
end
if I_th == -1
    I_th = (abs(max(current)) + abs(min(current))) / 2;
end
for i = 2 : length(current)
    if who == 1
        if abs(voltage(i - 1)) <= threshold && abs(voltage(i)) > threshold
            Aufflanke = [Aufflanke, i];  
        elseif abs(voltage(i - 1)) >= threshold && abs(voltage(i)) < threshold
            Abflanke = [Abflanke, i - 1]; %#ok<*AGROW> 
        end
    elseif who == 2
        if abs(current(i - 1)) <= I_th && abs(current(i)) > I_th
            Aufflanke = [Aufflanke, i];
        elseif abs(current(i - 1)) >= I_th && abs(current(i)) < I_th
            Abflanke = [Abflanke, i - 1];
        end
    end
end
samt_energie = 0;
for i = 1:length(Aufflanke)
    if polynomSwitchOn(end) == 0
        delta_energie = polynomSwitchOn(1) * abs(current(Aufflanke(i))) + polynomSwitchOn(2) * abs(current(Aufflanke(i))) ^ (1 / 2) + polynomSwitchOn(3) * abs(current(Aufflanke(i))) ^ (1 / 3) ...
            + polynomSwitchOn(4) * abs(current(Aufflanke(i))) ^ (1 / 4);
    elseif polynomSwitchOn(end) == 1
        delta_energie = polynomSwitchOn(1) * abs(current(Aufflanke(i))) ^ (1 / 2) + polynomSwitchOn(2) * abs(current(Aufflanke(i))) + polynomSwitchOn(3) * abs(current(Aufflanke(i))) ^ (2) ...
            + polynomSwitchOn(4) * abs(current(Aufflanke(i))) ^ (3);
    elseif polynomSwitchOn(end) == 2
        delta_energie = polynomSwitchOn(1) * abs(current(Aufflanke(i))) + polynomSwitchOn(2) * abs(current(Aufflanke(i))) ^ (1 / 2) + polynomSwitchOn(3) * abs(current(Aufflanke(i))) ^ (1 / 3) ...
            + polynomSwitchOn(4) * abs(current(Aufflanke(i))) ^ (1 / 4) + polynomSwitchOn(5) * abs(current(Aufflanke(i))) ^ (1 / 5);
    else
        delta_energie = 0;
    end
    % fprintf(">> I_th = %f.\n", I_th);
    if delta_energie < switchOnThreshold
        if abs(current(Aufflanke(i))) >= I_th
            delta_energie = switchOnThreshold;
        elseif delta_energie < 0
            delta_energie = 0;
        end
    end
    if ifprint == true
        fprintf(">> delta switch-on loss beträgt %f \n", delta_energie);
    end
    samt_energie = samt_energie + delta_energie;
end
for i = 1:length(Abflanke)
    if polynomSwitchOff(end) == 0
        delta_energie = polynomSwitchOff(1) * abs(current(Abflanke(i))) + polynomSwitchOff(2) * abs(current(Abflanke(i))) ^ (1 / 2) + polynomSwitchOff(3) * abs(current(Abflanke(i))) ^ (1 / 3) ...
            + polynomSwitchOff(4) * abs(current(Abflanke(i))) ^ (1 / 4);
    elseif polynomSwitchOff(end) == 1
        delta_energie = polynomSwitchOff(1) * abs(current(Abflanke(i))) ^ (1 / 2) + polynomSwitchOff(2) * abs(current(Abflanke(i))) + polynomSwitchOff(3) * abs(current(Abflanke(i))) ^ (2) ...
            + polynomSwitchOff(4) * abs(current(Abflanke(i))) ^ (3);
    elseif polynomSwitchOff(end) == 2
        delta_energie = polynomSwitchOff(1) * abs(current(Abflanke(i))) + polynomSwitchOff(2) * abs(current(Abflanke(i))) ^ (1 / 2) + polynomSwitchOff(3) * abs(current(Abflanke(i))) ^ (1 / 3) ...
            + polynomSwitchOff(4) * abs(current(Abflanke(i))) ^ (1 / 4) + polynomSwitchOff(5) * abs(current(Abflanke(i))) ^ (1 / 5);
    else
        delta_energie = 0;
    end
    if delta_energie < switchOffThreshold
        if abs(current(Abflanke(i))) >= I_th
            delta_energie = switchOffThreshold;
        elseif delta_energie < 0
            delta_energie = 0;
        end
    end
    if ifprint == true
        fprintf(">> delta switch-off loss beträgt %f \n", delta_energie);
    end
    samt_energie = samt_energie + delta_energie;
end
switch_loss = samt_energie / calcDuration;
end


function transPower = get_trans_power(resistance, current, dt)
%GET_TRANS_LOSS Summary of this function goes here
%   Detailed explanation goes here
dataLen    = length(current);
duration   = 0;
transPower = 0;

for i = 1 : dataLen
    transPower = transPower + resistance * current(i) ^ 2 * dt;
    duration   = duration + dt;
end

transPower = transPower / duration / 3;

end


function capPower = get_cap_power(resistance, current, dt)
%GET_TRANS_LOSS Summary of this function goes here
%   Detailed explanation goes here
dataLen    = length(current);
duration   = 0;
capPower   = 0;

for i = 1 : dataLen
    capPower = capPower + resistance(1) * current(i) ^ 2 * dt;
    duration = duration + dt;
end

capPower = capPower / duration / 3;

end