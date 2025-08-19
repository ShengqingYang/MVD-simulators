function shortVolRatio = get_short_volume_ratio(gridVoltageEffect, outputCurrent, equiTransImpedance)
%GET_SHORT_VOLUME_RATIO Summary of this function goes here
%   Detailed explanation goes here
referenceShortVolmue = gridVoltageEffect * outputCurrent * sqrt(3) * 1e2 / equiTransImpedance;
minimumShortVolume   = 100e6;
shortVolRatio        = referenceShortVolmue / minimumShortVolume;
end

