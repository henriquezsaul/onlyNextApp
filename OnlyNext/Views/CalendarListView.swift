import SwiftUI
import EventKit

struct CalendarListView: View {
    let calendars: [EKCalendar]
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if calendars.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()

                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: 60))
                            .foregroundColor(.black.opacity(0.3))

                        Text("No Calendars Found")
                            .font(.title2.bold())
                            .foregroundColor(.black)

                        Text("Make sure you have calendars set up in the Calendar app")
                            .font(.body)
                            .foregroundColor(.black.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)

                        Spacer()
                    }
                } else {
                    List {
                        Section {
                            ForEach(calendars, id: \.calendarIdentifier) { calendar in
                                CalendarRow(calendar: calendar)
                            }
                        } header: {
                            HStack {
                                Text("Connected Calendars")
                                Spacer()
                                Text("\(calendars.count)")
                                    .foregroundColor(.black.opacity(0.6))
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Calendars")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.black)
                }
            }
        }
    }
}

struct CalendarRow: View {
    let calendar: EKCalendar

    var body: some View {
        HStack(spacing: 16) {
            // Calendar color indicator
            Circle()
                .fill(Color(cgColor: calendar.cgColor))
                .frame(width: 12, height: 12)

            VStack(alignment: .leading, spacing: 4) {
                Text(calendar.title)
                    .font(.body)
                    .foregroundColor(.black)

                HStack(spacing: 8) {
                    Text(calendar.source.title)
                        .font(.caption)
                        .foregroundColor(.black.opacity(0.5))

                    Text("•")
                        .font(.caption)
                        .foregroundColor(.black.opacity(0.3))

                    Text(calendarTypeString)
                        .font(.caption)
                        .foregroundColor(.black.opacity(0.5))
                }
            }

            Spacer()

            if calendar.allowsContentModifications {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.black.opacity(0.2))
                    .font(.caption)
            }
        }
        .padding(.vertical, 4)
    }

    private var calendarTypeString: String {
        switch calendar.type {
        case .local:
            return "Local"
        case .calDAV:
            return "CalDAV"
        case .exchange:
            return "Exchange"
        case .subscription:
            return "Subscription"
        case .birthday:
            return "Birthday"
        @unknown default:
            return "Other"
        }
    }
}

#Preview {
    CalendarListView(calendars: [])
}
