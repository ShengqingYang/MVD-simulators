function transformerPhases = get_transformer_phases(deltaPhase, numLevels, ifInterPhaseShift, trPhaseStochastikProzent)
%GET_TRANSFORMER_PHASES 此处显示有关此函数的摘要
%   此处显示详细说明
transformerPhases = zeros(numLevels, 3);
DeltaPhase        = 60;

sidePhaseShift   = DeltaPhase / numLevels;
totalPhaseShift  = DeltaPhase - sidePhaseShift;
if ifInterPhaseShift == true
  seriesPhaseShift = sidePhaseShift / 3;
else
  seriesPhaseShift = 0;
end
if numLevels == 1
  phaseDistance  = 0;
else
  phaseDistance  = totalPhaseShift / (numLevels - 1);
end
delPhaseShift    = 1e-3;

startPhase = -(DeltaPhase - sidePhaseShift) / 2;

for phase = 1 : 3
  deltaphase = deltaPhase + delPhaseShift;
  for numLevel = 1 : numLevels  
    transformerPhases(numLevel, phase) = (startPhase + phaseDistance * (numLevel - 1) + deltaphase + seriesPhaseShift * (phase - 2)) * (1 + trPhaseStochastikProzent * (2 * rand(1) - 1)) ;
  end
  
end

end

