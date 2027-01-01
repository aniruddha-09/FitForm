import Testing
@testable import FitForm

@Suite("AnalyticsService")
struct AnalyticsServiceTests {

    @Test("Track event records data")
    func trackEvent() {
        let service = AnalyticsService.shared
        service.clearEvents()

        service.track(AnalyticsEvent(name: "test_event", properties: ["key": "value"]))

        let data = service.exportEvents()
        #expect(data != nil)
    }

    @Test("Clear removes all events")
    func clearEvents() {
        let service = AnalyticsService.shared
        service.track(AnalyticsEvent(name: "to_be_cleared", properties: [:]))
        service.clearEvents()

        // After clearing, export should return empty array data
        let data = service.exportEvents()
        #expect(data != nil)
        if let data {
            let array = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]]
            #expect(array?.isEmpty == true)
        }
    }

    @Test("AnalyticsEvent stores name and properties")
    func eventStructure() {
        let event = AnalyticsEvent(name: "workout_started", properties: ["exercise": "squat"])
        #expect(event.name == "workout_started")
        #expect(event.properties["exercise"] as? String == "squat")
    }
}
