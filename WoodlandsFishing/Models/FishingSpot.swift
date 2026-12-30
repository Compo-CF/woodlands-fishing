import Foundation
import CoreLocation

struct FishingSpot: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let latitude: Double
    let longitude: Double
    let manager: String
    let waterBodyType: WaterBody
    let access: AccessType
    let permitsRequired: [Permit]
    let catchAndReleaseOnly: Bool
    let bankFishing: Bool
    let boatAccess: BoatAccess
    let species: [Species]
    let parkingNotes: String?
    let restrictions: String?
    let description: String
    let sourceURL: String

    // v2.0 additions. All optional for backward compatibility with v1.x
    // cached data. Mirrors DESIGN_SYSTEM_V2.md Section 10.
    let coverPhotoURL: URL?
    let shadeLevel: ShadeLevel?
    let kidFriendly: Bool?
    let familyNotes: String?
    let bathroomType: BathroomType?
    let launchFee: String?
    let bestSeasonMonths: [Int]?       // 1-12, e.g. [3,4,5,10,11]
    let lastStockedDate: Date?         // populated by TPWD scraper (CFL spots)
    let usgsGaugeID: String?           // e.g. "08068090" Spring Creek near Spring

    // v2.4: TPWD rainbow trout schedule, "yyyy-MM-dd". Kept out of `species` because older app
    // versions reject the whole file on an unknown species value.
    let troutStocking: [String]?

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    var troutDates: [Date] {
        (troutStocking ?? []).compactMap { Self.dayFormatter.date(from: $0) }.sorted()
    }

    func nextTroutDate(after now: Date = .now) -> Date? {
        let today = Calendar.current.startOfDay(for: now)
        return troutDates.first { $0 >= today }
    }

    func lastTroutDate(before now: Date = .now) -> Date? {
        let today = Calendar.current.startOfDay(for: now)
        return troutDates.last { $0 < today }
    }

    /// "Trout due Jan 27" while a stocking is ahead, "Trout stocked Dec 29" for two weeks after one.
    func troutNote(now: Date = .now) -> String? {
        let style = Date.FormatStyle().month(.abbreviated).day()
        if let last = lastTroutDate(before: now), now.timeIntervalSince(last) < 14 * 86_400 {
            return "Trout stocked \(last.formatted(style))"
        }
        if let next = nextTroutDate(after: now) { return "Trout due \(next.formatted(style))" }
        return nil
    }

    /// Last and next stocking together: "Stocked Dec 22. Next Jan 8."
    func troutSummary(now: Date = .now) -> String {
        let style = Date.FormatStyle().month(.abbreviated).day()
        let last = lastTroutDate(before: now).map { "Stocked \($0.formatted(style))." }
        let next = nextTroutDate(after: now).map { "Next \($0.formatted(style))." }
        return [last, next ?? "Done for this season."].compactMap { $0 }.joined(separator: " ")
    }

    /// Every word must match somewhere: name, manager (village), description, parking notes or species.
    func matches(search: String) -> Bool {
        let words = search.split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return true }
        var text = [name, manager, description, parkingNotes ?? ""] + species.map(\.displayName)
        if troutStocking?.isEmpty == false { text.append("Rainbow trout") }
        let haystack = text.joined(separator: " ")
        return words.allSatisfy { haystack.localizedStandardContains(String($0)) }
    }

    func distance(from location: CLLocation) -> CLLocationDistance {
        location.distance(from: CLLocation(latitude: latitude, longitude: longitude))
    }
}
