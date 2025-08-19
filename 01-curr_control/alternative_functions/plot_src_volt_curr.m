function plot_src_volt_curr(workspaceName, lengthHeader, lengthEnd)
%PLOT_SRC_VOLT_CURR Summary of this function goes here
%   Detailed explanation goes here
phaseMarks   = ['U', 'V', 'W'];
timeSeq = evalin(workspaceName, "tout");
timeSeqLen       = length(timeSeq);
lengthheader     = min(lengthHeader);
lengthend        = max(lengthEnd);
startTimepoint   = floor(timeSeqLen * lengthheader);
endTimepoint     = floor(timeSeqLen * lengthend);
figure;
sgtitle("Power state at source", "FontWeight", "bold");
for phaseNum = 1 : 3
  subplot(3, 1, phaseNum);
  currVarName = sprintf("sourceCurrentMain%s", phaseMarks(phaseNum));
  currVariable = evalin(workspaceName, currVarName);
  plot(timeSeq(startTimepoint : endTimepoint), currVariable(startTimepoint : endTimepoint) / sqrt(3));
  hold on;
  voltVarName = sprintf("sourceInputVoltage%s", phaseMarks(phaseNum));
  voltVariable = evalin(workspaceName, voltVarName);
  plot(timeSeq(startTimepoint : endTimepoint), voltVariable(startTimepoint : endTimepoint) / sqrt(3));
  grid on;
  xlabel("Time [s]");
  ylabel("Nominated amplitude [V/A]");
  xlim([timeSeq(startTimepoint), timeSeq(endTimepoint)]);
  legend("Current waveform", "Voltage waveform");
end

end

