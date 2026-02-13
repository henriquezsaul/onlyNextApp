import Foundation
import EventKit
import Combine

class CalendarService: ObservableObject {
    @Published var nextEvent: CalendarEvent?
    @Published var authorizationStatus: EKAuthorizationStatus = .notDetermined
    @Published var availableCalendars: [EKCalendar] = []

    private let eventStore = EKEventStore()
    private var cancellables = Set<AnyCancellable>()

    init() {
        checkAuthorizationStatus()
        setupNotifications()
    }

    // Check current authorization status
    func checkAuthorizationStatus() {
        if #available(iOS 17.0, *) {
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
        } else {
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
        }
    }

    // Request calendar access permission
    func requestAccess() async -> Bool {
        do {
            if #available(iOS 17.0, *) {
                let granted = try await eventStore.requestFullAccessToEvents()
                await MainActor.run {
                    self.authorizationStatus = granted ? .fullAccess : .denied
                }
                if granted {
                    await fetchNextEvent()
                }
                return granted
            } else {
                let granted = try await eventStore.requestAccess(to: .event)
                await MainActor.run {
                    self.authorizationStatus = granted ? .authorized : .denied
                }
                if granted {
                    await fetchNextEvent()
                }
                return granted
            }
        } catch {
            print("Error requesting calendar access: \(error)")
            await MainActor.run {
                self.authorizationStatus = .denied
            }
            return false
        }
    }

    // Get all available calendars
    func fetchAvailableCalendars() -> [EKCalendar] {
        // Get all calendars for events from all sources
        let allCalendars = eventStore.calendars(for: .event)

        // Log available calendars for debugging
        print("📅 Found \(allCalendars.count) calendar(s):")
        for calendar in allCalendars {
            print("  - \(calendar.title) (Source: \(calendar.source.title), Type: \(calendar.type.rawValue))")
        }

        return allCalendars
    }

    // Fetch next upcoming event from all calendars
    func fetchNextEvent() async {
        guard authorizationStatus == .fullAccess || authorizationStatus == .authorized else {
            await MainActor.run {
                self.nextEvent = nil
                self.availableCalendars = []
            }
            return
        }

        // Get all available calendars explicitly
        let calendars = fetchAvailableCalendars()

        await MainActor.run {
            self.availableCalendars = calendars
        }

        guard !calendars.isEmpty else {
            print("⚠️ No calendars available")
            await MainActor.run {
                self.nextEvent = nil
            }
            return
        }

        let now = Date()
        let oneYearFromNow = Calendar.current.date(byAdding: .year, value: 1, to: now)!

        // Fetch events from ALL calendars (passing nil fetches from all)
        // We could also pass specific calendars: calendars parameter
        // Using nil is more efficient and gets all calendars automatically
        let predicate = eventStore.predicateForEvents(withStart: now, end: oneYearFromNow, calendars: nil)
        let events = eventStore.events(matching: predicate)

        print("📊 Found \(events.count) total event(s) across all calendars")

        // Filter future events and sort by start date
        let upcomingEvents = events
            .filter { $0.startDate > now || $0.endDate > now }
            .sorted { $0.startDate < $1.startDate }

        print("⏭️ Found \(upcomingEvents.count) upcoming event(s)")

        await MainActor.run {
            if let firstEvent = upcomingEvents.first {
                self.nextEvent = CalendarEvent(from: firstEvent)
                print("✅ Next event: \(firstEvent.title ?? "Untitled") on \(firstEvent.startDate)")
            } else {
                self.nextEvent = nil
                print("ℹ️ No upcoming events found")
            }
        }
    }

    // Setup notifications for event changes
    private func setupNotifications() {
        NotificationCenter.default.publisher(for: .EKEventStoreChanged)
            .sink { [weak self] _ in
                Task {
                    await self?.fetchNextEvent()
                }
            }
            .store(in: &cancellables)
    }

    // Check if current event has ended and fetch next
    func refreshIfNeeded() async {
        if let event = nextEvent, event.hasEnded {
            await fetchNextEvent()
        }
    }
}
