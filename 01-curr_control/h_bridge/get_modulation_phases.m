function [baseWavePhases, triangleWavePhases] = get_modulation_phases(deltaPhaseBaseWave, deltaPhaseTriangleWave, numLevels)
baseWavePhases = [deltaPhaseBaseWave, 2 * pi / 3 + deltaPhaseBaseWave, 4 * pi / 3 + deltaPhaseBaseWave];

triangleWavePhases = zeros(numLevels, 1);

totalPhaseShift = 180;
deltaTrianglePhase = totalPhaseShift / numLevels;

for numLevel = 1:numLevels
    triangleWavePhases(numLevel) = numLevel * deltaTrianglePhase + deltaPhaseTriangleWave;
end

end