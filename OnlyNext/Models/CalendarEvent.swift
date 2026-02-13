import Foundation
import EventKit

struct CalendarEvent: Identifiable, Equatable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let location: String?
    let notes: String?

    // Computed properties
    var isHappening: Bool {
        let now = Date()
        return now >= startDate && now <= endDate
    }

    var timeUntilStart: TimeInterval {
        return startDate.timeIntervalSince(Date())
    }

    var duration: TimeInterval {
        return endDate.timeIntervalSince(startDate)
    }

    var hasEnded: Bool {
        return Date() > endDate
    }

    // Initialize from EKEvent
    init(from event: EKEvent) {
        self.id = event.eventIdentifier
        self.title = event.title ?? "Untitled Event"
        self.startDate = event.startDate
        self.endDate = event.endDate
        self.location = event.location
        self.notes = event.notes
    }

    // For testing
    init(id: String = UUID().uuidString,
         title: String,
         startDate: Date,
         endDate: Date,
         location: String? = nil,
         notes: String? = nil) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.location = location
        self.notes = notes
    }

    static func == (lhs: CalendarEvent, rhs: CalendarEvent) -> Bool {
        return lhs.id == rhs.id
    }
}
