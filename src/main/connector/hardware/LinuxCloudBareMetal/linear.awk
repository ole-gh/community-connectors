{
	IN=$0
	if ( IN !~ /^$/ )
	{
		if ( IN ~ /^ [A-Z]/ )
		{
			IN = ";" substr(IN, RSTART + 2)
		}
		printf("%s",IN)
	}
	else
	{
		printf("\n")
	}
}

