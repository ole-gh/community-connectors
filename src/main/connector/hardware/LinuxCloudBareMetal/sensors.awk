# Parse full SDR records by exact field name; keep inventory rows without readings.
function trimValue(value) {
    sub(/^[[:space:]]+/, "", value)
    sub(/[[:space:]]+$/, "", value)
    return value
}
function numericValue(value,    numberText, rest) {
    value = trimValue(value)
    if (!match(value, /^[-+]?[0-9]+([.][0-9]+)?/)) return ""
    numberText = substr(value, RSTART, RLENGTH)
    rest = substr(value, RLENGTH + 1)
    if (rest != "" && rest !~ /^[[:space:]%(]/) return ""
    return numberText
}
function readingUnit(value) {
    value = tolower(value)
    if (value ~ /degrees[[:space:]]+c[[:space:]]*$/) return "cel"
    if (value ~ /rpm[[:space:]]*$/) return "rpm"
    if (value ~ /(percent|%)[[:space:]]*$/) return "ratio"
    return ""
}
function normalizedStatus(value) {
    value = tolower(trimValue(value))
    if (value == "ok") return "ok"
    if (value ~ /^(nc|lnc|unc|degraded|non-critical|lower non-critical|upper non-critical)$/) return "degraded"
    if (value ~ /^(cr|lcr|ucr|nr|lnr|unr|critical|failed|non-recoverable|lower critical|upper critical|lower non-recoverable|upper non-recoverable)$/) return "failed"
    return ""
}
function resetRecord() {
    sensorNumber = sensorName = entityCode = entityName = sensorType = reading = rawStatus = ""
    lowerWarning = lowerCritical = lowerFatal = upperWarning = upperCritical = upperFatal = ""
}
function emitRecord(    sensorKey, unit, value, warning, critical, status, temp, rpm, ratio, tempWarn, tempCrit, rpmWarn, rpmCrit, ratioWarn, ratioCrit) {
    if (sensorNumber == "" || (sensorType != "temperature" && sensorType != "fan")) return
    sensorKey = sensorNumber
    if (entityCode != "") sensorKey = sensorKey "@" entityCode
    unit = readingUnit(reading)
    value = numericValue(reading)
    status = normalizedStatus(rawStatus)
    if (sensorType == "temperature" && unit == "cel") {
        temp = value
        tempWarn = numericValue(upperWarning)
        tempCrit = numericValue(upperCritical)
        if (tempCrit == "") tempCrit = numericValue(upperFatal)
    } else if (sensorType == "fan" && (unit == "rpm" || unit == "ratio")) {
        warning = numericValue(lowerWarning)
        critical = numericValue(lowerCritical)
        if (critical == "") critical = numericValue(lowerFatal)
        if (value != "" && value + 0 < 0) value = ""
        if (warning != "" && warning + 0 < 0) warning = ""
        if (critical != "" && critical + 0 < 0) critical = ""
        if (unit == "rpm") {
            rpm = value
            rpmWarn = warning
            rpmCrit = critical
        } else {
            if (value != "" && value + 0 <= 100) ratio = value / 100
            if (warning != "" && warning + 0 <= 100) ratioWarn = warning / 100
            if (critical != "" && critical + 0 <= 100) ratioCrit = critical / 100
        }
    }
    # With output: table each print argument is a cell, including empty cells.
    print sensorType, sensorKey, sensorName, entityName, temp, rpm, ratio, tempWarn, tempCrit, rpmWarn, rpmCrit, ratioWarn, ratioCrit, status, rawStatus
}
BEGIN {
    resetRecord()
}
{
    colon = index($0, ":")
    if (!colon) next
    field = tolower(trimValue(substr($0, 1, colon - 1)))
    data = trimValue(substr($0, colon + 1))
    if (field == "sensor id") {
        emitRecord()
        resetRecord()
        if (match(data, /\(0[xX][[:xdigit:]]+\)$/)) {
            sensorNumber = tolower(substr(data, RSTART + 1, RLENGTH - 2))
            sensorName = trimValue(substr(data, 1, RSTART - 1))
        }
    } else if (field == "entity id") {
        if (match(data, /^[0-9]+([.][0-9]+)?/)) entityCode = substr(data, RSTART, RLENGTH)
        entityName = data
    } else if (field == "sensor type (threshold)" || field == "sensor type") {
        data = tolower(data)
        if (data ~ /^temperature([[:space:](]|$)/) sensorType = "temperature"
        else if (data ~ /^fan([[:space:](]|$)/) sensorType = "fan"
    } else if (field == "sensor reading") reading = data
    else if (field == "status") rawStatus = data
    else if (field == "lower non-critical") lowerWarning = data
    else if (field == "lower critical") lowerCritical = data
    else if (field == "lower non-recoverable") lowerFatal = data
    else if (field == "upper non-critical") upperWarning = data
    else if (field == "upper critical") upperCritical = data
    else if (field == "upper non-recoverable") upperFatal = data
}
END {
    emitRecord()
}
