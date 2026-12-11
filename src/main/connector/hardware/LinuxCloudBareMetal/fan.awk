BEGIN {
	FS=";"
    	OFS=";"

}

# Remove ( from txt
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
	return R
}
function discrete2status(txt) {
	if ( tolower(txt) ~ /degraded/ )
	{
		R="degraded"
	}
	else if ( tolower(txt) ~ /off/ )
	{
		R="failed"
	}
	else
	{
		R="ok"
	}
	return R
}
{


	IN=tolower($0)
	if ( tolower($2) ~ /fan/ )
		if ( IN !~ /fans/ && IN !~ /led/ &&  IN !~ /no reading/ &&  IN !~ /presence/ &&  IN !~ /err_led/ &&  IN !~ /fan redundancy/  && IN !~ /fan fault/ && IN !~/unknown/ )
		{
			if ( $31 ~ /percent/ )
			{
				gsub(/percent/,"",$31)
				Unit="prct"
			}
			else
			{
				Unit="rpm"
			}

			print "Fan",clean($2),clean($9),clean($16),clean($31),clean($32),discrete2status($36),clean($37),clean($40),clean($39),Unit
			print IN
	    	}
}

