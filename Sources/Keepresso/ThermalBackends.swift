import Foundation
import KeepressoCore

/// Uses the same public pressure scale as the local status snapshot.
final class SystemThermalPressure: ThermalPressureReading {
    var current: ThermalPressureLevel? { Self.publicPressure() }

    static func publicPressure() -> ThermalPressureLevel? {
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: return .nominal
        case .fair: return .fair
        case .serious: return .serious
        case .critical: return .critical
        @unknown default: return nil
        }
    }
}

final class MachineThermalSensors: ThermalSensorReading {
    private let smcFallback = SMCThermalSensors()
    private lazy var cache = TTLCache<[String: Double]?>(ttl: 1.0) {
        Self.readAll()
    }

    private static func readAll() -> [String: Double]? {
        guard let readings = KPHIDTemperatureReadings() else { return nil }
        return readings.reduce(into: [:]) { result, entry in
            let value = entry.value.doubleValue
            // The HID list includes unpopulated slots reading 0 or absurd
            // values; the same plausibility band the SMC path uses.
            if SMCThermalSensors.isPlausibleCelsius(value) {
                result[entry.key] = value
            }
        }
    }

    func discoverSensors() -> [ThermalSensor] {
        if let readings = cache.current, !readings.isEmpty {
            return readings.keys.sorted().map { ThermalSensor(id: $0, name: $0) }
        }
        return smcFallback.discoverSensors()
    }

    func readCelsius(ids: [String]) -> [String: Double]? {
        guard !ids.isEmpty else { return nil }
        if let readings = cache.current, !readings.isEmpty {
            return readings.filter { ids.contains($0.key) }
        }
        return smcFallback.readCelsius(ids: ids)
    }
}
