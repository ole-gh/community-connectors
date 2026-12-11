# Keep socket, processor model and maximum speed from the same DMI record.
function trimValue(value) {
    sub(/^[ \t\r\n]+/, "", value)
    sub(/[ \t\r\n]+$/, "", value)
    return value
}
function resetRecord() {
    handle = socketName = processorModel = population = maxHz = ""
}
function emitRecord() {
    # "Populated, Disabled" is still a physically present processor.
    if (handle != "" && tolower(population) ~ /^populated([, \t\r\n]|$)/) {
        print handle, socketName, processorModel, maxHz
    }
}
BEGIN {
    resetRecord()
}
/^Handle[ \t\r\n]/ {
    emitRecord()
    resetRecord()
    if ($0 ~ /DMI type 4,/) {
        handle = $2
        sub(/,$/, "", handle)
        handle = tolower(handle)
    }
    next
}
handle != "" {
    colon = index($0, ":")
    if (!colon) next
    field = tolower(trimValue(substr($0, 1, colon - 1)))
    data = trimValue(substr($0, colon + 1))
    if (field == "socket designation") socketName = data
    else if (field == "version") processorModel = data
    else if (field == "status") population = data
    else if (field == "max speed" && tolower(data) ~ /^[0-9]+([.][0-9]+)?[ \t\r\n]+mhz$/ && data + 0 > 0) {
        maxHz = sprintf("%.0f", data * 1000000)
    }
}
END {
    emitRecord()
}
