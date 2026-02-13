# Calendar Access - Implementation Details

## Overview
The app now explicitly ensures access to ALL connected calendars on the user's iPhone, including:
- iCloud calendars
- Google calendars (synced via Settings → Accounts)
- Exchange calendars
- Outlook calendars
- CalDAV calendars
- Local device calendars
- Subscribed calendars

## What Was Added

### 1. Enhanced CalendarService
**File**: `OnlyNext/Services/CalendarService.swift`

Added features:
- `@Published var availableCalendars` - Tracks all connected calendars
- `fetchAvailableCalendars()` - Explicitly fetches all calendar sources
- Debug logging to console showing:
  - Number of calendars found
  - Calendar names
  - Calendar sources (iCloud, Google, Exchange, etc.)
  - Calendar types

### 2. Calendar List View
**File**: `OnlyNext/Views/CalendarListView.swift`

A new view that displays:
- All connected calendars with their names
- Calendar source (iCloud, Google, etc.)
- Calendar type (Local, CalDAV, Exchange, etc.)
- Calendar color indicators
- Total count of calendars

### 3. Updated ViewModel
**File**: `OnlyNext/ViewModels/EventViewModel.swift`

Added:
- `@Published var availableCalendars` - Exposes calendars to views
- Reactive binding from CalendarService

### 4. Updated ContentView
**File**: `OnlyNext/Views/ContentView.swift`

Added:
- Floating calendar button (top-right corner)
- Sheet presentation for CalendarListView
- Only visible when permissions are granted

## How It Works

### Fetching Events from All Calendars
```swift
// In CalendarService.fetchNextEvent()
let calendars = eventStore.calendars(for: .event)  // Gets ALL calendars
let predicate = eventStore.predicateForEvents(
    withStart: now,
    end: oneYearFromNow,
    calendars: nil  // nil = fetch from ALL calendars
)
```

### Debug Console Output
When the app runs, you'll see console output like:
```
📅 Found 5 calendar(s):
  - Work (Source: iCloud, Type: 0)
  - Personal (Source: iCloud, Type: 0)
  - Google Calendar (Source: Gmail, Type: 1)
  - Holidays (Source: CalDAV, Type: 3)
  - Birthdays (Source: Local, Type: 4)
📊 Found 12 total event(s) across all calendars
⏭️ Found 8 upcoming event(s)
✅ Next event: Team Meeting on 2026-02-14 10:00:00
```

## User Experience

### Viewing Connected Calendars
1. Open the app
2. Grant calendar permissions
3. Tap the calendar icon (📅➕) in the top-right corner
4. See a list of all connected calendars with:
   - Calendar name
   - Color indicator
   - Source (where it syncs from)
   - Type (Local, CalDAV, etc.)

### If No Calendars Are Found
The app will show a helpful message:
- "No Calendars Found"
- Instruction to set up calendars in the Calendar app

## Calendar Sources Supported

### iCloud Calendars ✅
Automatically synced when signed into iCloud

### Google Calendar ✅
1. Settings → Calendar → Accounts
2. Add Google account
3. Enable Calendar sync

### Microsoft Exchange/Outlook ✅
1. Settings → Calendar → Accounts
2. Add Exchange account
3. Enable Calendar sync

### CalDAV Calendars ✅
1. Settings → Calendar → Accounts
2. Add Account → Other → CalDAV
3. Enter server details

### Local Calendars ✅
Created directly on device in Calendar app

### Subscribed Calendars ✅
Calendar subscriptions (webcal://)

## Verification Steps

### 1. Check Console Logs
When running in Xcode, check the console for calendar detection logs:
```
📅 Found X calendar(s):
```

### 2. View Calendar List
Tap the calendar button in the app to see all detected calendars

### 3. Test with Multiple Calendars
1. Add a test event to different calendars
2. Verify the app shows events from all calendars
3. The next event should come from ANY calendar, not just one

### 4. Test Different Sources
- Add an event to iCloud calendar
- Add an event to Google calendar
- Verify both appear in the app

## Permission Requirements

The app requests **Full Access** to calendars (iOS 17+):
```swift
let granted = try await eventStore.requestFullAccessToEvents()
```

This ensures:
- Read access to all calendar events
- Access to all calendar sources
- Real-time updates when events change

## Technical Notes

### Why `calendars: nil`?
```swift
let predicate = eventStore.predicateForEvents(
    withStart: now,
    end: oneYearFromNow,
    calendars: nil  // ← This is intentional
)
```

Passing `nil` tells EventKit to fetch from **ALL** available calendars. This is:
- More efficient than manually iterating
- Automatically includes new calendars
- Respects user's calendar visibility settings

### Calendar Types
- **Type 0**: Local (on-device)
- **Type 1**: CalDAV (iCloud, Google, etc.)
- **Type 2**: Exchange (Microsoft)
- **Type 3**: Subscription (read-only webcal)
- **Type 4**: Birthday (auto-generated)

## Troubleshooting

### "No calendars found"
1. Open Settings → Calendar → Accounts
2. Ensure at least one account is enabled
3. Check that Calendar sync is enabled for that account
4. Open Calendar app to verify calendars exist

### Events not showing from specific calendar
1. Tap calendar button in app
2. Verify the calendar appears in the list
3. Check console logs for calendar detection
4. Ensure events are in the future
5. Check calendar visibility in Calendar app

### Google Calendar not syncing
1. Settings → Calendar → Accounts → Google
2. Toggle Calendar sync off and on
3. Wait a few moments for sync
4. Reopen the app

## Future Enhancements (Optional)

Potential additions if needed:
- [ ] Filter specific calendars (user preference)
- [ ] Hide certain calendar types (e.g., birthdays)
- [ ] Show calendar name in event card
- [ ] Multi-calendar color coding
- [ ] Calendar selection picker

## Summary

✅ App fetches from ALL connected calendars
✅ Supports iCloud, Google, Exchange, CalDAV, Local
✅ Debug logging for verification
✅ Calendar list view for transparency
✅ Automatic detection of new calendars
✅ Full access permissions requested

The app now ensures complete access to all calendars connected to the user's iPhone!
