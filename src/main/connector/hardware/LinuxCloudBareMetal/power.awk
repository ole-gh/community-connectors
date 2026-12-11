BEGIN {
	FS=":";
	OFS=";"
}
function PrintAll(Tag)
{
	print Tag,OUT
}
{
	#Instantaneous power reading:                   112 Watts
	#Minimum during sampling period:                112 Watts
	#Maximum during sampling period:                140 Watts
	#Average power reading over sample period: 
	#
	OUT=tolower($2)
	gsub("watts","",OUT)
	gsub(/ +/,"",OUT)
	if ( $1 ~ /Instantaneous power reading/ ) { PrintAll("PowerInstant") };
	if ( $1 ~ /Minimum during sampling period/ ) { PrintAll("PowerMin") };
	if ( $1 ~ /Maximum during sampling period/ ) { PrintAll("PowerMax") };
	if ( $1 ~ /Average power reading over sample period/ ) { PrintAll("PowerAvg") };
}
