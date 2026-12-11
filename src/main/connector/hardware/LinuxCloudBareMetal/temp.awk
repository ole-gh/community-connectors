BEGIN {
	FS=";"
    	OFS=";"

}
function clean(txt) {
	if ( txt ~ /\(/ )
	{
		R=substr(txt,1,index(txt,"(")-1)
		gsub (/ +$/,"",R)
	}
	else
	{
		R=txt
	}
	return tolower(R)
}
{


	IN=tolower($0)
	if ( IN ~ /temperature/ )
	{
		if ( IN !~ /no reading/ )
		{
			#print "Temp",$2,$9,$16,$31,$32,$37,$39 
			print "Temp",clean($2),clean($9),clean($16),clean($31),clean($32),clean($37),clean($40),clean($39)
			#print IN
		}
	}
}

