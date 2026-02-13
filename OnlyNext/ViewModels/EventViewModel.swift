import Foundation
import Combine
import EventKit

class EventViewModel: ObservableObject {
    @Published var nextEvent: CalendarEvent?
    @Published var hasArrived: Bool = false
    @Published var permissionsGranted: Bool = false
    @Published var availableCalendars: [EKCalendar] = []

    private let calendarService: CalendarService
    private let locationService: LocationService
    private let permissionManager: PermissionManager

    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: Timer?

    init(calendarService: CalendarService,
         locationService: LocationService,
         permissionManager: PermissionManager) {
        self.calendarService = calendarService
        self.locationService = locationService
        self.permissionManager = permissionManager

        setupBindings()
        startRefreshTimer()
    }

    // Setup reactive bindings
    private func setupBindings() {
        // Observe calendar service
        calendarService.$nextEvent
            .sink { [weak self] event in
                self?.handleEventChange(event)
            }
            .store(in: &cancellables)

        calendarService.$authorizationStatus
            .sink { [weak self] status in
                self?.permissionManager.updateCalendarStatus(status)
                self?.updatePermissionsGranted()
            }
            .store(in: &cancellables)

        calendarService.$availableCalendars
            .assign(to: &$availableCalendars)

        // Observe location service
        locationService.$hasArrivedAtLocation
            .assign(to: &$hasArrived)

        locationService.$authorizationStatus
            .sink { [weak self] status in
                self?.permissionManager.updateLocationStatus(status)
                self?.updatePermissionsGranted()
            }
            .store(in: &cancellables)

        // Observe permission manager
        permissionManager.$calendarStatus
            .combineLatest(permissionManager.$locationStatus)
            .map { [weak self] _, _ in
                self?.permissionManager.isReady ?? false
            }
            .assign(to: &$permissionsGranted)
    }

    // Handle event changes
    private func handleEventChange(_ event: CalendarEvent?) {
        nextEvent = event

        if let event = event, let location = event.location, !location.isEmpty {
            // Setup geofence for new event
            locationService.resetArrivalStatus()
            Task {
                await locationService.setupGeofence(for: location)
            }
        } else {
            // Clear geofence if no location
            locationService.clearGeofence()
        }

        // Adjust timer frequency based on event timing
        adjustTimerFrequency()
    }

    // Update permissions granted status
    private func updatePermissionsGranted() {
        permissionsGranted = permissionManager.isReady
    }

    // Request calendar permission
    func requestCalendarPermission() async {
        _ = await calendarService.requestAccess()
    }

    // Request location permission
    func requestLocationPermission() {
        locationService.requestPermission()
    }

    // Refresh event data
    func refresh() {
        Task {
            await calendarService.refreshIfNeeded()
        }
    }

    // Start refresh timer
    private func startRefreshTimer() {
        // Initial check
        refresh()

        // Setup timer
        adjustTimerFrequency()
    }

    // Adjust timer frequency based on event timing
    private func adjustTimerFrequency() {
        refreshTimer?.invalidate()

        guard let event = nextEvent else {
            // Check every minute if no event
            refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
                self?.refresh()
            }
            return
        }

        // Check every second if event starts within 1 hour
        if event.timeUntilStart < 3600 && !event.hasEnded {
            refreshTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                self?.refresh()
                self?.objectWillChange.send()
            }
        } else {
            // Check every minute otherwise
            refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
                self?.refresh()
            }
        }
    }

    deinit {
        refreshTimer?.invalidate()
    }
}
