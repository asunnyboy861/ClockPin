import SwiftUI

struct ContactSupportView: View {
    @State private var email: String = ""
    @State private var message: String = ""
    @State private var feedbackService = FeedbackService()
    @State private var showSuccess: Bool = false

    var body: some View {
        ZStack {
            Color.cpBackground.ignoresSafeArea()

            VStack(spacing: 20) {
                Text("We'd love to hear from you!")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.cpTextPrimary)

                VStack(spacing: 12) {
                    TextField("Your email", text: $email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .textFieldStyle(.roundedBorder)

                    TextField("How can we help?", text: $message, axis: .vertical)
                        .lineLimit(5...10)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal)

                Button {
                    Task {
                        let success = await feedbackService.submitFeedback(
                            appName: "ClockPin",
                            email: email,
                            message: message
                        )
                        if success {
                            showSuccess = true
                            email = ""
                            message = ""
                        }
                    }
                } label: {
                    if feedbackService.isSending {
                        ProgressView()
                            .progressViewStyle(.circular)
                    } else {
                        Text("Send Message")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(email.isEmpty || message.isEmpty ? Color.gray : Color.cpBlue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
                .disabled(email.isEmpty || message.isEmpty || feedbackService.isSending)

                if let error = feedbackService.sendError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(Color.cpRed)
                        .padding(.horizontal)
                }

                Spacer()

                Link("Or email us at \(AppConstants.contactEmail)", destination: URL(string: "mailto:\(AppConstants.contactEmail)")!)
                    .font(.caption)
                    .foregroundStyle(Color.cpBlue)
                    .padding(.bottom)
            }
            .padding(.top, 32)
        }
        .navigationTitle("Contact Support")
        .alert("Message Sent!", isPresented: $showSuccess) {
            Button("OK") {}
        } message: {
            Text("We'll get back to you as soon as possible.")
        }
    }
}
