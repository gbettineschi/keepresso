import WidgetKit
import KeepressoCore

/// Mirrors the session state into the App Group the widget extension reads and
/// reloads the widgets (and, on macOS 26, the Control Center control). Extracted
/// from ``AppModel`` so the "write then reload" block lives in one place instead
/// of being copied between the per-second sync and the stop-on-quit write.
/// Also mirrors the same state into `status.json` for the `keepresso` CLI,
/// which is signed separately and cannot join the Team-ID-scoped App Group.
@MainActor
final class WidgetStateSync {
    /// The App Group defaults shared with the widget extension, or `nil` when
    /// the group entitlement isn't available (unsigned dev builds).
    private let defaults: UserDefaults?
    private let now: () -> ContinuousClock.Instant
    private let writeStatus: (StatusSnapshot) -> Void
    private struct Written: Equatable {
        var lastTriggerModeRequestID: UUID?
        var brewingStartedAt: Date?
        var brewingMode: String?
        var returnsToAutomatic: Bool?
        var lastUserInputAt: Date?
        var state: SharedSessionState
        var thermalState: String?
        var thermalGuardActive: Bool?
        var thermalBrewingPaused: Bool?
        var leaseIDs: [String]
        var leasesEnabled: Bool
        var lastWakeRequestId: String?
        var lastWakeRequestOutcome: String?
    }
    private var last: Written?
    private var lastStatusWrite: ContinuousClock.Instant?
    private let appVersion =
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String

    init(
        defaults: UserDefaults? = WidgetBridge.groupDefaults(),
        now: @escaping () -> ContinuousClock.Instant = { .now },
        writeStatus: @escaping (StatusSnapshot) -> Void = { StatusFile.write($0) }
    ) {
        self.defaults = defaults
        self.now = now
        self.writeStatus = writeStatus
    }

    func write(
        _ state: SharedSessionState,
        lastTriggerModeRequestID: UUID? = nil,
        brewingStartedAt: Date? = nil,
        brewingMode: String? = nil,
        returnsToAutomatic: Bool? = nil,
        lastUserInputAt: Date? = nil,
        leaseIDs: [String] = [],
        leasesEnabled: Bool = true,
        thermalState: String? = nil,
        thermalGuardActive: Bool? = nil,
        thermalBrewingPaused: Bool? = nil,
        lastWakeRequestId: String? = nil,
        lastWakeRequestOutcome: String? = nil
    ) {
        let written = Written(
            lastTriggerModeRequestID: lastTriggerModeRequestID,
            brewingStartedAt: brewingStartedAt,
            brewingMode: brewingMode,
            returnsToAutomatic: returnsToAutomatic,
            lastUserInputAt: lastUserInputAt,
            state: state,
            thermalState: thermalState, thermalGuardActive: thermalGuardActive,
            thermalBrewingPaused: thermalBrewingPaused,
            leaseIDs: leaseIDs, leasesEnabled: leasesEnabled,
            lastWakeRequestId: lastWakeRequestId, lastWakeRequestOutcome: lastWakeRequestOutcome
        )
        let instant = now()
        let heartbeatDue = (thermalGuardActive == true || thermalBrewingPaused == true)
            && lastStatusWrite.map { $0.duration(to: instant) >= .seconds(4) } == true
        guard written != last || heartbeatDue else { return }
        let stateChanged = state != last?.state
        last = written
        lastStatusWrite = instant
        writeStatus(StatusSnapshot(
            isActive: state.isActive,
            supportsTriggerModeControl: true,
            lastTriggerModeRequestID: lastTriggerModeRequestID,
            endsAt: state.endsAt,
            triggersEnabled: state.triggersEnabled,
            triggersPaused: state.triggersPaused,
            thermalState: thermalState,
            thermalGuardActive: thermalGuardActive,
            thermalBrewingPaused: thermalBrewingPaused,
            appVersion: appVersion,
            pid: ProcessInfo.processInfo.processIdentifier,
            writtenAt: Date(),
            leaseIDs: leaseIDs,
            leasesEnabled: leasesEnabled,
            lastWakeRequestId: lastWakeRequestId,
            lastWakeRequestOutcome: lastWakeRequestOutcome,
            brewingStartedAt: brewingStartedAt,
            brewingMode: brewingMode,
            returnsToAutomatic: returnsToAutomatic,
            lastUserInputAt: lastUserInputAt
        ))
        // Widgets don't render leases: skip the reload when only the lease
        // side of the snapshot moved.
        guard stateChanged, let defaults else { return }
        WidgetBridge.writeState(state, to: defaults)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetBridge.statusWidgetKind)
        if #available(macOS 26.0, *) {
            ControlCenter.shared.reloadControls(ofKind: WidgetBridge.controlKind)
        }
    }

    /// Drop the change-detection cache so the next ``write`` lands on disk
    /// unconditionally. The cache compares against this process's memory,
    /// not the file, so a foreign write to `status.json` (an older app
    /// instance's dying "stopped" snapshot during a single-instance
    /// takeover) would otherwise stick until the state next changes. The
    /// automation doorbell forces a write for exactly that reason: an
    /// acquire acknowledgment must reflect this process, not the corpse.
    func forceNextWrite() {
        last = nil
    }

    func consumeCommand() -> WidgetCommand? {
        guard let defaults else { return nil }
        return WidgetBridge.consumeCommand(from: defaults)
    }
}
