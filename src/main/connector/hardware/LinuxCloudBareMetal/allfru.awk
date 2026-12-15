BEGIN {
	FS=":"
    	OFS=";";
	reset();

}

function reset() {
	ID="";
}

{
	IN=$1
	sub(/^[[:space:]]+/, "", IN)
	DATA=substr($0, index($0, ":") + 1)
	sub(/^[[:space:]]+/, "", DATA)
	if (index($0, ":") == 0) next
	if ( tolower(IN) ~ /manufacturer/ || tolower(IN) ~ /mfg/ )
	{
		if ( tolower(DATA) ~ /supermicro/ )
		{
			OUT = "SuperMicro"
		}
		else if ( tolower(DATA) ~ /sun/ || tolower(DATA) ~ /oracle/ )
		{
			OUT = "Sun"
		}
		else if ( tolower(DATA) ~ /hewlett/ || tolower(DATA) ~ /hp/ )
		{
			OUT = "HP"
		}
		else if ( tolower(DATA) ~ /dell/ )
		{
			OUT = "Dell"
		}
		else if ( tolower(DATA) ~ /international business/ || tolower(DATA) ~ /ibm/ )
		{
			OUT = "IBM"
		}
		else if ( tolower(DATA) ~ /cisco/ )
		{
			OUT = "Cisco"
		}
		else if ( tolower(DATA) ~ /fujitsu/ )
		{
			OUT = "Fujitsu-Siemens"
		}
		else if ( tolower(DATA) ~ /nec/ )
		{
			OUT = "NEC"
		}
		else if ( tolower(DATA) ~ /bull/ )
		{
			OUT = "BULL"
		}
		else if ( tolower(DATA) ~ /acer/ )
		{
			OUT = "Acer"
		}
		else if (  tolower(DATA) ~ /hitachi/ ||  tolower(DATA) ~ /hds/ )
		{
			OUT = "Hitachi"
		}
		else
		{		
			OUT=DATA
		}
	}
	else
	{	
		OUT=DATA
	}

	#product Manufacturer  
	#product Name          
	#product Part Number   
	#product Serial        
	#product Version 
	#
	#Board Mfg             
	#Board Part Number     
	#Board product         
	#Board Serial 
	if ( tolower(IN) ~ /^fru/ )  ID=OUT;

	if ( ID != "" ) 
	{
		idfru=ID
		gsub(/[A-z,(,)]/,"",idfru)
		
		FN[idfru]=ID
		if ( tolower(IN) ~ /board mfg/ ) BoardMfg[idfru]=OUT;
		if ( tolower(IN) ~ /board mfg date/ ) BoardMfgDate[idfru]=OUT;
		if ( tolower(IN) ~ /board part number/ ) BoardPartNumber[idfru]=OUT;
		if ( tolower(IN) ~ /board product/ ) BoardProduct[idfru]=OUT;
		if ( tolower(IN) ~ /board serial/ ) BoardSerial[idfru]=OUT;
		if ( tolower(IN) ~ /chassis part number/ ) ChassisPartNumber[idfru]=OUT;
		if ( tolower(IN) ~ /chassis serial/ ) ChassisSerial[idfru]=OUT;
		if ( tolower(IN) ~ /chassis type/ ) ChassisType[idfru]=OUT;
		if ( tolower(IN) ~ /error detect/ ) ErrorDetectCor[idfru]=OUT;
		if ( tolower(IN) ~ /logical rank per dimm/ ) LogicalRankperDIMM[idfru]=OUT;
		if ( tolower(IN) ~ /manufacture date/ ) ManufactureDate[idfru]=OUT;
		if ( tolower(IN) ~ /manufacturer/ ) Manufacturer[idfru]=OUT;
		if ( tolower(IN) ~ /memory bank group/ ) MemoryBankGroup[idfru]=OUT;
		if ( tolower(IN) ~ /memory banks/ ) MemoryBanks[idfru]=OUT;
		if ( tolower(IN) ~ /memory density/ ) MemoryDensity[idfru]=OUT;
		if ( tolower(IN) ~ /memory size/ ) Memorysize[idfru]=OUT;
		if ( tolower(IN) ~ /memory type/ ) MemoryType[idfru]=OUT;
		if ( tolower(IN) ~ /number of ranks/ ) NumberofRanks[idfru]=OUT;
		if ( tolower(IN) ~ /part number/ ) PartNumber[idfru]=OUT;
		if ( tolower(IN) ~ /primary bus width/ ) PrimaryBusWidth[idfru]=OUT;
		if ( tolower(IN) ~ /product asset tag/ ) ProductAssetTag[idfru]=OUT;
		if ( tolower(IN) ~ /product manufacturer/ ) ProductManufacturer[idfru]=OUT;
		if ( tolower(IN) ~ /product name/ ) ProductName[idfru]=OUT;
		if ( tolower(IN) ~ /product part number/ ) ProductPartNumber[idfru]=OUT;
		if ( tolower(IN) ~ /product serial/ ) ProductSerial[idfru]=OUT;
		if ( tolower(IN) ~ /product version/ ) ProductVersion[idfru]=OUT;
		if ( tolower(IN) ~ /sdram capacity/ ) SDRAMCapacity[idfru]=OUT;
		if ( tolower(IN) ~ /sdram device width/ ) SDRAMDeviceWidth[idfru]=OUT;
		if ( tolower(IN) ~ /sdram die count/ ) SDRAMDieCount[idfru]=OUT;
		if ( tolower(IN) ~ /sdram package type/ ) SDRAMPackageType[idfru]=OUT;
		if ( tolower(IN) ~ /serial number/ ) SerialNumber[idfru]=OUT;
		if ( tolower(IN) ~ /technology/ ) Technology[idfru]=OUT;
		if ( tolower(IN) ~ /unsupported device/ ) Unsupporteddevice[idfru]=OUT;
	}
}
END {
	for (fru in FN) print "FRU",FN[fru],BoardMfg[fru],BoardMfgDate[fru],BoardPartNumber[fru],BoardProduct[fru],BoardSerial[fru],ChassisPartNumber[fru],ChassisSerial[fru],ChassisType[fru],ErrorDetectCor[fru],FRUDeviceDescription[fru],LogicalRankperDIMM[fru],ManufactureDate[fru],Manufacturer[fru],MemoryBankGroup[fru],MemoryBanks[fru],MemoryDensity[fru],Memorysize[fru],MemoryType[fru],NumberofRanks[fru],PartNumber[fru],PrimaryBusWidth[fru],ProductAssetTag[fru],ProductManufacturer[fru],ProductName[fru],ProductPartNumber[fru],ProductSerial[fru],ProductVersion[fru],SDRAMCapacity[fru],SDRAMDeviceWidth[fru],SDRAMDieCount[fru],SDRAMPackageType[fru],SerialNumber[fru],Technology[fru],Unsupporteddevice[fru];
}

