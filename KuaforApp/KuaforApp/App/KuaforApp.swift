import SwiftUI
import FirebaseCore
import FirebaseAuth

@main
internal struct KuaforApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var authViewModel = AuthViewModel()
    
    // Set to true to preview UI without Firebase
    // Change to false when GoogleService-Info.plist is added
    private let previewMode = false
    
    var body: some Scene {
        WindowGroup {
            if previewMode {
                PreviewContentView()
                    .environmentObject(authViewModel)
                    .preferredColorScheme(.dark)
            } else {
                ContentView()
                    .environmentObject(authViewModel)
                    .preferredColorScheme(.dark)
            }
        }
    }
}

// MARK: - Preview Content View (for testing without Firebase)
struct PreviewContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            PreviewHomeView()
                .tabItem {
                    Label("Ana Sayfa", systemImage: "house.fill")
                }
                .tag(0)
            
            PreviewAppointmentsView()
                .tabItem {
                    Label("Randevular", systemImage: "calendar")
                }
                .tag(1)
            
            PreviewChatView()
                .tabItem {
                    Label("Mesajlar", systemImage: "bubble.left.and.bubble.right.fill")
                }
                .tag(2)
            
            PreviewProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.fill")
                }
                .tag(3)
        }
        .tint(.appGold)
        .onAppear {
            setupTabBarAppearance()
        }
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.appSurface)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.appTextTertiary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(Color.appTextTertiary)]
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.appGold)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.appGold)]
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

// MARK: - Content View (Root Navigation)
struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            } else {
                switch authViewModel.authState {
                case .loading:
                    SplashView()
                case .guest:
                    MainTabView()
                case .authenticated:
                    // Show admin view for admins, staff view for staff, customer view for others
                    if authViewModel.isAdmin {
                        AdminTabView()
                    } else if authViewModel.isStaff {
                        StaffDashboardView()
                    } else {
                        MainTabView()
                    }
                }
            }
        }
        .animation(.easeInOut, value: authViewModel.authState)
        .animation(.easeInOut, value: hasCompletedOnboarding)
        .onOpenURL { url in
            print("📱 SwiftUI onOpenURL: \(url.absoluteString)")
            // AppDelegate should handle this, but this is a backup
            if Auth.auth().canHandle(url) {
                print("✅ SwiftUI: Firebase Auth can handle URL")
            }
        }
    }
}

// MARK: - Splash View
struct SplashView: View {
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: "scissors")
                    .font(.system(size: 80))
                    .foregroundColor(.appGold)
                
                Text("KUAFÖR")
                    .font(.custom("Didot-Bold", size: 36))
                    .foregroundColor(.appGold)
                    .tracking(8)
                
                ProgressView()
                    .tint(.appGold)
            }
        }
    }
}

// MARK: - Preview Home View
struct PreviewHomeView: View {
    @State private var showLoginSheet = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Search bar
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
                    
                    // Quick Actions
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Hızlı Erişim")
                            .font(.appHeadline(18))
                            .foregroundColor(.appTextPrimary)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            PreviewQuickAction(icon: "mappin.circle.fill", title: "Şubeler")
                            PreviewQuickAction(icon: "calendar.badge.plus", title: "Randevu Al")
                            PreviewQuickAction(icon: "scissors", title: "Hizmetler")
                            PreviewQuickAction(icon: "photo.on.rectangle.angled", title: "Saç Modelleri")
                            PreviewQuickAction(icon: "newspaper.fill", title: "Makaleler")
                            PreviewQuickAction(icon: "play.rectangle.fill", title: "Videolar")
                        }
                    }
                    
                    // Featured Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Öne Çıkanlar")
                                .font(.appHeadline(18))
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Text("Tümü")
                                .font(.appCaption())
                                .foregroundColor(.appGold)
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(0..<4) { i in
                                    PreviewFeaturedCard(name: ["Modern Fade", "Klasik Kesim", "Uzun Katlar", "Bob Kesim"][i])
                                }
                            }
                        }
                    }
                    
                    // Announcement
                    HStack(spacing: 12) {
                        Image(systemName: "megaphone.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.appGold)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Yılbaşı Kampanyası! 🎄")
                                .font(.appBody(14))
                                .fontWeight(.semibold)
                                .foregroundColor(.appTextPrimary)
                            
                            Text("Tüm hizmetlerde %20 indirim!")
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
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.appGold.opacity(0.3), lineWidth: 1)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("KUAFÖR")
                        .font(.appTitle(20))
                        .foregroundColor(.appGold)
                        .tracking(4)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Giriş") {
                        showLoginSheet = true
                    }
                    .foregroundColor(.appGold)
                }
            }
        }
        .sheet(isPresented: $showLoginSheet) {
            PreviewLoginSheet()
        }
    }
}

struct PreviewQuickAction: View {
    let icon: String
    let title: String
    
