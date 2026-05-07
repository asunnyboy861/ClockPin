import SwiftUI
import SwiftData

struct AddEmployeeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var companies: [Company]

    @State private var name: String = ""
    @State private var role: String = "employee"
    @State private var email: String = ""
    @State private var phone: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Employee Details") {
                    TextField("Name", text: $name)
                    Picker("Role", selection: $role) {
                        Text("Employee").tag("employee")
                        Text("Manager").tag("manager")
                    }
                    TextField("Email", text: $email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                }
            }
            .navigationTitle("Add Employee")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addEmployee()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func addEmployee() {
        let employee = Employee(name: name, role: role, email: email, phone: phone)
        if let company = companies.first {
            employee.company = company
        }
        modelContext.insert(employee)
        dismiss()
    }
}
