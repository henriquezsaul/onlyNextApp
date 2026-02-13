import SwiftUI

struct PermissionView: View {
    @ObservedObject var permissionManager: PermissionManager
    let onRequestCalendar: () async -> Void
    let onRequestLocation: () -> Void

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            // App title
            VStack(spacing: 16) {
                Text("Only Next")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.black)

                Text("Your minimal calendar")
                    .font(.title3)
                    .foregroundColor(.black.opacity(0.6))
            }

            Spacer()

            // Permission explanations
            VStack(spacing: 32) {
                PermissionRow(
                    icon: "calendar",
                    title: "Calendar Access",
                    description: "To show your next event",
                    status: permissionManager.calendarStatusMessage,
                    isGranted: permissionManager.calendarStatus == .authorized ||
                              permissionManager.calendarStatus == .fullAccess,
                    action: {
                        Task {
                            await onRequestCalendar()
                        }
                    }
                )

                PermissionRow(
                    icon: "location.fill",
                    title: "Location Access",
                    description: "To expand details when you arrive",
                    status: permissionManager.locationStatusMessage,
                    isGranted: permissionManager.locationStatus == .authorizedWhenInUse ||
                              permissionManager.locationStatus == .authorizedAlways,
                    action: onRequestLocation
                )
            }
            .padding(.horizontal, 32)

            Spacer()

            // Settings link if denied
            if permissionManager.calendarStatus == .denied ||
               permissionManager.locationStatus == .denied {
                Button(action: {
                    permissionManager.openSettings()
                }) {
                    Text("Open Settings")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.black)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 32)
            }

            Spacer()
        }
        .background(Color.white)
    }
}

struct PermissionRow: View {
    let icon: String
    let title: String
    let description: String
    let status: String
    let isGranted: Bool
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.black)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.black)

                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.black.opacity(0.6))
                }

                Spacer()

                if isGranted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.black)
                        .font(.title3)
                } else {
                    Button(action: action) {
                        Text("Allow")
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.black)
                            .cornerRadius(8)
                    }
                }
            }

            if !isGranted && status != "Not requested" {
                Text("Status: \(status)")
                    .font(.caption)
                    .foregroundColor(.black.opacity(0.4))
                    .padding(.leading, 48)
            }
        }
    }
}
