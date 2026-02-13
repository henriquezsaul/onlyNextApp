import Foundation

struct TimeFormatter {

    // Format time range (e.g., "2:00 PM - 3:30 PM")
    static func formatTimeRange(start: Date, end: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none

        let startTime = formatter.string(from: start)
        let endTime = formatter.string(from: end)

        return "\(startTime) - \(endTime)"
    }

    // Format date and time range for multi-day or same-day events
    static func formatFullTimeRange(start: Date, end: Date) -> String {
        let calendar = Calendar.current
        let isSameDay = calendar.isDate(start, inSameDayAs: end)

        if isSameDay {
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .none

            let dateString = dateFormatter.string(from: start)
            let timeRange = formatTimeRange(start: start, end: end)

            return "\(dateString)\n\(timeRange)"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .short

            return "\(formatter.string(from: start)) -\n\(formatter.string(from: end))"
        }
    }

    // Format countdown (e.g., "Starts in 45 minutes", "In progress")
    static func formatCountdown(event: CalendarEvent) -> String {
        if event.hasEnded {
            return "Ended"
        }

        if event.isHappening {
            return "In progress"
        }

        let timeUntil = event.timeUntilStart

        if timeUntil < 60 {
            return "Starting now"
        } else if timeUntil < 3600 {
            let minutes = Int(timeUntil / 60)
            return "Starts in \(minutes) minute\(minutes == 1 ? "" : "s")"
        } else if timeUntil < 86400 {
            let hours = Int(timeUntil / 3600)
            let minutes = Int((timeUntil.truncatingRemainder(dividingBy: 3600)) / 60)

            if minutes == 0 {
                return "Starts in \(hours) hour\(hours == 1 ? "" : "s")"
            }
            return "Starts in \(hours)h \(minutes)m"
        } else {
            let days = Int(timeUntil / 86400)
            return "In \(days) day\(days == 1 ? "" : "s")"
        }
    }

    // Format relative time until event
    static func formatRelativeTime(until date: Date) -> String {
        let timeInterval = date.timeIntervalSince(Date())

        if timeInterval < 0 {
            return "Now"
        } else if timeInterval < 60 {
            return "Less than a minute"
        } else if timeInterval < 3600 {
            let minutes = Int(timeInterval / 60)
            return "\(minutes) minute\(minutes == 1 ? "" : "s")"
        } else if timeInterval < 86400 {
            let hours = Int(timeInterval / 3600)
            return "\(hours) hour\(hours == 1 ? "" : "s")"
        } else {
            let days = Int(timeInterval / 86400)
            return "\(days) day\(days == 1 ? "" : "s")"
        }
    }
}
