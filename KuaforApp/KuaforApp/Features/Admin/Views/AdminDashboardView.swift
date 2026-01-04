import SwiftUI

// MARK: - Admin Dashboard View
struct AdminDashboardView: View {
    @StateObject private var viewModel = AdminDashboardViewModel()
    @State private var selectedDate = Date()
    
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
                NavigationLink(destination: AdminAppointmentsView()) {
                    QuickActionButton(icon: "calendar", title: "Randevular")
                }
                
                NavigationLink(destination: AdminCustomersView()) {
                    QuickActionButton(icon: "person.2", title: "Müşteriler")
                }
                
                NavigationLink(destination: AdminChatListView()) {
                    QuickActionButton(icon: "bubble.left.and.bubble.right", title: "Mesajlar")
                }
                
                NavigationLink(destination: AdminContentView()) {
                    QuickActionButton(icon: "doc.text", title: "İçerik Yönetimi")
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
    
    private let firestoreService = FirestoreService.shared
    
    func loadDashboardData() async {
        isLoading = true
        
        // Load today's appointments
        do {
            todayAppointments = try await firestoreService.fetchAllAppointments(forDate: Date())
            todayAppointmentsCount = todayAppointments.count
            pendingAppointmentsCount = todayAppointments.filter { $0.status == .pending }.count
        } catch {
            print("Error loading appointments: \(error)")
        }
        
        // Load customer count
        do {
            let customers = try await firestoreService.fetchAllCustomers(limit: 1000)
            totalCustomersCount = customers.count
        } catch {
            print("Error loading customers: \(error)")
        }
        
        isLoading = false
    }
}

// MARK: - Preview
#Preview {
    AdminDashboardView()
}

