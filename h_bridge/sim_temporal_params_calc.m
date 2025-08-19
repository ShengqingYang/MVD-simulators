function [T_start, T_end, lengthHeader, lengthEnd] = sim_temporal_params_calc(T_start, T_end, plotRetard, plotPreact, inputFreq, outputFreq)

lengthHeader   = zeros(2, 1);
lengthEnd      = zeros(2, 1);

refFreq        = 50;

T_length       = T_end - T_start;
inputTLength   = T_length / inputFreq * refFreq;
outputTLength  = T_length / outputFreq * refFreq;
finalTLength   = max([inputTLength, outputTLength]);
T_end          = T_start + finalTLength;

originalplotRetard = plotRetard;
originalplotPreact = plotPreact;

inputPlotRetard    = originalplotRetard / inputFreq * refFreq;
inputPlotPreact    = originalplotPreact / inputFreq * refFreq;
outputPlotRetard   = originalplotRetard / outputFreq * refFreq;
outputPlotPreact   = originalplotPreact / outputFreq * refFreq;
  % T_end                            = plotStart + plotRetard;
lengthHeader(1)    = 1 - (inputPlotRetard) / finalTLength;
lengthEnd(1)       = 1 - (inputPlotPreact) / finalTLength;

lengthHeader(2)    = 1 - (outputPlotRetard) / finalTLength;
lengthEnd(2)       = 1 - (outputPlotPreact) / finalTLength;

end