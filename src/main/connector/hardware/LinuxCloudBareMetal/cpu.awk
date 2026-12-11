# Keep socket, processor model and maximum speed from the same DMI record.
function trimValue(value) {
    sub(/^[[:space:]]+/, "", value)
    sub(/[[:space:]]+$/, "", value)
    return value
}
function resetRecord() {
    handle = socketName = processorModel = population = maxHz = ""
}
function emitRecord() {
    # "Populated, Disabled" is still a physically present processor.
    if (handle != "" && tolower(population) ~ /^populated([,[:space:]]|$)/) {
        print handle, socketName, processorModel, maxHz
    }
}
BEGIN {
    resetRecord()
}
/^Handle[[:space:]]/ {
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
    else if (field == "max speed" && tolower(data) ~ /^[0-9]+([.][0-9]+)?[[:space:]]+mhz$/ && data + 0 > 0) {
        maxHz = sprintf("%.0f", data * 1000000)
    }
}
END {
    emitRecord()
}
