import Foundation
import KeepressoCore

/// Compile with WidgetStateSync.swift and the built KeepressoCore library.
/// Uses no App Group, widgets, real status file, UI, or power operations.
@main
struct ThermalStatusChecks {
    @MainActor
    static func main() {
        var instant = ContinuousClock.now
        var snapshots: [StatusSnapshot] = []
        let sync = WidgetStateSync(defaults: nil, now: { instant }, writeStatus: { snapshots.append($0) })
        let idle = SharedSessionState(isActive: false, triggersEnabled: false, triggersPaused: false)
        func check(_ condition: Bool, _ message: String) {
            guard condition else {
                print("FAIL: \(message)")
                exit(1)
            }
        }
        func write(_ pressure: String?, active: Bool? = nil, paused: Bool? = nil) {
            sync.write(idle, thermalState: pressure, thermalGuardActive: active, thermalBrewingPaused: paused)
        }

        write(nil)
        instant = instant.advanced(by: .seconds(5))
        write(nil)
        check(snapshots.count == 1, "idle status should not heartbeat")

        write("critical", active: true, paused: true)
        check(snapshots.count == 2, "thermal onset should write immediately")
        check(snapshots.last?.thermalGuardActive == true && snapshots.last?.thermalBrewingPaused == true,
              "thermal response must reach status")
        instant = instant.advanced(by: .seconds(3))
        write("critical", active: true, paused: true)
        check(snapshots.count == 2, "heartbeat must not run before four seconds")
        instant = instant.advanced(by: .seconds(1))
        write("critical", active: true, paused: true)
        check(snapshots.count == 3, "paused status must heartbeat after four seconds")

        write("serious", active: true, paused: true)
        check(snapshots.count == 4, "cooldown pressure transition should write immediately")
        instant = instant.advanced(by: .seconds(4))
        write("serious", active: true, paused: true)
        check(snapshots.count == 5, "cooldown must keep its heartbeat")
        write("unknown", active: true, paused: true)
        check(snapshots.count == 6, "unknown pressure must preserve the reported pause")

        write("nominal", active: false, paused: false)
        instant = instant.advanced(by: .seconds(4))
        write("nominal", active: false, paused: false)
        check(snapshots.count == 7, "recovery should stop the heartbeat")
        sync.forceNextWrite()
        write("nominal", active: false, paused: false)
        check(snapshots.count == 8, "forced status refresh must bypass change detection")
        print("Thermal status checks passed (10 assertions).")
    }
}
