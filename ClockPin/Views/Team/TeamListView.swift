import SwiftUI
import SwiftData

struct TeamListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Employee.name) private var employees: [Employee]
    @Query private var companies: [Company]

    @State private var showAddEmployee: Bool = false
    @State private var subscriptionManager = SubscriptionManager()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.cpBackground.ignoresSafeArea()

                List {
                    ForEach(employees) { employee in
                        EmployeeRow(employee: employee)
                    }
                    .onDelete(perform: deleteEmployee)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Team")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddEmployee = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                    }
                    .disabled(!canAddEmployee)
                }
            }
            .sheet(isPresented: $showAddEmployee) {
                AddEmployeeView()
            }
            .overlay {
                if employees.isEmpty {
                    ContentUnavailableView(
                        "No Team Members",
                        systemImage: "person.2",
                        description: Text("Add your first team member to get started")
                    )
                }
            }
        }
    }

    private var canAddEmployee: Bool {
        let activeCount = employees.filter(\.isActive).count
        return activeCount < subscriptionManager.maxEmployees
    }

    private func deleteEmployee(at offsets: IndexSet) {
        for index in offsets {
            let employee = employees[index]
            employee.isActive = false
        }
    }
}

struct EmployeeRow: View {
    let employee: Employee

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(employee.role == "manager" ? Color.cpBlue : Color.cpGreen)
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: employee.role == "manager" ? "person.fill.badge.key" : "person.fill")
                        .foregroundStyle(.white)
                        .font(.callout)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(employee.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.cpTextPrimary)
                Text(employee.role.capitalized)
                    .font(.caption)
                    .foregroundStyle(Color.cpTextSecondary)
            }

            Spacer()

            if !employee.isActive {
                Text("Inactive")
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.cpRed.opacity(0.2))
                    .foregroundStyle(Color.cpRed)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}
