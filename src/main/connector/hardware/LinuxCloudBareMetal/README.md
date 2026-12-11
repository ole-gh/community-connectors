# LinuxCloudBareMetal

Use this opt-in connector for bare-metal Linux servers when out-of-band management is unavailable. It reads IPMI sensors and DCMI power through `ipmitool`, CPU inventory through `dmidecode`, OS-visible memory from `/proc/meminfo`, and whole SCSI/NVMe block-device capacity through `lsblk`.

Configure a Linux resource with local OS commands or SSH, and select `+LinuxCloudBareMetal` explicitly. Configure sudo for `/usr/bin/ipmitool` and `/usr/sbin/dmidecode` when needed. The IPMI BMC must be accessible in-band. DCMI, DMI and FRU inventory can be unavailable independently; missing data is not a zero reading.

The connector ID is now `LinuxCloudBareMetal` (formerly the filename `lcbm.yaml`). It does not supersede LinuxIpmiTool. Avoid enabling both for the same resource when they report the same sensors; Linux System may also report OS memory and disk information. Sensor IDs are based on the SDR sensor number and entity, CPU IDs on populated DMI handles, and block-device IDs on kernel names (which may change if devices are re-enumerated). OS-visible memory and disks are deliberately not represented as a DIMM or an aggregate physical disk.

The SDR parser preserves temperature/fan instances with missing measurements. It only emits values and limits in recognized Celsius, RPM or percentage units; percent is normalized to a fraction. Unknown statuses are not silently mapped to OK. This connector covers full threshold SDRs, not every discrete sensor; validate the sensor identity scheme for BMCs with multiple sensor owners.

## Validation

The integration-test resources in `src/it/resources/LinuxCloudBareMetal` are synthetic, not a cloud provider recording. Run:

```sh
mvn verify -DfailIfNoTests=false -Dit.test=ConnectorLibraryIT
mvn verify -DfailIfNoTests=false -Dit.test=LinuxCloudBareMetalIT
mvn verify
```

Record a representative real host using the connector before merging; review the emitted telemetry and freeze the verified `expected/expected.json` with the standard AbstractConnectorReplayIT workflow. No expected output was generated from a real device yet.
