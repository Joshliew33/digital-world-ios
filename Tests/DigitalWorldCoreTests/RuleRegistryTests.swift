import XCTest
@testable import DigitalWorldCore

final class RuleRegistryTests: XCTestCase {
    private let noon = Date(timeIntervalSince1970: 1_800_446_400)

    func testEnabledDevicesResolveExpectedFamilyAndCapabilities() throws {
        let db = try ContentDatabase.bundled()

        for id in ["dmc-ver1", "dmc-ver2"] {
            XCTAssertEqual(DeviceRegistry.family(id, database: db), .color)
            let caps = DeviceRegistry.capabilities(id, database: db)
            XCTAssertTrue(caps.contains(.sequentialQuest))
            XCTAssertTrue(caps.contains(.abTraining))
            XCTAssertTrue(caps.contains(.backupSwap))
            XCTAssertTrue(caps.contains(.deviceLink))
            XCTAssertFalse(caps.contains(.freeBattle))
            XCTAssertFalse(caps.contains(.tapTraining))
            XCTAssertFalse(caps.contains(.adventureMap))
        }

        XCTAssertEqual(DeviceRegistry.family(ArchiveCareEngine.deviceID, database: db), .archive)
        XCTAssertEqual(DeviceRegistry.family("ultimate-lab", database: db), .legacyLab)
        for id in [ArchiveCareEngine.deviceID, "ultimate-lab"] {
            let caps = DeviceRegistry.capabilities(id, database: db)
            XCTAssertTrue(caps.contains(.freeBattle))
            XCTAssertTrue(caps.contains(.tapTraining))
            XCTAssertTrue(caps.contains(.adventureMap))
            XCTAssertFalse(caps.contains(.sequentialQuest))
            XCTAssertFalse(caps.contains(.abTraining))
            XCTAssertFalse(caps.contains(.backupSwap))
            XCTAssertFalse(caps.contains(.deviceLink))
        }
    }

    func testColorDispatchMatchesDirectEngineEquivalence() throws {
        let db = try ContentDatabase.bundled()
        var viaRegistry = try DeviceRegistry.newGame(database: db, deviceID: "dmc-ver1", eggID: "dmc-v1-egg", now: noon)
        var direct = viaRegistry

        let t1 = noon.addingTimeInterval(8)
        let r1 = try TimeEngine.advance(&viaRegistry, to: t1, database: db)
        let d1 = try DMCV1Engine.advance(&direct, to: t1, database: db)
        LifecycleManager.capture(&direct)
        XCTAssertEqual(r1, d1)
        XCTAssertEqual(viaRegistry, direct)

        let t2 = noon.addingTimeInterval(608)
        try GameEngine.perform(.feed("meat"), state: &viaRegistry, database: db, at: t2)
        _ = try DMCV1Engine.advance(&direct, to: t2, database: db)
        LifecycleManager.capture(&direct)
        try DMCV1Engine.perform(.feed("meat"), state: &direct, database: db, at: t2)
        XCTAssertEqual(viaRegistry, direct)

        let t3 = noon.addingTimeInterval(4 * 3600 + 37)
        let r3 = try TimeEngine.advance(&viaRegistry, to: t3, database: db)
        let d3 = try DMCV1Engine.advance(&direct, to: t3, database: db)
        LifecycleManager.capture(&direct)
        XCTAssertEqual(r3, d3)
        XCTAssertEqual(viaRegistry, direct)
    }

    func testLegacyDispatchMatchesDirectLegacyEngine() throws {
        let db = try ContentDatabase.bundled()
        var viaRegistry = try DeviceRegistry.newGame(database: db, deviceID: "ultimate-lab", eggID: "founder", now: noon)
        var direct = viaRegistry

        let t1 = noon.addingTimeInterval(360)
        let r1 = try TimeEngine.advance(&viaRegistry, to: t1, database: db)
        let d1 = try TimeEngine.legacyAdvance(&direct, to: t1, database: db)
        XCTAssertEqual(r1, d1)
        XCTAssertEqual(viaRegistry, direct)

        let t2 = noon.addingTimeInterval(900)
        try GameEngine.perform(.feed("meat"), state: &viaRegistry, database: db, at: t2)
        _ = try TimeEngine.legacyAdvance(&direct, to: t2, database: db)
        try GameEngine.legacyPerform(.feed("meat"), state: &direct, database: db, at: t2)
        XCTAssertEqual(viaRegistry, direct)
    }

    func testLegacyDeviceRuleJSONWithoutFamilyDecodesAndResolves() throws {
        let json = """
        {
          "id": "dmc-ver1",
          "name": "Digital Monster COLOR Ver.1",
          "enabled": true,
          "verifiedOriginal": true,
          "mode": "original",
          "notes": "",
          "hungerEveryMinutes": 45,
          "strengthEveryMinutes": 90,
          "wasteEveryMinutes": 120,
          "careGraceMinutes": 10,
          "freezeSupported": true,
          "manualRestSupported": false,
          "foods": ["meat", "protein"],
          "eggs": ["dmc-v1-egg"]
        }
        """
        let decoded = try JSONDecoder().decode(DeviceRule.self, from: Data(json.utf8))
        XCTAssertNil(decoded.family)
        XCTAssertEqual(decoded.resolvedFamily, .color)

        let declaredJSON = json.replacingOccurrences(of: "\"eggs\": [\"dmc-v1-egg\"]",
                                                     with: "\"eggs\": [\"dmc-v1-egg\"], \"family\": \"dmClassic\"")
        let declared = try JSONDecoder().decode(DeviceRule.self, from: Data(declaredJSON.utf8))
        XCTAssertEqual(declared.family, .dmClassic)
        XCTAssertEqual(declared.resolvedFamily, .dmClassic)
    }

    func testSavedGamesAcrossDevicesDispatchAfterRoundTrip() throws {
        let db = try ContentDatabase.bundled()
        let store = SaveStore(directory: URL(fileURLWithPath: "/unused"), database: db)
        let samples: [(GameState, RuleFamily)] = [
            (try DeviceRegistry.newGame(database: db, deviceID: "dmc-ver1", eggID: "dmc-v1-egg", now: noon), .color),
            (try DeviceRegistry.newGame(database: db, deviceID: "dmc-ver2", eggID: "dmc-v2-egg", now: noon), .color),
            (try DeviceRegistry.newGame(database: db, deviceID: "ultimate-lab", eggID: "founder", now: noon), .legacyLab),
            (try ArchiveCareEngine.adopt("agumon", database: db, at: noon), .archive)
        ]

        for (game, expectedFamily) in samples {
            let restored = try store.decode(store.encode(game)).state
            XCTAssertEqual(DeviceRegistry.family(restored.deviceID, database: db), expectedFamily)
            XCTAssertEqual(DeviceRegistry.engine(for: restored.deviceID, database: db).family, expectedFamily)
        }
    }
}
