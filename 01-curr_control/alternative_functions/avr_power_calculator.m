function avrPower = avr_power_calculator(inputPower, lengthHeader, lengthEnd)
%AVR_POWER_CALCULATOR 此处显示有关此函数的摘要
%   此处显示详细说明
timeSeqLen       = length(inputPower);
lengthheader     = min(lengthHeader);
lengthend        = max(lengthEnd);
startTimepoint   = floor(timeSeqLen * lengthheader);
endTimepoint     = floor(timeSeqLen * lengthend);
inputPower       = inputPower(startTimepoint : endTimepoint);
powerLen   = length(inputPower);
totalPower = 0;
calTimes   = 0;
for i = 1 : powerLen
  totalPower = totalPower + inputPower(i);
  calTimes   = calTimes + 1;
end
avrPower = totalPower / calTimes;
fprintf(">> Average input power is %.2fMW. \n", avrPower * 1e-6);
end

