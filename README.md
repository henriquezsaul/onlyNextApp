# Only Next

A minimalist iOS app that displays only your next upcoming calendar event to reduce overwhelm.

## Features

- **Single Event Focus**: Only shows your next upcoming event
- **All Calendars Supported**: Automatically accesses all connected calendars (iCloud, Google, Exchange, CalDAV, Local)
- **Calendar Visibility**: Tap the calendar button to see all your connected calendars
- **Location-Based Details**: Automatically expands event details when you arrive at the location
- **Auto-Refresh**: Seamlessly transitions to the next event when the current one ends
- **Minimal Design**: Clean black and white interface with bold typography
- **Privacy-First**: All data stays on your device, no servers or tracking

## Requirements

- iOS 17.0 or later
- Xcode 15.0 or later
- Calendar access permission
- Location access permission (for geofencing features)

## Setup Instructions

1. **Open the Project**
   ```bash
   cd OnlyNext
   open OnlyNext.xcodeproj
   ```

2. **Configure Signing**
   - Select the OnlyNext project in the navigator
   - Select the OnlyNext target
   - Go to "Signing & Capabilities"
   - Select your development team

3. **Build and Run**
   - Select a simulator or connected device
   - Press Cmd+R to build and run
   - Grant calendar and location permissions when prompted

4. **Add Test Events**
   - Open the Calendar app
   - Add some test events with future dates
   - Optionally add locations to test geofencing

## Project Structure

```
OnlyNext/
├── OnlyNext/
│   ├── OnlyNextApp.swift           # App entry point
│   ├── Info.plist                  # App configuration
│   │
│   ├── Models/
│   │   └── CalendarEvent.swift     # Event data model
│   │
│   ├── Services/
│   │   ├── CalendarService.swift   # EventKit integration
│   │   └── LocationService.swift   # CoreLocation geofencing
│   │
│   ├── ViewModels/
│   │   └── EventViewModel.swift    # MVVM coordination
│   │
│   ├── Views/
│   │   ├── ContentView.swift       # Main container
│   │   ├── EventCardView.swift     # Event display
│   │   ├── EmptyStateView.swift    # No events screen
│   │   └── PermissionView.swift    # Permission requests
│   │
│   └── Utilities/
│       ├── PermissionManager.swift # Permission handling
│       └── TimeFormatter.swift     # Date/time formatting
│
└── OnlyNextTests/
    └── EventViewModelTests.swift   # Unit tests
```

## Architecture

The app follows the MVVM (Model-View-ViewModel) pattern:

- **Models**: `CalendarEvent` represents event data
- **Services**: `CalendarService` and `LocationService` handle system integrations
- **ViewModels**: `EventViewModel` coordinates services and publishes data to views
- **Views**: SwiftUI views for different app states
- **Utilities**: Helper classes for permissions and formatting

## How It Works

1. **Calendar Integration**: Uses EventKit to fetch your next upcoming event
2. **Geofencing**: Creates a 100-meter radius geofence around event locations
3. **Auto-Refresh**: Timer-based system checks for event transitions
4. **Permission Management**: Requests and monitors calendar and location permissions

## Testing

Run unit tests with Cmd+U or via the Test navigator in Xcode.

The test suite covers:
- Event state management
- Permission handling
- Event transitions
- Arrival detection

## Privacy

- All calendar data is processed locally on your device
- No data is sent to external servers
- Location data is only used for geofencing event locations
- No analytics or tracking

## Troubleshooting

**Permissions not working?**
- Go to Settings → Privacy & Security → Calendars → OnlyNext
- Go to Settings → Privacy & Security → Location Services → OnlyNext
- Ensure both are enabled

**Events not showing?**
- Make sure you have future events in your Calendar app
- Check that calendar permissions are granted
- Try refreshing by pulling down on the app

**Geofencing not triggering?**
- Ensure location permissions are set to "While Using the App"
- Make sure the event has a valid location address
- Geofencing may not work reliably in the simulator

## License

MIT License - Feel free to use and modify as needed.
