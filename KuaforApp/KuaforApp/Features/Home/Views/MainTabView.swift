import SwiftUI

// MARK: - Main Tab View
struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var chatService = ChatService.shared
    @State private var selectedTab: Tab = .home
    
    enum Tab: Int, CaseIterable {
        case home = 0
        case appointments = 1
        case chat = 2
        case profile = 3
        
        var title: String {
            switch self {
            case .home: return "Ana Sayfa"
            case .appointments: return "Randevular"
            case .chat: return "Mesajlar"
            case .profile: return "Profil"
            }
        }
        
        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .appointments: return "calendar"
            case .chat: return "bubble.left.and.bubble.right.fill"
            case .profile: return "person.fill"
            }
        }
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label(Tab.home.title, systemImage: Tab.home.icon)
                }
                .tag(Tab.home)
            
            AppointmentsView()
                .tabItem {
                    Label(Tab.appointments.title, systemImage: Tab.appointments.icon)
                }
                .tag(Tab.appointments)
            
            ChatListView()
                .tabItem {
                    Label(Tab.chat.title, systemImage: Tab.chat.icon)
                }
                .tag(Tab.chat)
                .badge(chatService.unreadCount > 0 ? chatService.unreadCount : 0)
            
            ProfileView()
                .tabItem {
                    Label(Tab.profile.title, systemImage: Tab.profile.icon)
                }
                .tag(Tab.profile)
        }
        .tint(.appGold)
        .onAppear {
            setupTabBarAppearance()
            startChatListening()
        }
        .onReceive(NotificationCenter.default.publisher(for: .openAppointments)) { _ in
            selectedTab = .appointments
        }
        .onReceive(NotificationCenter.default.publisher(for: .openChat)) { _ in
            selectedTab = .chat
        }
        .sheet(isPresented: $authViewModel.isShowingLoginSheet) {
            LoginSheetView()
        }
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.appSurface)
        
        // Normal state
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.appTextTertiary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(Color.appTextTertiary)
        ]
        
        // Selected state
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.appGold)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(Color.appGold)
        ]
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    
    private func startChatListening() {
        if authViewModel.isAuthenticated {
            chatService.startListeningToUnreadCount(
                isAdmin: authViewModel.isAdmin,
                branchId: authViewModel.currentUser?.branchId
            )
        }
    }
}

// MARK: - Admin Tab View
struct AdminTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var chatService = ChatService.shared
    @State private var selectedTab: AdminTab = .dashboard
    
    enum AdminTab: Int, CaseIterable {
        case dashboard = 0
        case appointments = 1
        case customers = 2
        case chat = 3
        case content = 4
        
        var title: String {
            switch self {
            case .dashboard: return "Panel"
            case .appointments: return "Randevular"
            case .customers: return "Müşteriler"
            case .chat: return "Mesajlar"
            case .content: return "İçerik"
            }
        }
        
        var icon: String {
            switch self {
            case .dashboard: return "square.grid.2x2.fill"
            case .appointments: return "calendar"
            case .customers: return "person.2.fill"
            case .chat: return "bubble.left.and.bubble.right.fill"
            case .content: return "doc.text.fill"
            }
        }
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            AdminDashboardView()
                .tabItem {
                    Label(AdminTab.dashboard.title, systemImage: AdminTab.dashboard.icon)
                }
                .tag(AdminTab.dashboard)
            
            AdminAppointmentsView(branchId: authViewModel.currentUser?.branchId)
                .tabItem {
                    Label(AdminTab.appointments.title, systemImage: AdminTab.appointments.icon)
                }
                .tag(AdminTab.appointments)
            
            AdminCustomersView(branchId: authViewModel.currentUser?.branchId)
                .tabItem {
                    Label(AdminTab.customers.title, systemImage: AdminTab.customers.icon)
                }
                .tag(AdminTab.customers)
            
            AdminChatListView(branchId: authViewModel.currentUser?.branchId)
                .tabItem {
                    Label(AdminTab.chat.title, systemImage: AdminTab.chat.icon)
                }
                .tag(AdminTab.chat)
                .badge(chatService.unreadCount > 0 ? chatService.unreadCount : 0)
            
            AdminContentView(branchId: authViewModel.currentUser?.branchId)
                .tabItem {
                    Label(AdminTab.content.title, systemImage: AdminTab.content.icon)
                }
                .tag(AdminTab.content)
        }
        .tint(.appGold)
        .onAppear {
            setupTabBarAppearance()
            chatService.startListeningToUnreadCount(
                isAdmin: true,
                branchId: authViewModel.currentUser?.branchId
            )
        }
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.appSurface)
        
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.appTextTertiary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(Color.appTextTertiary)
        ]
        
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.appGold)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(Color.appGold)
        ]
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

// MARK: - Preview
#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
}

