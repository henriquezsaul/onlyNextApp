import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: EventViewModel
    @ObservedObject var permissionManager: PermissionManager
    @State private var showingCalendarList = false

    var body: some View {
        ZStack {
            if !viewModel.permissionsGranted {
                PermissionView(
                    permissionManager: permissionManager,
                    onRequestCalendar: {
                        await viewModel.requestCalendarPermission()
                    },
                    onRequestLocation: {
                        viewModel.requestLocationPermission()
                    }
                )
            } else if let event = viewModel.nextEvent {
                EventCardView(event: event, hasArrived: viewModel.hasArrived)
            } else {
                EmptyStateView()
            }

            // Calendar list button (only show when permissions granted)
            if viewModel.permissionsGranted {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: {
                            showingCalendarList = true
                        }) {
                            Image(systemName: "calendar.badge.plus")
                                .font(.title3)
                                .foregroundColor(.black.opacity(0.6))
                                .padding(16)
                                .background(Color.white.opacity(0.9))
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        }
                        .padding(.trailing, 20)
                        .padding(.top, 50)
                    }
                    Spacer()
                }
            }
        }
        .edgesIgnoringSafeArea(.all)
        .sheet(isPresented: $showingCalendarList) {
            CalendarListView(calendars: viewModel.availableCalendars)
        }
    }
}

#Preview {
    let calendarService = CalendarService()
    let locationService = LocationService()
    let permissionManager = PermissionManager()
    let viewModel = EventViewModel(
        calendarService: calendarService,
        locationService: locationService,
        permissionManager: permissionManager
    )

    return ContentView(viewModel: viewModel, permissionManager: permissionManager)
}
