import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var companies: [Company]

    @State private var companyName: String = ""
    @State private var managerName: String = ""
    @State private var currentStep: Int = 0
    @State private var isCompleted: Bool = false

    var body: some View {
        ZStack {
            Color.cpBackground.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                Image(systemName: currentStepIcon)
                    .font(.system(size: 80))
                    .foregroundStyle(Color.cpBlue)

                VStack(spacing: 8) {
                    Text(currentStepTitle)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.cpTextPrimary)
                    Text(currentStepSubtitle)
                        .font(.body)
                        .foregroundStyle(Color.cpTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 32)

                if currentStep == 1 {
                    VStack(spacing: 16) {
                        TextField("Company Name", text: $companyName)
                            .textFieldStyle(.roundedBorder)
                        TextField("Your Name", text: $managerName)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal, 32)
                }

                Spacer()

                HStack(spacing: 12) {
                    if currentStep > 0 {
                        Button("Back") {
                            withAnimation { currentStep -= 1 }
                        }
                        .foregroundStyle(Color.cpTextSecondary)
                    }

                    Button {
                        if currentStep < 2 {
                            withAnimation { currentStep += 1 }
                        } else {
                            completeOnboarding()
                        }
                    } label: {
                        Text(currentStep == 2 ? "Get Started" : "Next")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(canProceed ? Color.cpBlue : Color.gray)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(!canProceed)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
            }
        }
    }

    private var currentStepIcon: String {
        switch currentStep {
        case 0: return "clock.badge.checkmark.fill"
        case 1: return "building.2.fill"
        case 2: return "checkmark.circle.fill"
        default: return "clock.badge.checkmark.fill"
        }
    }

    private var currentStepTitle: String {
        switch currentStep {
        case 0: return "Welcome to ClockPin"
        case 1: return "Set Up Your Team"
        case 2: return "You're All Set!"
        default: return ""
        }
    }

    private var currentStepSubtitle: String {
        switch currentStep {
        case 0: return "GPS-powered time tracking with Face ID verification. No more buddy punching."
        case 1: return "Enter your company details to get started."
        case 2: return "Start clocking in your team with GPS verification and Face ID."
        default: return ""
        }
    }

    private var canProceed: Bool {
        switch currentStep {
        case 0: return true
        case 1: return !companyName.isEmpty && !managerName.isEmpty
        case 2: return true
        default: return false
        }
    }

    private func completeOnboarding() {
        let company = Company(name: companyName)
        let manager = Employee(name: managerName, role: "manager")
        manager.company = company
        modelContext.insert(company)
        modelContext.insert(manager)
        isCompleted = true
    }
}
