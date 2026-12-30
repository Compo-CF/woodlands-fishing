import XCTest
@testable import WoodlandsFishing

final class GuideTests: XCTestCase {
    private struct File: Decodable { let spots: [FishingSpot] }

    private func bundledSpots() throws -> [FishingSpot] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Spots", withExtension: "json"))
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(File.self, from: Data(contentsOf: url)).spots
    }

    private func bundledSeasons() throws -> [Season] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Seasons", withExtension: "json"))
        return try XCTUnwrap(Season.decode(Data(contentsOf: url)))
    }

    private func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 9) -> Date {
        Calendar.current.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    func testBundledSpotsAreSane() throws {
        let spots = try bundledSpots()
        XCTAssertGreaterThan(spots.count, 70)
        XCTAssertEqual(Set(spots.map(\.id)).count, spots.count)
        for s in spots {
            XCTAssertTrue((29.9...30.7).contains(s.latitude) && (-95.8 ... -95.2).contains(s.longitude), s.name)
            XCTAssertNotNil(URL(string: s.sourceURL), s.name)
            XCTAssertFalse((s.description + (s.parkingNotes ?? "") + (s.restrictions ?? "")).contains("\u{00E2}"), s.name)
            XCTAssertEqual(s.troutDates.count, (s.troutStocking ?? []).count, s.name)
        }
    }

    func testTroutSeasonListsStockedPondsSoonestFirst() throws {
        let trout = try XCTUnwrap(try bundledSeasons().first { $0.id == "trout" })
        XCTAssertEqual(trout.spots(from: try bundledSpots()).count, 9)
        XCTAssertTrue(trout.isActive(on: day(2026, 12, 30)))
        XCTAssertTrue(trout.isActive(on: day(2027, 3, 5)))
        XCTAssertFalse(trout.isActive(on: day(2027, 6, 1)))
    }

    func testTroutNoteWording() throws {
        let pond = try XCTUnwrap(try bundledSpots().first { $0.name == "Dennis Johnston Park Pond" }) // Dec 29, Jan 27
        XCTAssertEqual(pond.troutNote(now: day(2026, 12, 20)), "Trout due Dec 29")
        XCTAssertEqual(pond.troutNote(now: day(2026, 12, 29, 18)), "Trout due Dec 29")
        XCTAssertEqual(pond.troutNote(now: day(2026, 12, 30)), "Trout stocked Dec 29")
        XCTAssertEqual(pond.troutNote(now: day(2027, 1, 20)), "Trout due Jan 27")
        XCTAssertNil(pond.troutNote(now: day(2027, 6, 1)))
        XCTAssertEqual(pond.troutSummary(now: day(2026, 12, 20)), "Next Dec 29.")
        XCTAssertEqual(pond.troutSummary(now: day(2027, 1, 5)), "Stocked Dec 29. Next Jan 27.")
        XCTAssertEqual(pond.troutSummary(now: day(2027, 2, 5)), "Stocked Jan 27. Done for this season.")
    }

    func testSearchMatchesMoreThanTheName() throws {
        let spots = try bundledSpots()
        func hits(_ q: String) -> [String] { spots.filter { $0.matches(search: q) }.map(\.name) }
        XCTAssertTrue(hits("paloma").contains("Lake Paloma"))
        XCTAssertTrue(hits("tomball").contains("Burroughs Park Pond"))
        XCTAssertEqual(hits("rainbow trout").count, 9)
        XCTAssertGreaterThan(hits("crappie").count, 0)
        XCTAssertEqual(hits("").count, spots.count)
        XCTAssertTrue(hits("zzzz").isEmpty)
    }

    func testFilterCount() {
        var f = SpotFilter()
        XCTAssertEqual(f.activeCount, 0)
        f.searchText = "  "
        XCTAssertEqual(f.activeCount, 0)
        f.bankOnly = true; f.selectedSpecies = [.crappie]; f.searchText = "lake"
        XCTAssertEqual(f.activeCount, 3)
    }

    func testWeatherSnapshotFromForecast() throws {
        let json = """
        {"properties":{"periods":[
          {"endTime":"2026-12-30T08:00:00-06:00","temperature":41,"temperatureUnit":"F","windSpeed":"5 mph","windDirection":"N","shortForecast":"Clear"},
          {"endTime":"2026-12-30T09:00:00-06:00","temperature":44,"temperatureUnit":"F","windSpeed":"5 to 10 mph","windDirection":"NNE","shortForecast":"Mostly Sunny"}]}}
        """
        let hourly = try WeatherService.decoder.decode(WeatherService.Hourly.self, from: Data(json.utf8))
        let now = ISO8601DateFormatter().date(from: "2026-12-30T14:30:00Z")!
        let s = try WeatherService.snapshot(hourly: hourly, pressurePa: 101_325, latitude: 30.166, longitude: -95.4769, now: now)
        XCTAssertEqual(s.temperatureF, 44)
        XCTAssertEqual(s.windMph, 10)
        XCTAssertEqual(try XCTUnwrap(s.pressureInHg), 29.92, accuracy: 0.01)
    }

    /// NOAA solar calculator, 30.166 N 95.477 W.
    func testSunTimes() throws {
        let central = TimeZone(identifier: "America/Chicago")!
        let iso = ISO8601DateFormatter()
        let winter = try XCTUnwrap(SunTimes.on(iso.date(from: "2026-12-30T18:00:00Z")!, latitude: 30.166, longitude: -95.477, timeZone: central))
        XCTAssertEqual(winter.rise.timeIntervalSince(iso.date(from: "2026-12-30T13:17:42Z")!), 0, accuracy: 240)
        XCTAssertEqual(winter.set.timeIntervalSince(iso.date(from: "2026-12-30T23:31:18Z")!), 0, accuracy: 240)
    }
}
