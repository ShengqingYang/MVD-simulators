function save_mains_capacitor_info(powerFactors, maxVoltCap, minVoltCap, avrVoltCap, percOver2800, percOver3000, filePath)

if ~iscolumn(powerFactors)
    powerFactors = powerFactors';
end

if ~iscolumn(maxVoltCap)
    maxVoltCap = maxVoltCap';
end

if ~iscolumn(minVoltCap)
    minVoltCap = minVoltCap';
end

if ~iscolumn(avrVoltCap)
    avrVoltCap = avrVoltCap';
end

if ~iscolumn(percOver2800)
    percOver2800 = percOver2800';
end

if ~iscolumn(percOver3000)
    percOver3000 = percOver3000';
end


capacitorInfoTable = table(powerFactors, maxVoltCap, minVoltCap, avrVoltCap, percOver2800, percOver3000);

writetable(capacitorInfoTable, filePath);

end

