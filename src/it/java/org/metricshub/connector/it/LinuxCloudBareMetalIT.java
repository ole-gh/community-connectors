package org.metricshub.connector.it;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;

/** Targeted replay assertions on synthetic bare-metal command responses. */
class LinuxCloudBareMetalIT {

	@Test
	void replaySyntheticInventory() throws Exception {
		final var job = new EmulationITBase("LinuxCloudBareMetal");
		job.executeStrategies();
		final JsonNode monitors = new ObjectMapper().readTree(job.getTelemetryManager().toJson()).path("monitors");

		final JsonNode enclosure = monitor(monitors, "enclosure", "LCBM");
		assertEquals("Bare Metal: Model X", enclosure.path("attributes").path("model").asText());
		assertEquals("CHASSIS:001", enclosure.path("attributes").path("serial_number").asText());
		assertMetric(enclosure, "hw.enclosure.power", 112);

		assertMetric(monitor(monitors, "cpu", "0x0040"), "hw.cpu.speed.limit{limit_type=\"max\"}", 3000000000d);
		assertMetric(monitor(monitors, "cpu", "0x0041"), "hw.cpu.speed.limit{limit_type=\"max\"}", 4000000000d);
		assertFalse(hasMonitor(monitors, "cpu", "0x0042"));
		assertMetric(monitor(monitors, "memory", "LCBM"), "system.memory.limit", 16777216);
		assertMetric(monitor(monitors, "physical_disk", "sda"), "system.disk.limit", 1000000000);
		assertMetric(monitor(monitors, "physical_disk", "sdaa"), "system.disk.limit", 2000000000);
		assertMetric(monitor(monitors, "physical_disk", "nvme0n1"), "system.disk.limit", 3000000000d);
		assertFalse(hasMonitor(monitors, "physical_disk", "sda1"));
		assertFalse(hasMonitor(monitors, "physical_disk", "nvme0n1p1"));

		final JsonNode inlet = monitor(monitors, "temperature", "0x01@7.0");
		assertMetric(inlet, "hw.temperature", 24.5);
		assertMetric(inlet, "hw.temperature.limit{limit_type=\"high.critical\"}", 85);
		assertMissingMetric(monitor(monitors, "temperature", "0x02@7.0"), "hw.temperature");
		final JsonNode stopped = monitor(monitors, "fan", "0x20@29.0");
		assertMetric(stopped, "hw.fan.speed", 0);
		assertMetric(stopped, "hw.fan.speed.limit{limit_type=\"low.critical\"}", 500);
		assertEquals("failed", stopped.path("metrics").path("hw.status{hw.type=\"fan\"}").path("value").asText());
		final JsonNode duty = monitor(monitors, "fan", "0x21@29.0");
		assertMetric(duty, "hw.fan.speed_ratio", 0.5);
		assertMetric(duty, "hw.fan.speed_ratio.limit{limit_type=\"low.degraded\"}", 0.2);
		assertMissingMetric(duty, "hw.fan.speed");
		assertMissingMetric(duty, "hw.fan.speed.limit{limit_type=\"low.critical\"}");
		final JsonNode unknown = monitor(monitors, "fan", "0x22@29.0");
		assertMissingMetric(unknown, "hw.fan.speed");
		assertFalse("ok".equals(unknown.path("metrics").path("hw.status{hw.type=\"fan\"}").path("value").asText()));
	}

	private static boolean hasMonitor(final JsonNode monitors, final String type, final String id) {
		for (final JsonNode candidate : monitors) {
			if (matches(candidate, type, id)) {
				return true;
			}
		}
		return false;
	}

	private static boolean matches(final JsonNode candidate, final String type, final String id) {
		return type.equals(candidate.path("type").asText()) &&
			id.equals(candidate.path("attributes").path("id").asText()) &&
			"LinuxCloudBareMetal".equals(candidate.path("attributes").path("connector_id").asText());
	}

	private static JsonNode monitor(final JsonNode monitors, final String type, final String id) {
		JsonNode found = null;
		for (final JsonNode candidate : monitors) {
			if (matches(candidate, type, id)) {
				assertTrue(found == null, "Duplicate monitor: " + type + "/" + id);
				found = candidate;
			}
		}
		assertNotNull(found, "Missing monitor: " + type + "/" + id);
		return found;
	}

	private static void assertMetric(final JsonNode monitor, final String name, final double expected) {
		final JsonNode metric = monitor.path("metrics").path(name).path("value");
		assertTrue(metric.isNumber(), "Missing numeric value: " + name);
		assertEquals(expected, metric.asDouble(), 0.000001, name);
	}

	private static void assertMissingMetric(final JsonNode monitor, final String name) {
		final JsonNode value = monitor.path("metrics").path(name).path("value");
		assertFalse(value.isNumber(), "Unexpected numeric observation: " + name);
	}
}
