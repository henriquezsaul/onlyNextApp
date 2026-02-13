import SwiftUI

struct EventCardView: View {
    let event: CalendarEvent
    let hasArrived: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                Spacer()
                    .frame(height: 40)

                // Countdown
                VStack(alignment: .leading, spacing: 8) {
                    Text(TimeFormatter.formatCountdown(event: event))
                        .font(.title2.bold())
                        .foregroundColor(.black.opacity(0.6))
                }

                // Event title
                Text(event.title)
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.black)
                    .fixedSize(horizontal: false, vertical: true)

                // Time range
                VStack(alignment: .leading, spacing: 8) {
                    Text(TimeFormatter.formatFullTimeRange(start: event.startDate, end: event.endDate))
                        .font(.title.bold())
                        .foregroundColor(.black)
                }

                // Location
                if let location = event.location, !location.isEmpty {
                    HStack(spacing: 12) {
                        Image(systemName: "location.fill")
                            .font(.title3)
                            .foregroundColor(.black.opacity(0.6))

                        Text(location)
                            .font(.title3)
                            .foregroundColor(.black.opacity(0.8))
                    }
                }

                // Notes (shown when arrived)
                if hasArrived, let notes = event.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Divider()
                            .background(Color.black.opacity(0.2))
                            .padding(.vertical, 8)

                        Text("Notes")
                            .font(.headline)
                            .foregroundColor(.black.opacity(0.6))

                        Text(notes)
                            .font(.body)
                            .foregroundColor(.black)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .animation(.easeInOut(duration: 0.3), value: hasArrived)
                }

                // Arrival indicator
                if hasArrived {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.black)
                        Text("You've arrived")
                            .font(.subheadline.bold())
                            .foregroundColor(.black)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.05))
                    .cornerRadius(20)
                    .transition(.scale.combined(with: .opacity))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: hasArrived)
                }

                Spacer()
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.white)
    }
}

#Preview {
    let event = CalendarEvent(
        title: "Team Meeting",
        startDate: Date().addingTimeInterval(3600),
        endDate: Date().addingTimeInterval(5400),
        location: "Conference Room B",
        notes: "Discuss Q1 goals and review project timelines. Please bring your laptops."
    )

    return EventCardView(event: event, hasArrived: false)
}

#Preview("With Arrival") {
    let event = CalendarEvent(
        title: "Team Meeting",
        startDate: Date().addingTimeInterval(3600),
        endDate: Date().addingTimeInterval(5400),
        location: "Conference Room B",
        notes: "Discuss Q1 goals and review project timelines. Please bring your laptops."
    )

    return EventCardView(event: event, hasArrived: true)
}
