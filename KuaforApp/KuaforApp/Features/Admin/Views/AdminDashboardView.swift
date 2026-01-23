import SwiftUI
import FirebaseAuth

// MARK: - Admin Dashboard View
struct AdminDashboardView: View {
    @StateObject private var viewModel = AdminDashboardViewModel()
    @StateObject private var branchesViewModel = AdminBranchesViewModel() // For "My Salon" edit
    @State private var selectedDate = Date()
    @State private var showingMyBranch = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Stats Cards
                        statsSection
                        
                        // Today's Schedule
                        todayScheduleSection
                        
                        // Quick Actions
                        quickActionsSection
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Yönetim Paneli")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await viewModel.loadDashboardData()
            }
        }
        .sheet(isPresented: $showingMyBranch) {
            if let branch = viewModel.myBranch {
                AddEditBranchView(viewModel: branchesViewModel, existingBranch: branch)
            }
        }
        .task {
            await viewModel.loadDashboardData()
        }
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                icon: "calendar.badge.clock",
                title: "Bugünkü Randevular",
                value: "\(viewModel.todayAppointmentsCount)",
                color: .appGold
            )
            
            StatCard(
                icon: "clock",
                title: "Bekleyen",
                value: "\(viewModel.pendingAppointmentsCount)",
                color: .orange
            )
            
            StatCard(
                icon: "person.2",
                title: "Toplam Müşteri",
                value: "\(viewModel.totalCustomersCount)",
                color: .blue
            )
            
            StatCard(
                icon: "bubble.left.and.bubble.right",
                title: "Okunmamış Mesaj",
                value: "\(viewModel.unreadMessagesCount)",
                color: .green
            )
        }
    }
    
    // MARK: - Today's Schedule Section
    private var todayScheduleSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Bugünkü Program")
                    .font(.appHeadline(18))
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                NavigationLink(destination: AdminAppointmentsView()) {
                    Text("Tümü")
                        .font(.appCaption())
                        .foregroundColor(.appGold)
                }
            }
            
            if viewModel.todayAppointments.isEmpty {
                Text("Bugün için randevu yok")
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
            } else {
                ForEach(viewModel.todayAppointments.prefix(5)) { appointment in
                    NavigationLink(destination: AdminAppointmentDetailView(appointment: appointment)) {
                        AdminAppointmentCard(appointment: appointment)
                    }
                }
            }
        }
    }
    
    // MARK: - Quick Actions Section
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Hızlı İşlemler")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                NavigationLink(destination: AdminAppointmentsView(branchId: viewModel.currentUser?.branchId)) {
                    QuickActionButton(icon: "calendar", title: "Randevular")
                }
                
                if viewModel.isSalonOwner {
                    // Salon Owner Specific Actions
                    Button(action: { showingMyBranch = true }) {
                        QuickActionButton(icon: "mappin.circle", title: "Şubem")
                    }
                    
                    NavigationLink(destination: AdminTeamView(branchId: viewModel.currentUser?.branchId)) {
                        QuickActionButton(icon: "scissors", title: "Ekip Yönetimi")
                    }
                    
                    NavigationLink(destination: AdminServicesView(branchId: viewModel.currentUser?.branchId)) {
                        QuickActionButton(icon: "list.bullet", title: "Hizmetler")
                    }
                    
                    NavigationLink(destination: AdminGalleryView(branchId: viewModel.currentUser?.branchId)) {
                        QuickActionButton(icon: "photo.stack", title: "Galeri")
                    }
                    
                    NavigationLink(destination: AdminAnnouncementsView(branchId: viewModel.currentUser?.branchId)) {
                        QuickActionButton(icon: "megaphone", title: "Duyurular")
                    }

                } else {
                    // Global Admin Actions
                    NavigationLink(destination: AdminCustomersView()) {
                        QuickActionButton(icon: "person.2", title: "Müşteriler")
                    }
                    
                    NavigationLink(destination: AdminChatListView()) {
                        QuickActionButton(icon: "bubble.left.and.bubble.right", title: "Mesajlar")
                    }
                    
                    NavigationLink(destination: AdminTeamView()) {
                        QuickActionButton(icon: "scissors", title: "Ekip Yönetimi")
                    }
                    
                    NavigationLink(destination: AdminBranchesView()) {
                        QuickActionButton(icon: "mappin.circle", title: "Şube Yönetimi")
                    }
                    
                    NavigationLink(destination: AdminServicesView()) {
                        QuickActionButton(icon: "list.bullet", title: "Hizmetler")
                    }
                    
                    NavigationLink(destination: AdminGalleryView()) {
                        QuickActionButton(icon: "photo.stack", title: "Galeri")
                    }
                    
                    NavigationLink(destination: AdminAnnouncementsView()) {
                        QuickActionButton(icon: "megaphone", title: "Duyurular")
                    }
                    
                    Button(action: {
                        try? AuthService.shared.signOut()
                    }) {
                        QuickActionButton(icon: "rectangle.portrait.and.arrow.right", title: "Çıkış Yap")
                    }
                }
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                
                Spacer()
            }
            
            Text(value)
                .font(.appTitle(28))
                .foregroundColor(.appTextPrimary)
            
            Text(title)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let icon: String
    let title: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.appGold)
            
            Text(title)
                .font(.appCaption())
                .foregroundColor(.appTextPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

// MARK: - Admin Appointment Card
struct AdminAppointmentCard: View {
    let appointment: Appointment
    
    var body: some View {
        HStack(spacing: 12) {
            // Time
            VStack(spacing: 4) {
                Text(Formatters.timeFormatter.string(from: appointment.dateTime))
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appGold)
                
                Text(Formatters.formatDuration(appointment.totalDurationMinutes))
                    .font(.system(size: 10))
                    .foregroundColor(.appTextTertiary)
            }
            .frame(width: 60)
            
            // Divider
            Rectangle()
                .fill(Color.appGold)
                .frame(width: 2)
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(appointment.customerName)
                    .font(.appBody(14))
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Text(appointment.servicesDescription)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Status
            StatusBadge(status: appointment.status)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

// MARK: - Admin Dashboard ViewModel
@MainActor
class AdminDashboardViewModel: ObservableObject {
    @Published var todayAppointments: [Appointment] = []
    @Published var todayAppointmentsCount = 0
    @Published var pendingAppointmentsCount = 0
    @Published var totalCustomersCount = 0
    @Published var unreadMessagesCount = 0
    @Published var isLoading = false
    @Published var currentUser: User?
    @Published var myBranch: Branch?
    
    var isSalonOwner: Bool {
        currentUser?.isAdmin == true && currentUser?.branchId != nil
    }
    
    private let firestoreService: FirestoreServiceProtocol
    
    init(firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.firestoreService = firestoreService
    }
    
    func loadDashboardData() async {
        isLoading = true
        
        // Load current user
        if let uid = FirebaseAuth.Auth.auth().currentUser?.uid {
             currentUser = try? await firestoreService.fetchUser(uid)
        }
        
        // If Salon Owner, load specific branch
        if let branchId = currentUser?.branchId {
            branchIdFilter = branchId
            myBranch = try? await firestoreService.fetchBranch(id: branchId)
        }
        
        // Load today's appointments
        do {
            if let branchId = branchIdFilter {
                todayAppointments = try await firestoreService.fetchAppointments(forBranch: branchId, date: Date())
            } else {
                todayAppointments = try await firestoreService.fetchAllAppointments(forDate: Date())
            }
            todayAppointmentsCount = todayAppointments.count
            pendingAppointmentsCount = todayAppointments.filter { $0.status == .pending }.count
        } catch {
            print("Error loading appointments: \(error)")
        }
        
        // Load customer count (Global only)
        if branchIdFilter == nil {
            do {
                let customers = try await firestoreService.fetchAllCustomers(limit: 1000)
                totalCustomersCount = customers.count
            } catch {
                print("Error loading customers: \(error)")
            }
        }
        
        isLoading = false
    }
    
    private var branchIdFilter: String?
}

// MARK: - Preview
#Preview {
    AdminDashboardView()
}

