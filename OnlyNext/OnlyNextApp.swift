import SwiftUI

@main
struct OnlyNextApp: App {
    @StateObject private var calendarService = CalendarService()
    @StateObject private var locationService = LocationService()
    @StateObject private var permissionManager = PermissionManager()

    @StateObject private var viewModel: EventViewModel

    init() {
        let calendarService = CalendarService()
        let locationService = LocationService()
        let permissionManager = PermissionManager()

        _calendarService = StateObject(wrappedValue: calendarService)
        _locationService = StateObject(wrappedValue: locationService)
        _permissionManager = StateObject(wrappedValue: permissionManager)

        _viewModel = StateObject(wrappedValue: EventViewModel(
            calendarService: calendarService,
            locationService: locationService,
            permissionManager: permissionManager
        ))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel, permissionManager: permissionManager)
        }
    }
}