    var body: some View {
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

struct PreviewFeaturedCard: View {
    let name: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [Color.appGold.opacity(0.3), Color.appSurface], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 160, height: 200)
                .overlay(
                    Image(systemName: "scissors")
                        .font(.system(size: 40))
                        .foregroundColor(.appGold.opacity(0.5))
                )
            
            Text(name)
                .font(.appCaption())
                .foregroundColor(.appTextPrimary)
        }
        .frame(width: 160)
    }
}

// MARK: - Preview Appointments View
struct PreviewAppointmentsView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Upcoming appointment
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Yarın")
                                    .font(.appHeadline(16))
                                    .foregroundColor(.appTextPrimary)
                                Text("14:00 - 15:00")
                                    .font(.appBody(14))
                                    .foregroundColor(.appGold)
                            }
                            Spacer()
                            Text("Onaylandı")
                                .font(.appCaption())
                                .foregroundColor(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.appGold)
                                .cornerRadius(20)
                        }
                        
                        Divider().background(Color.appTextTertiary)
                        
                        HStack {
                            Image(systemName: "mappin.circle")
                                .foregroundColor(.appGold)
                            Text("Bro's Hub Kadıköy")
                                .font(.appBody(14))
                                .foregroundColor(.appTextSecondary)
                        }
                        
                        HStack {
                            Image(systemName: "scissors")
                                .foregroundColor(.appGold)
                            Text("Erkek Saç Kesimi, Sakal Tıraşı")
                                .font(.appBody(14))
                                .foregroundColor(.appTextSecondary)
                        }
                        
                        HStack {
                            Spacer()
                            Text("₺400")
                                .font(.appBody())
                                .fontWeight(.semibold)
                                .foregroundColor(.appGold)
                        }
                    }
                    .padding(16)
                    .background(Color.appSurface)
                    .cornerRadius(16)
                    
                    // Past appointment
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("15 Aralık")
                                    .font(.appHeadline(16))
                                    .foregroundColor(.appTextPrimary)
                                Text("10:00 - 11:30")
                                    .font(.appBody(14))
                                    .foregroundColor(.appGold)
                            }
                            Spacer()
                            Text("Tamamlandı")
                                .font(.appCaption())
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.green)
                                .cornerRadius(20)
                        }
                        
                        Divider().background(Color.appTextTertiary)
                        
                        HStack {
                            Image(systemName: "mappin.circle")
                                .foregroundColor(.appGold)
                            Text("Bro's Hub Beşiktaş")
                                .font(.appBody(14))
                                .foregroundColor(.appTextSecondary)
                        }
                        
                        HStack {
                            Image(systemName: "scissors")
                                .foregroundColor(.appGold)
                            Text("Saç Boyama")
                                .font(.appBody(14))
                                .foregroundColor(.appTextSecondary)
                        }
                        
                        HStack {
                            Spacer()
                            Text("₺750")
                                .font(.appBody())
                                .fontWeight(.semibold)
                                .foregroundColor(.appGold)
                        }
                    }
                    .padding(16)
                    .background(Color.appSurface)
                    .cornerRadius(16)
                }
                .padding(16)
            }
            .background(Color.appBackground)
            .navigationTitle("Randevularım")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Image(systemName: "plus")
                        .foregroundColor(.appGold)
                }
            }
        }
    }
}

// MARK: - Preview Chat View
struct PreviewChatView: View {
    @State private var messageText = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 12) {
                        // Received message
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Salon")
                                    .font(.system(size: 11))
                                    .foregroundColor(.appGold)
                                
                                Text("Merhaba! Size nasıl yardımcı olabiliriz?")
                                    .font(.appBody(14))
                                    .foregroundColor(.appTextPrimary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(Color.appSurface)
                                    .cornerRadius(20, corners: [.topLeft, .topRight, .bottomRight])
                                
                                Text("14:30")
                                    .font(.system(size: 10))
                                    .foregroundColor(.appTextTertiary)
                            }
                            Spacer(minLength: 60)
                        }
                        
                        // Sent message
                        HStack {
                            Spacer(minLength: 60)
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Yarın için randevu alabilir miyim?")
                                    .font(.appBody(14))
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(Color.appGold)
                                    .cornerRadius(20, corners: [.topLeft, .topRight, .bottomLeft])
                                
                                Text("14:32")
                                    .font(.system(size: 10))
                                    .foregroundColor(.appTextTertiary)
                            }
                        }
                        
                        // Received message
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Salon")
                                    .font(.system(size: 11))
                                    .foregroundColor(.appGold)
                                
                                Text("Tabii ki! Hangi saati tercih edersiniz? 10:00, 14:00 ve 16:00 saatleri müsait.")
                                    .font(.appBody(14))
                                    .foregroundColor(.appTextPrimary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(Color.appSurface)
                                    .cornerRadius(20, corners: [.topLeft, .topRight, .bottomRight])
                                
                                Text("14:35")
                                    .font(.system(size: 10))
                                    .foregroundColor(.appTextTertiary)
                            }
                            Spacer(minLength: 60)
                        }
                    }
                    .padding(16)
                }
                
                // Input bar
                HStack(spacing: 12) {
                    TextField("Mesajınızı yazın...", text: $messageText)
                        .font(.appBody(14))
                        .foregroundColor(.appTextPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.appSurface)
                        .cornerRadius(24)
                    
                    Button(action: {}) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.appGold)
                            .frame(width: 44, height: 44)
                            .background(Color.appSurface)
                            .cornerRadius(22)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.appSurface.opacity(0.5))
            }
            .background(Color.appBackground)
            .navigationTitle("Mesajlar")
        }
    }
}

