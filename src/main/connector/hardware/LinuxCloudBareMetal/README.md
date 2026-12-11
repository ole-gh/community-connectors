# LinuxCloudBareMetal

Use this connector on bare-metal Linux servers when out-of-band management is unavailable. The connector is **YAML** with embedded AWK parsers. It reads IPMI sensors and DCMI power using `ipmitool`, CPU inventory using `dmidecode`, OS-visible memory from `/proc/meminfo`, and whole SCSI/NVMe block-device capacity using `lsblk`.

## Proposed migration to MetricsHub 3.9.09

This is a proposal for the connector only. No Java modules, new test classes, synthetic replay resources, dependencies or build changes are part of the diff.

| File / change | Rationale |
| --- | --- |
| `LinuxCloudBareMetal.yaml` | Align the filename with the connector ID; replace legacy mapping `source` with `forEachRowOf`, use `= ...` expressions, remove deprecated compute fields, explicitly declare text/table output and replace ambiguous joins. |
| SDR collection and `sensors.awk` | Fetch once in `beforeAll`, parse records by exact field name, and reuse the table for fans and temperatures. Preserve sensor instances with missing measurements. Distinguish RPM from percentages and absent readings from zero; do not map unknown status to OK. |
| FRU and `allfru.awk` | Parse inventory by field name, preserve colons inside values, select chassis/product identity rather than a motherboard or PSU serial number. |
| DCMI and `power.awk` | Collect power independently of FRU inventory, so unsupported DCMI does not prevent enclosure discovery. Only report numeric active instantaneous watts. |
| CPU and `cpu.awk` | Read DMI once, keep socket/model/speed from the same record, include populated disabled sockets, convert MHz to Hz. |
| Memory and disks | Convert MemTotal from KiB to bytes. Read whole SCSI/NVMe devices with lsblk, excluding partitions. Use existing System metrics for OS-visible capacity rather than represent an aggregate as a physical component. |

References: [Legacy and Compatibility](https://github.com/MetricsHub/community-connectors/blob/00010d7bcbbd00f9892fe9163dc9392bb9d06c05/src/site/markdown/develop/legacy-and-compatibility.md), [Strict Content Types](https://github.com/MetricsHub/community-connectors/blob/00010d7bcbbd00f9892fe9163dc9392bb9d06c05/src/site/markdown/develop/design-principles.md#strict-content-types), [AWK](https://github.com/MetricsHub/community-connectors/blob/00010d7bcbbd00f9892fe9163dc9392bb9d06c05/src/site/markdown/develop/computes/awk.md), [Monitors and Jobs](https://github.com/MetricsHub/community-connectors/blob/00010d7bcbbd00f9892fe9163dc9392bb9d06c05/src/site/markdown/develop/monitors-and-jobs.md), [Metric and Attribute Naming](https://github.com/MetricsHub/community-connectors/blob/00010d7bcbbd00f9892fe9163dc9392bb9d06c05/src/site/markdown/develop/metric-naming.md).

## Decisions for review

- The connector ID changes from `lcbm` to `LinuxCloudBareMetal` because MetricsHub derives the ID from the filename. Update existing configurations if applicable.
- Proposed opt-in: select `+LinuxCloudBareMetal` explicitly. The actual BMC check replaces the help-output check; it cannot distinguish a cloud server from an ordinary IPMI server. Do not supersede LinuxIpmiTool without validating overlap. Linux System can also report OS capacity; avoid duplicate telemetry.
- The monitor names `fans`, `mem`, and `disksize` change to `fan`, `memory`, and `physical_disk`. OS-visible memory becomes `system.memory.limit`; whole-device sizes become `system.disk.limit` per disk instead of an aggregate. These are intentional proposals, not syntax-only changes; confirm compatibility with consumers.
- Sensor IDs combine the SDR number and entity, CPU IDs use DMI handles, and disk IDs use kernel names. Validate uniqueness on BMCs with multiple owners and stability after disk re-enumeration.
- The SDR parser covers full threshold temperature and fan sensors. Units and threshold availability depend on the actual device output. FRU and DCMI may be absent independently.

## Validation before merge

Configure a Linux resource with local OS commands or SSH, explicitly select the connector, and enable the configured sudo prefix for `/usr/bin/ipmitool` and `/usr/sbin/dmidecode` when needed. Use the MetricsHub CLI, for example:

```sh
metricshub <host> -t linux -c +LinuxCloudBareMetal -vvv
```

Add the actual connection options for the host. Check the BMC detection, FRU attributes, active/unavailable DCMI, populated sockets, memory and disk capacity, and SDR output (including zero readings, missing readings, unknown statuses and RPM/percentage thresholds). No real host capture, engine loading, JAWK execution or full replay has been validated. This is not a claim that the connector is ready to merge.

The standard repository-wide connector validation is `mvn verify -DfailIfNoTests=false -Dit.test=ConnectorLibraryIT` if desired; that is an existing library check, not a Java implementation of this connector. See [Run and Debug Locally](https://github.com/MetricsHub/community-connectors/blob/00010d7bcbbd00f9892fe9163dc9392bb9d06c05/src/site/markdown/develop/run-and-debug.md).
