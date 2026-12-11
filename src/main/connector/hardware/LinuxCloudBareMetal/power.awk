# DCMI instantaneous power only; zero is a valid observation.
# An inactive reading or missing/non-numeric value is not a zero.
{
    colon = index($0, ":")
    if (!colon) next
    field = tolower(substr($0, 1, colon - 1))
    value = substr($0, colon + 1)
    sub(/^[[:space:]]+/, "", value)
    sub(/[[:space:]]+$/, "", value)
    if (field ~ /instantaneous power reading[[:space:]]*$/ && tolower(value) ~ /^[0-9]+([.][0-9]+)?[[:space:]]+watts$/) {
        sub(/[[:space:]]+[Ww][Aa][Tt][Tt][Ss]$/, "", value)
        watts = value
    } else if (field ~ /power reading state is[[:space:]]*$/) {
        if (tolower(value) != "activated") inactive = 1
    }
}
END {
    if (!inactive && watts != "") printf "%s", watts
}