// MARK: - Preview Profile View
struct PreviewProfileView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Avatar
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.appSurface)
                            Text("A")
                                .font(.appTitle(36))
                                .foregroundColor(.appGold)
                        }
                        .frame(width: 100, height: 100)
                        
                        VStack(spacing: 4) {
                            Text("Ahmet Yılmaz")
                                .font(.appHeadline())
                                .foregroundColor(.appTextPrimary)
                            
                            Text("(555) 123 45 67")
                                .font(.appBody(14))
                                .foregroundColor(.appTextSecondary)
                        }
                        
                        Button(action: {}) {
                            HStack {
                                Image(systemName: "pencil")
                                Text("Profili Düzenle")
                            }
                            .font(.appCaption())
                            .foregroundColor(.appGold)
                        }
                    }
                    .padding(.vertical, 16)
                    
                    // Menu sections
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Hesap")
                            .font(.appCaption())
                            .foregroundColor(.appTextTertiary)
                            .padding(.leading, 4)
                        
                        VStack(spacing: 0) {
                            PreviewMenuItem(icon: "calendar", title: "Randevularım")
                            Divider().background(Color.appTextTertiary).padding(.leading, 52)
                            PreviewMenuItem(icon: "bubble.left.and.bubble.right", title: "Mesajlarım")
                        }
                        .background(Color.appSurface)
                        .cornerRadius(12)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tercihler")
                            .font(.appCaption())
                            .foregroundColor(.appTextTertiary)
                            .padding(.leading, 4)
                        
                        VStack(spacing: 0) {
                            PreviewMenuItem(icon: "bell", title: "Bildirimler")
                        }
                        .background(Color.appSurface)
                        .cornerRadius(12)
                    }
                    
                    // Logout button
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Çıkış Yap")
                        }
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    Text("Versiyon 1.0")
                        .font(.appCaption())
                        .foregroundColor(.appTextTertiary)
                }
                .padding(16)
            }
            .background(Color.appBackground)
            .navigationTitle("Profil")
        }
    }
}

struct PreviewMenuItem: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.appGold)
                .frame(width: 24)
            
            Text(title)
                .font(.appBody(14))
                .foregroundColor(.appTextPrimary)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.appTextTertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Preview Login Sheet
struct PreviewLoginSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var phoneNumber = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Logo
                    VStack(spacing: 16) {
                        Image(systemName: "scissors")
                            .font(.system(size: 60))
                            .foregroundColor(.appGold)
                        
                        Text("KUAFÖR")
                            .font(.appTitle(28))
                            .foregroundColor(.appGold)
                            .tracking(6)
                    }
                    .padding(.top, 40)
                    
                    // Phone input
                    VStack(spacing: 24) {
                        Text("Telefon Numaranızı Girin")
                            .font(.appHeadline())
                            .foregroundColor(.appTextPrimary)
                        
                        Text("Size bir doğrulama kodu göndereceğiz")
                            .font(.appBody(14))
                            .foregroundColor(.appTextSecondary)
                        
                        HStack {
                            Text("+90")
                                .font(.appBody())
                                .foregroundColor(.appTextSecondary)
                                .padding(.leading, 16)
                            
                            TextField("5XX XXX XX XX", text: $phoneNumber)
                                .font(.appBody())
                                .foregroundColor(.appTextPrimary)
                                .keyboardType(.phonePad)
                                .padding(.vertical, 16)
                                .padding(.trailing, 16)
                        }
                        .background(Color.appSurface)
                        .cornerRadius(12)
                        
                        Button(action: {}) {
                            Text("Devam Et")
                                .font(.appBody())
                                .fontWeight(.semibold)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.appGold)
                                .cornerRadius(12)
                        }
                    }
                    
                    Spacer()
                    
                    // Divider
                    HStack {
                        Rectangle().fill(Color.appTextTertiary).frame(height: 1)
                        Text("veya").font(.appCaption()).foregroundColor(.appTextTertiary).padding(.horizontal, 16)
                        Rectangle().fill(Color.appTextTertiary).frame(height: 1)
                    }
                    
                    // Apple Sign In button mock
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "apple.logo")
                            Text("Apple ile Giriş Yap")
                        }
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appGold)
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    PreviewContentView()
        .environmentObject(AuthViewModel())
}

