import SwiftUI

// MARK: - Admin Customers View
struct AdminCustomersView: View {
    @StateObject private var viewModel: AdminCustomersViewModel
    @State private var searchText: String = ""

    init(branchId: String? = nil) {
        _viewModel = StateObject(wrappedValue: AdminCustomersViewModel(branchId: branchId))
    }
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Search bar
                searchBar
                
                // Customers list
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                        .tint(.appGold)
                    Spacer()
                } else if filteredCustomers.isEmpty {
                    emptyStateView
                } else {
                    customersList
                }
            }
        }
        .navigationTitle("Müşteriler")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadCustomers()
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.appTextTertiary)
            
            TextField("İsim veya telefon ara...", text: $searchText)
                .font(.appBody(14))
                .foregroundColor(.appTextPrimary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.appSurface)
        .cornerRadius(12)
        .padding(16)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "person.2")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text(searchText.isEmpty ? "Henüz müşteri yok" : "Sonuç bulunamadı")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Spacer()
        }
    }
    
    // MARK: - Customers List
    private var customersList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredCustomers) { customer in
                    NavigationLink(destination: AdminCustomerDetailView(customer: customer)) {
                        CustomerCard(customer: customer)
                    }
                }
            }
            .padding(16)
        }
    }
    
    private var filteredCustomers: [User] {
        if searchText.isEmpty {
            return viewModel.customers
        }
        
        let query = searchText.lowercased()
        return viewModel.customers.filter { customer in
            customer.name.lowercased().contains(query) ||
            customer.phone.contains(query)
        }
    }
}

// MARK: - Customer Card
struct CustomerCard: View {
    let customer: User
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(Color.appGold.opacity(0.2))
                
                Text(String(customer.displayName.prefix(1)).uppercased())
                    .font(.appHeadline())
                    .foregroundColor(.appGold)
            }
            .frame(width: 50, height: 50)
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(customer.displayName)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Text(customer.phone.formattedPhoneNumber)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.appTextTertiary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

// MARK: - Admin Customer Detail View
struct AdminCustomerDetailView: View {
    let customer: User
    @StateObject private var viewModel: AdminCustomerDetailViewModel
    
    init(customer: User) {
        self.customer = customer
        _viewModel = StateObject(wrappedValue: AdminCustomerDetailViewModel(customerId: customer.id ?? ""))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Profile header
                profileHeader
                
                // Contact actions
                contactActions
                
                // Appointments history
                appointmentsSection
            }
            .padding(16)
        }
        .background(Color.appBackground)
        .navigationTitle(customer.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadCustomerAppointments()
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(Color.appGold.opacity(0.2))
                
                Text(String(customer.displayName.prefix(1)).uppercased())
                    .font(.appTitle(36))
                    .foregroundColor(.appGold)
            }
            .frame(width: 80, height: 80)
            
            VStack(spacing: 4) {
                Text(customer.displayName)
                    .font(.appHeadline())
                    .foregroundColor(.appTextPrimary)
                
                Text(customer.phone.formattedPhoneNumber)
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
            }
            
            Text("Üye: \(Formatters.dateFormatter.string(from: customer.createdAt))")
                .font(.appCaption())
                .foregroundColor(.appTextTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Contact Actions
    private var contactActions: some View {
        HStack(spacing: 12) {
            Button(action: callCustomer) {
                VStack(spacing: 8) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 24))
                    Text("Ara")
                        .font(.appCaption())
                }
                .foregroundColor(.appGold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.appSurface)
                .cornerRadius(12)
            }
            
            NavigationLink(destination: ChatView(conversationId: customer.id ?? "", isAdmin: true)) {
                VStack(spacing: 8) {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 24))
                    Text("Mesaj")
                        .font(.appCaption())
                }
                .foregroundColor(.appGold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.appSurface)
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Appointments Section
    private var appointmentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Randevu Geçmişi")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if viewModel.appointments.isEmpty {
                Text("Henüz randevu yok")
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ForEach(viewModel.appointments) { appointment in
                    NavigationLink(destination: AdminAppointmentDetailView(appointment: appointment)) {
                        MiniAppointmentCard(appointment: appointment)
                    }
                }
            }
        }
    }
    
    private func callCustomer() {
        let phone = customer.phone.replacingOccurrences(of: " ", with: "")
        if let url = URL(string: "tel://\(phone)") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Mini Appointment Card
struct MiniAppointmentCard: View {
    let appointment: Appointment
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(appointment.formattedDateTime)
                    .font(.appBody(14))
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Text(appointment.servicesDescription)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            StatusBadge(status: appointment.status)
        }
        .padding(12)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

@MainActor
class AdminCustomersViewModel: ObservableObject {
    @Published var customers: [User] = []
    @Published var isLoading = false
    
    private let firestoreService = FirestoreService.shared
    let branchId: String?
    
    init(branchId: String? = nil) {
        self.branchId = branchId
    }
    
    func loadCustomers() async {
        isLoading = true
        
        do {
            if let branchId = branchId {
                customers = try await firestoreService.fetchCustomers(forBranch: branchId)
            } else {
                customers = try await firestoreService.fetchAllCustomers(limit: 100)
            }
        } catch {
            print("Error loading customers: \(error)")
        }
        
        isLoading = false
    }
}

@MainActor
class AdminCustomerDetailViewModel: ObservableObject {
    let customerId: String
    @Published var appointments: [Appointment] = []
    @Published var isLoading = false
    
    private let firestoreService: FirestoreServiceProtocol
    
    init(customerId: String, firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.customerId = customerId
        self.firestoreService = firestoreService
    }
    
    func loadCustomerAppointments() async {
        guard !customerId.isEmpty else { return }
        
        isLoading = true
        
        do {
            // Fetch appointments for this specific customer
            appointments = try await firestoreService.fetchAppointments(forCustomer: customerId)
        } catch {
            print("Error loading appointments: \(error)")
        }
        
        isLoading = false
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        AdminCustomersView()
    }
}

