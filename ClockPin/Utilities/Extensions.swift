import SwiftUI

extension View {
    func cardStyle() -> some View {
        self
            .padding(16)
            .background(Color.cpCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

extension Date {
    var shortTimeString: String {
        formatted(date: .omitted, time: .shortened)
    }

    var mediumDateString: String {
        formatted(date: .abbreviated, time: .omitted)
    }

    var fullDateString: String {
        formatted(date: .long, time: .omitted)
    }
}
