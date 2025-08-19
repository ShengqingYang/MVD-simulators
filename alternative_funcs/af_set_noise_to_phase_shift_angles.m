function transformerPhaseShifts = af_set_noise_to_phase_shift_angles(transformerPhaseShifts, numLevels, noiseLevel)
for phase = 1 : 3
  for numLevel = 1 : numLevels  
    transformerPhaseShifts(numLevel, phase) = transformerPhaseShifts(numLevel, phase) + rand(1) * noiseLevel;
  end
end

end