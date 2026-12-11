# Prefer the chassis/product FRU to the built-in FRU (ID 0).
# Do not identify the enclosure with a DIMM, PSU or motherboard serial number.
function trimValue(value) {
    sub(/^[[:space:]]+/, "", value)
    sub(/[[:space:]]+$/, "", value)
    return value
}
function knownValue(value,    lower) {
    lower = tolower(trimValue(value))
    if (lower == "" || lower ~ /^(unknown|not specified|not available|n\/a|none|to be filled by o\.e\.m\.)$/) return ""
    return value
}
{
    colon = index($0, ":")
    if (!colon) next
    field = tolower(trimValue(substr($0, 1, colon - 1)))
    data = trimValue(substr($0, colon + 1))
    if (field == "fru device description") {
        description = tolower(data)
        priority = 0
        if (description ~ /^chassis([[:space:](]|$)/) priority = 2
        else if (description ~ /\(id[[:space:]]+0\)$/) priority = 1
    }
    if (priority == 0) next
    data = knownValue(data)
    if (data == "") next
    if (field == "product manufacturer") vendors[priority] = data
    else if (field == "product name") models[priority] = data
    else if (field == "product serial") serials[priority] = data
    else if (field == "chassis serial" && serials[priority] == "") serials[priority] = data
}
END {
    vendorValue = vendors[2] != "" ? vendors[2] : vendors[1]
    modelValue = models[2] != "" ? models[2] : models[1]
    serialValue = serials[2] != "" ? serials[2] : serials[1]
    if (vendorValue != "") print "vendor", vendorValue
    if (modelValue != "") print "model", modelValue
    if (serialValue != "") print "serial", serialValue
}
