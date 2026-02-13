import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack {
            Spacer()

            Text("You're clear.")
                .font(.system(size: 56, weight: .bold))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}

#Preview {
    EmptyStateView()
}
