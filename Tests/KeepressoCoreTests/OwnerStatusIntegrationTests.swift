import Foundation
import Testing
@testable import KeepressoCore

@Test func unattendedMetadataRoundTripsThroughTheRealStatusFile() throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    let url = directory.appendingPathComponent("status.json")
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    StatusFile.write(.init(isActive: true, endsAt: now.addingTimeInterval(60), pid: 123, writtenAt: now,
        brewingStartedAt: now, brewingMode: "manual", returnsToAutomatic: true,
        lastUserInputAt: now.addingTimeInterval(-120)), to: url)
    let snapshot = try #require(StatusFile.read(from: url))
    #expect(snapshot.brewingStartedAt == now)
    #expect(snapshot.brewingMode == "manual")
    #expect(snapshot.returnsToAutomatic == true)
    #expect(snapshot.lastUserInputAt == now.addingTimeInterval(-120))
    StatusFile.write(.init(isActive: false, pid: 123, writtenAt: now), to: url)
    let idle = try #require(StatusFile.read(from: url))
    #expect(idle.brewingStartedAt == nil && idle.lastUserInputAt == nil)
    #expect(idle.brewingMode == nil && idle.returnsToAutomatic == nil)
}

@Test func automaticTimerPreferenceIsOptInAndSurvivesSettingsRoundTrip() throws {
    let older = try JSONDecoder().decode(KeepressoSettings.self, from: Data("{}".utf8))
    #expect(!older.automaticAfterManualTimer)
    var changed = older
    changed.automaticAfterManualTimer = true
    let decoded = try JSONDecoder().decode(KeepressoSettings.self, from: JSONEncoder().encode(changed))
    #expect(decoded.automaticAfterManualTimer)
}
