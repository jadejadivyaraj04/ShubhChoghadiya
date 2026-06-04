//
//  ChoghadiyaEngineTests.swift
//
//  Verified against drikpanchang.com for Ahmedabad (23.0225°N, 72.5714°E)
//  Source: https://www.drikpanchang.com/muhurat/choghadiya.html?geoname-id=1279233
//

import XCTest
@testable import ShubhChoghadiya

final class ChoghadiyaEngineTests: XCTestCase {

    // MARK: - Helpers

    private var ahmedabad: (lat: Double, lon: Double, tz: TimeZone) {
        (23.0225, 72.5714, TimeZone(identifier: "Asia/Kolkata")!)
    }

    private func makeDate(y: Int, m: Int, d: Int, tz: TimeZone) -> Date {
        var c = DateComponents()
        c.year = y; c.month = m; c.day = d
        c.hour = 12  // midday — far from sunrise/sunset edges
        c.timeZone = tz
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    private func hm(_ date: Date, _ tz: TimeZone) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.timeZone = tz
        return f.string(from: date)
    }

    /// Signed minute difference (a − b) for "HH:mm" strings.
    private func minutesBetween(_ a: String, _ b: String) -> Int {
        let parts: (String) -> (Int, Int) = { s in
            let p = s.split(separator: ":").map { Int($0)! }
            return (p[0], p[1])
        }
        let (ah, am) = parts(a)
        let (bh, bm) = parts(b)
        return (ah * 60 + am) - (bh * 60 + bm)
    }

    // MARK: - Ahmedabad · Wednesday · May 20, 2026

    func testAhmedabad20May2026_DaySequenceAndTimes() {
        let tz = ahmedabad.tz
        let date = makeDate(y: 2026, m: 5, d: 20, tz: tz)

        let day = ChoghadiyaEngine.compute(
            date: date,
            latitude: ahmedabad.lat,
            longitude: ahmedabad.lon,
            timeZone: tz
        )

        // Expected from drikpanchang.com
        let expected: [(Choghadiya, String)] = [
            (.labh,  "05:57"),
            (.amrit, "07:37"),
            (.kaal,  "09:17"),
            (.shubh, "10:56"),
            (.rog,   "12:36"),
            (.udveg, "14:16"),
            (.chal,  "15:56"),
            (.labh,  "17:36"),
        ]

        XCTAssertEqual(day.daySlots.count, 8)

        for (i, (name, startHM)) in expected.enumerated() {
            let slot = day.daySlots[i]
            XCTAssertEqual(slot.name, name, "Slot \(i): expected \(name), got \(slot.name)")

            // ±2 minute tolerance vs drikpanchang
            let drift = abs(minutesBetween(hm(slot.start, tz), startHM))
            XCTAssertLessThanOrEqual(drift, 2,
                "Slot \(i) (\(name)) start drift > 2 min: expected \(startHM), got \(hm(slot.start, tz))")
        }
    }

    func testAhmedabad20May2026_SunriseSunset() {
        let tz = ahmedabad.tz
        let day = ChoghadiyaEngine.compute(
            date: makeDate(y: 2026, m: 5, d: 20, tz: tz),
            latitude: ahmedabad.lat,
            longitude: ahmedabad.lon,
            timeZone: tz
        )
        // drikpanchang: sunrise 05:57, sunset 19:16
        XCTAssertLessThanOrEqual(abs(minutesBetween(hm(day.sunrise, tz), "05:57")), 2,
            "Sunrise off by > 2 min: got \(hm(day.sunrise, tz))")
        XCTAssertLessThanOrEqual(abs(minutesBetween(hm(day.sunset,  tz), "19:16")), 2,
            "Sunset off by > 2 min: got \(hm(day.sunset, tz))")
    }

    func testAhmedabad20May2026_NightStartsWithUdveg() {
        let tz = ahmedabad.tz
        let day = ChoghadiyaEngine.compute(
            date: makeDate(y: 2026, m: 5, d: 20, tz: tz),
            latitude: ahmedabad.lat,
            longitude: ahmedabad.lon,
            timeZone: tz
        )
        XCTAssertEqual(day.nightSlots.count, 8)
        XCTAssertEqual(day.nightSlots.first?.name, .udveg,
            "Wednesday night must start with Udveg (per traditional rules)")
    }

    // MARK: - Engine rules

    func testWednesdayDayStarter() {
        XCTAssertEqual(ChoghadiyaRules.dayStart[4], .labh,
            "Wed (weekday=4) day starter must be Labh")
    }

    func testDaySequenceWrapsCorrectly() {
        let seq = ChoghadiyaRules.daySequence(startingFrom: .shubh)
        XCTAssertEqual(seq.count, 8)
        XCTAssertEqual(seq.first, .shubh)
        XCTAssertEqual(seq.last, .shubh)  // 8 entries wraps once through 7-cycle
    }

    func testWednesdayNightSequence() {
        let seq = ChoghadiyaRules.nightSequence(startingFrom: .udveg)
        // Expected per drikpanchang: Udveg, Shubh, Amrit, Chal, Rog, Kaal, Labh, Udveg
        XCTAssertEqual(seq, [.udveg, .shubh, .amrit, .chal, .rog, .kaal, .labh, .udveg])
    }

    // MARK: - Current/next lookup

    func testCurrentSlotLookupAtNoon() {
        let tz = ahmedabad.tz
        let noon = makeDate(y: 2026, m: 5, d: 20, tz: tz)
        let day = ChoghadiyaEngine.compute(date: noon,
                                           latitude: ahmedabad.lat,
                                           longitude: ahmedabad.lon,
                                           timeZone: tz)
        let current = day.currentSlot(at: noon)
        XCTAssertNotNil(current, "12:00 noon Wednesday should be inside Shubh (10:56–12:36)")
        XCTAssertEqual(current?.name, .shubh)
    }
}
