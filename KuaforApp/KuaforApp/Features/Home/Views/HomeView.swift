import SwiftUI

// MARK: - Home View
struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with logo
                    headerSection
                    
                    // Quick Actions Grid
                    quickActionsGrid
                    
                    // Featured Content
                    if !viewModel.featuredContent.isEmpty {
                        featuredSection
                    }
                    
                    // Announcements
                    if !viewModel.announcements.isEmpty {
                        announcementsSection
                    }
                    
                    // Upcoming Appointment (if logged in)
                    if authViewModel.isAuthenticated, let appointment = viewModel.upcomingAppointment {
                        upcomingAppointmentSection(appointment)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(Color.appBackground)
            .refreshable {
                await viewModel.loadData()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(SalonConfig.salonName)
                        .font(.appTitle(20))
                        .foregroundColor(.appGold)
                        .tracking(4)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !authViewModel.isAuthenticated {
                        Button("Giriş") {
                            authViewModel.showLoginSheet()
                        }
                        .foregroundColor(.appGold)
                    }
                }
            }
        }
        .task {
            await viewModel.loadData()
            if authViewModel.isAuthenticated {
                await viewModel.loadUpcomingAppointment(userId: authViewModel.currentUser?.id)
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Welcome message
            if let user = authViewModel.currentUser {
                Text("Hoş geldin, \(user.displayName)")
                    .font(.appHeadline())
                    .foregroundColor(.appTextPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // Search bar placeholder
            NavigationLink(destination: SearchView()) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.appTextTertiary)
                    
                    Text("Hizmet veya şube ara...")
                        .font(.appBody(14))
                        .foregroundColor(.appTextTertiary)
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.appSurface)
                .cornerRadius(12)
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Quick Actions Grid
    private var quickActionsGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Hızlı Erişim")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                QuickActionCard(
                    icon: "calendar.badge.plus",
                    title: "Randevu Al",
                    destination: AnyView(BookingView()),
                    requiresAuth: true
                )
                
                QuickActionCard(
                    icon: "person.2.fill",
                    title: "Ekibimiz",
                    destination: AnyView(TeamView())
                )
                
                QuickActionCard(
                    icon: "scissors",
                    title: "Hizmetler",
                    destination: AnyView(ServicesView())
                )
                
                QuickActionCard(
                    icon: "mappin.circle.fill",
                    title: "Şubeler",
                    destination: AnyView(BranchesView())
                )
                
                QuickActionCard(
                    icon: "photo.on.rectangle.angled",
                    title: "Galeri",
                    destination: AnyView(GalleryView())
                )
            }
        }
    }
    
    // MARK: - Featured Section
    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Öne Çıkanlar")
                    .font(.appHeadline(18))
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                NavigationLink(destination: GalleryView()) {
                    Text("Tümü")
                        .font(.appCaption())
                        .foregroundColor(.appGold)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.featuredContent) { style in
                        FeaturedCard(hairStyle: style)
                    }
                }
            }
        }
    }
    
    // MARK: - Announcements Section
    private var announcementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(viewModel.announcements) { announcement in
                AnnouncementBanner(announcement: announcement)
            }
        }
    }
    
    // MARK: - Upcoming Appointment Section
    private func upcomingAppointmentSection(_ appointment: Appointment) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Yaklaşan Randevu")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            NavigationLink(destination: AppointmentDetailView(appointment: appointment)) {
                AppointmentCard(appointment: appointment)
            }
        }
    }
}

// MARK: - Quick Action Card
struct QuickActionCard: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    let icon: String
    let title: String
    let destination: AnyView
    var requiresAuth: Bool = false
    
    var body: some View {
        Group {
            if requiresAuth && !authViewModel.isAuthenticated {
                Button(action: {
                    authViewModel.showLoginSheet {
                        // Navigation will happen after login
                    }
                }) {
                    cardContent
                }
            } else {
                NavigationLink(destination: destination) {
                    cardContent
                }
            }
        }
    }
    
    private var cardContent: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(.appGold)
            
            Text(title)
                .font(.appCaption())
                .foregroundColor(.appTextPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Featured Card
struct FeaturedCard: View {
    let hairStyle: HairStyle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Image placeholder
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appSurfaceSecondary)
                .frame(width: 160, height: 200)
                .overlay(
                    AsyncImage(url: URL(string: hairStyle.imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(.appTextTertiary)
                    }
                )
                .clipped()
                .cornerRadius(12)
            
            Text(hairStyle.name)
                .font(.appCaption())
                .foregroundColor(.appTextPrimary)
                .lineLimit(1)
            
            Text(hairStyle.category)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
        .frame(width: 160)
    }
}

// MARK: - Announcement Banner
struct AnnouncementBanner: View {
    let announcement: Announcement
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "megaphone.fill")
                .font(.system(size: 24))
                .foregroundColor(.appGold)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(announcement.title)
                    .font(.appBody(14))
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Text(announcement.message)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.appTextTertiary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.appGold.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Appointment Card
struct AppointmentCard: View {
    let appointment: Appointment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(appointment.formattedDate)
                        .font(.appHeadline(16))
                        .foregroundColor(.appTextPrimary)
                    
                    Text(appointment.formattedTimeRange)
                        .font(.appBody(14))
                        .foregroundColor(.appGold)
                }
                
                Spacer()
                
                StatusBadge(status: appointment.status)
            }
            
            Divider()
                .background(Color.appTextTertiary)
            
            HStack {
                Image(systemName: "mappin.circle")
                    .foregroundColor(.appGold)
                
                Text(appointment.branchName)
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
            }
            
            HStack {
                Image(systemName: "scissors")
                    .foregroundColor(.appGold)
                
                Text(appointment.servicesDescription)
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(1)
            }
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Status Badge
struct StatusBadge: View {
    let status: AppConstants.AppointmentStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.appCaption())
            .foregroundColor(status == .confirmed ? .black : .white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(status.color)
            .cornerRadius(20)
    }
}

// MARK: - Home ViewModel
@MainActor
class HomeViewModel: ObservableObject {
    @Published var featuredContent: [HairStyle] = []
    @Published var announcements: [Announcement] = []
    @Published var upcomingAppointment: Appointment?
    @Published var isLoading = false
    
    private let firestoreService = FirestoreService.shared
    
    func loadData() async {
        isLoading = true
        
        async let featuredTask = firestoreService.fetchFeaturedHairStyles()
        async let announcementsTask = firestoreService.fetchActiveAnnouncements()
        
        do {
            featuredContent = try await featuredTask
            announcements = try await announcementsTask
        } catch {
            print("Error loading home data: \(error)")
        }
        
        isLoading = false
    }
    
    func loadUpcomingAppointment(userId: String?) async {
        guard let userId = userId else { return }
        
        do {
            let appointments = try await firestoreService.fetchUpcomingAppointments(forCustomer: userId)
            upcomingAppointment = appointments.first
        } catch {
            print("Error loading upcoming appointment: \(error)")
        }
    }
}

// MARK: - Search View (Placeholder)
struct SearchView: View {
    @State private var searchText = ""
    
    var body: some View {
        VStack {
            Text("Arama")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .navigationTitle("Ara")
    }
}

// MARK: - Preview
#Preview {
    HomeView()
        .environmentObject(AuthViewModel())
}

