BEGIN {
    	OFS=";";
	reset();

}

function reset() {
	ID="";
}

{
	print $0
	split($0,lgn,";")

	for ( item in lgn )
	{
		data=lgn[item]
		print "data="data
		split(data,TMP,":")
		#print "item="item
		IN=TMP[1]
		OUT=TMP[2]

	
		#printf "IN : "IN"\n"
		#printf "OUT : "OUT"\n"

		if ( tolower(IN) ~ /^sensor id/ )  ID=OUT;

		if ( ID != "" ) 
		{
			idfru=ID
			gsub(/.*\(/,"",ifdru)
			gsub(/\)/,"",ifdru)
			
			FN[idfru]=ID
	
			if ( tolower(IN) ~ /assertion events/ ) AssertionEvents[idfru]=OUT;
			if ( tolower(IN) ~ /assertions enabled/ ) AssertionsEnabled[idfru]=OUT;
			if ( tolower(IN) ~ /bridge/ ) Bridge[idfru]=OUT;
			if ( tolower(IN) ~ /chassis device/ ) ChassisDevice[idfru]=OUT;
			if ( tolower(IN) ~ /deassertion events/ ) DeassertionEvents[idfru]=OUT;
			if ( tolower(IN) ~ /deassertions enabled/ ) DeassertionsEnabled[idfru]=OUT;
			if ( tolower(IN) ~ /entity id/ ) EntityID[idfru]=OUT;
			if ( tolower(IN) ~ /event enable/ ) EventEnable[idfru]=OUT;
			if ( tolower(IN) ~ /event message control/ ) EventMessageControl[idfru]=OUT;
			if ( tolower(IN) ~ /event status/ ) EventStatus[idfru]=OUT;
			if ( tolower(IN) ~ /fru inventory device/ ) FRUInventoryDevice[idfru]=OUT;
			if ( tolower(IN) ~ /ipmb event generator/ ) IPMBEventGenerator[idfru]=OUT;
			if ( tolower(IN) ~ /ipmb event receiver/ ) IPMBEventReceiver[idfru]=OUT;
			if ( tolower(IN) ~ /lower critical/ ) Lowercritical[idfru]=OUT;
			if ( tolower(IN) ~ /lower non-critical/ ) Lowernoncritical[idfru]=OUT;
			if ( tolower(IN) ~ /lower non-recoverable/ ) Lowernonrecoverable[idfru]=OUT;
			if ( tolower(IN) ~ /maximum sensor range/ ) Maximumsensorrange[idfru]=OUT;
			if ( tolower(IN) ~ /minimum sensor range/ ) Minimumsensorrange[idfru]=OUT;
			if ( tolower(IN) ~ /negative hysteresis/ ) NegativeHysteresis[idfru]=OUT;
			if ( tolower(IN) ~ /normal maximum/ ) NormalMaximum[idfru]=OUT;
			if ( tolower(IN) ~ /normal minimum/ ) NormalMinimum[idfru]=OUT;
			if ( tolower(IN) ~ /oem/ ) OEM[idfru]=OUT;
			if ( tolower(IN) ~ /positive hysteresis/ ) PositiveHysteresis[idfru]=OUT;
			if ( tolower(IN) ~ /readable thresholds/ ) ReadableThresholds[idfru]=OUT;
			if ( tolower(IN) ~ /sdr repository/ ) SDRRepository[idfru]=OUT;
			if ( tolower(IN) ~ /sel device/ ) SELDevice[idfru]=OUT;
			if ( tolower(IN) ~ /sensor device/ ) SensorDevice[idfru]=OUT;
			if ( tolower(IN) ~ /sensor reading/ ) SensorReading[idfru]=OUT;
			if ( tolower(IN) ~ /sensor type/ ) SensorType[idfru]=OUT;
			if ( tolower(IN) ~ /sensor type (discrete)/ ) SensorTypeDiscrete[idfru]=OUT;
			if ( tolower(IN) ~ /sensor type (threshold)/ ) SensorTypeThreshold[idfru]=OUT;
			if ( tolower(IN) ~ /settable thresholds/ ) SettableThresholds[idfru]=OUT;
			if ( tolower(IN) ~ /states asserted/ ) StatesAsserted[idfru]=OUT;
			if ( tolower(IN) ~ /status/ ) Status[idfru]=OUT;
			if ( tolower(IN) ~ /threshold read mask/ ) ThresholdReadMask[idfru]=OUT;
			if ( tolower(IN) ~ /upper critical/ ) Uppercritical[idfru]=OUT;
			if ( tolower(IN) ~ /upper non-critical/ ) Uppernoncritical[idfru]=OUT;
			if ( tolower(IN) ~ /upper non-recoverable/ ) Uppernonrecoverable[idfru]=OUT;
		}
	}
}
END {
	for (fru in FN)
	{
		print "SDR",FN[fru],AssertionEvents[fru],AssertionsEnabled[fru],Bridge[fru],ChassisDevice[fru],DeassertionEvents[fru],DeassertionsEnabled[fru],EntityID[fru],EventEnable[fru],EventMessageControl[fru],EventStatus[fru],FRUInventoryDevice[fru],IPMBEventGenerator[fru],IPMBEventReceiver[fru],Lowercritical[fru],Lowernoncritical[fru],Lowernonrecoverable[fru],Maximumsensorrange[fru],Minimumsensorrange[fru],NegativeHysteresis[fru],NormalMaximum[fru],NormalMinimum[fru],OEM[fru],PositiveHysteresis[fru],ReadableThresholds[fru],SDRRepository[fru],SELDevice[fru],SensorDevice[fru],SensorID[fru],SensorReading[fru],SensorType[fru],SensorTypeDiscrete[fru],SensorTypeThreshold[fru],SettableThresholds[fru],StatesAsserted[fru],Status[fru],ThresholdReadMask[fru],Uppercritical[fru],Uppernoncritical[fru],Uppernonrecoverable[fru];
		print "##"
	}
}

