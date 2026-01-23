import SwiftUI
import FirebaseAuth

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("appointmentReminders") private var appointmentReminders = true
    @AppStorage("promotionNotifications") private var promotionNotifications = true
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Account Section
                    accountSection
                    
                    // Notifications Section
                    notificationsSection
                    
                    // App Section
                    appSection
                    
                    // Legal Section
                    legalSection
                    
                    // Logout Button
                    if authViewModel.isAuthenticated {
                        logoutButton
                    }
                    
                    // App Version
                    appVersion
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Account Section
    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hesap")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 0) {
                if authViewModel.isAuthenticated {
                    NavigationLink(destination: SettingsEditProfileView()) {
                        SettingsRow(icon: "person.circle", title: "Profili Düzenle", showChevron: true)
                    }
                    
                    Divider().background(Color.appSurfaceSecondary)
                    
                    NavigationLink(destination: AppointmentHistoryView()) {
                        SettingsRow(icon: "calendar.badge.clock", title: "Randevu Geçmişi", showChevron: true)
                    }
                    
                    Divider().background(Color.appSurfaceSecondary)
                    
                    NavigationLink(destination: FavoriteStylistsView()) {
                        SettingsRow(icon: "heart", title: "Favori Stilistler", showChevron: true)
                    }
                } else {
                    Button(action: { authViewModel.isShowingLoginSheet = true }) {
                        SettingsRow(icon: "person.badge.plus", title: "Giriş Yap / Kayıt Ol", showChevron: true)
                    }
                }
            }
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Notifications Section
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Bildirimler")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 0) {
                SettingsToggleRow(
                    icon: "bell",
                    title: "Bildirimler",
                    isOn: $notificationsEnabled
                )
                
                if notificationsEnabled {
                    Divider().background(Color.appSurfaceSecondary)
                    
                    SettingsToggleRow(
                        icon: "calendar.badge.clock",
                        title: "Randevu Hatırlatıcıları",
                        isOn: $appointmentReminders
                    )
                    
                    Divider().background(Color.appSurfaceSecondary)
                    
                    SettingsToggleRow(
                        icon: "tag",
                        title: "Kampanya Bildirimleri",
                        isOn: $promotionNotifications
                    )
                }
            }
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - App Section
    private var appSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Uygulama")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 0) {
                NavigationLink(destination: AboutView()) {
                    SettingsRow(icon: "info.circle", title: "Hakkımızda", showChevron: true)
                }
                
                Divider().background(Color.appSurfaceSecondary)
                
                NavigationLink(destination: ContactView()) {
                    SettingsRow(icon: "envelope", title: "İletişim", showChevron: true)
                }
                
                Divider().background(Color.appSurfaceSecondary)
                
                Button(action: shareApp) {
                    SettingsRow(icon: "square.and.arrow.up", title: "Uygulamayı Paylaş", showChevron: false)
                }
                
                Divider().background(Color.appSurfaceSecondary)
                
                Button(action: rateApp) {
                    SettingsRow(icon: "star", title: "Uygulamayı Değerlendir", showChevron: false)
                }
            }
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Legal Section
    private var legalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Yasal")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 0) {
                NavigationLink(destination: TermsView()) {
                    SettingsRow(icon: "doc.text", title: "Kullanım Koşulları", showChevron: true)
                }
                
                Divider().background(Color.appSurfaceSecondary)
                
                NavigationLink(destination: PrivacyView()) {
                    SettingsRow(icon: "lock.shield", title: "Gizlilik Politikası", showChevron: true)
                }
            }
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }
    
    private var logoutButton: some View {
        Button(action: {
            Task {
                await authViewModel.signOut()
            }
        }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Çıkış Yap")
            }
            .font(.appBody())
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }
    
    private var appVersion: some View {
        VStack(spacing: 4) {
            Text(SalonConfig.salonName)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
            
            Text("Versiyon 1.0.0")
                .font(.system(size: 12))
                .foregroundColor(.appTextTertiary)
        }
        .padding(.top, 8)
    }
    
    // MARK: - Actions
    private func shareApp() {
        let url = URL(string: "https://apps.apple.com/app/idXXXXXXXXX")!
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
    
    private func rateApp() {
        if let url = URL(string: "itms-apps://itunes.apple.com/app/idXXXXXXXXX?action=write-review") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    var showChevron: Bool = true
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.appGold)
                .frame(width: 24)
            
            Text(title)
                .font(.appBody())
                .foregroundColor(.appTextPrimary)
            
            Spacer()
            
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.appTextTertiary)
            }
        }
        .padding(16)
    }
}

// MARK: - Settings Toggle Row
struct SettingsToggleRow: View {
    let icon: String
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.appGold)
                .frame(width: 24)
            
            Text(title)
                .font(.appBody())
                .foregroundColor(.appTextPrimary)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .tint(.appGold)
        }
        .padding(16)
    }
}

// MARK: - Placeholder Views
struct SettingsEditProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var name = ""
    @State private var phone = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Profile Image
                ZStack {
                    Circle()
                        .fill(Color.appSurfaceSecondary)
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "person.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.appTextTertiary)
                    
                    Circle()
                        .stroke(Color.appGold, lineWidth: 3)
                        .frame(width: 106, height: 106)
                }
                .padding(.top, 20)
                
                // Form
                VStack(spacing: 16) {
                    CustomTextField(title: "İsim", text: $name, placeholder: "Adınız Soyadınız")
                    CustomTextField(title: "Telefon", text: $phone, placeholder: "+90 555 123 4567")
                }
                .padding()
                .background(Color.appSurface)
                .cornerRadius(16)
                
                // Save Button
                Button(action: saveProfile) {
                    Text("Kaydet")
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.appGold)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("Profili Düzenle")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let user = authViewModel.currentUser {
                name = user.name
                phone = user.phone
            }
        }
    }
    
    private func saveProfile() {
        // TODO: Save to Firebase
        dismiss()
    }
}

struct AppointmentHistoryView: View {
    @StateObject private var viewModel = AppointmentHistoryViewModel()
    
    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
                    .padding(40)
            } else if viewModel.appointments.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 50))
                        .foregroundColor(.appTextTertiary)
                    
                    Text("Henüz randevu geçmişiniz yok")
                        .font(.appBody())
                        .foregroundColor(.appTextSecondary)
                }
                .padding(40)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.appointments) { appointment in
                        AppointmentHistoryCard(appointment: appointment)
                    }
                }
                .padding()
            }
        }
        .background(Color.appBackground)
        .navigationTitle("Randevu Geçmişi")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadHistory()
        }
    }
}

struct AppointmentHistoryCard: View {
    let appointment: Appointment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(appointment.branchName)
                        .font(.appBody())
                        .fontWeight(.medium)
                        .foregroundColor(.appTextPrimary)
                    
                    Text(appointment.serviceNames.joined(separator: ", "))
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
                
                AppointmentStatusBadge(status: appointment.status)
            }
            
            HStack {
                Image(systemName: "calendar")
                Text(appointment.dateTime.formatted(date: .abbreviated, time: .shortened))
                
                Spacer()
                
                Text(appointment.formattedPrice)
                    .fontWeight(.semibold)
                    .foregroundColor(.appGold)
            }
            .font(.appCaption())
            .foregroundColor(.appTextSecondary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

struct AppointmentStatusBadge: View {
    let status: AppConstants.AppointmentStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(statusColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.2))
            .cornerRadius(6)
    }
    
    var statusColor: Color {
        switch status {
        case .pending: return .orange
        case .confirmed: return .blue
        case .completed: return .green
        case .cancelled: return .red
        case .noShow: return .gray
        }
    }
}

@MainActor
class AppointmentHistoryViewModel: ObservableObject {
    @Published var appointments: [Appointment] = []
    @Published var isLoading = false
    
    private let firestoreService: FirestoreServiceProtocol
    
    init(firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.firestoreService = firestoreService
    }
    
    func loadHistory() async {
        isLoading = true
        do {
            if let userId = Auth.auth().currentUser?.uid {
                appointments = try await firestoreService.fetchAppointments(forCustomer: userId)
            } else {
                appointments = []
            }
        } catch {
            print("Error loading appointment history: \(error)")
        }
        isLoading = false
    }
}

struct FavoriteStylistsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.slash")
                .font(.system(size: 50))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz favori stilistiniz yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Text("Ekip sayfasından stilistleri favorilere ekleyebilirsiniz")
                .font(.appCaption())
                .foregroundColor(.appTextTertiary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .navigationTitle("Favori Stilistler")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Logo
                VStack(spacing: 16) {
                    Image(systemName: "scissors")
                        .font(.system(size: 60))
                        .foregroundColor(.appGold)
                    
                    Text(SalonConfig.salonName)
                        .font(.appTitle(28))
                        .foregroundColor(.appGold)
                    
                    Text(SalonConfig.salonTagline)
                        .font(.appBody())
                        .foregroundColor(.appTextSecondary)
                }
                .padding(.top, 40)
                
                // About Text
                VStack(alignment: .leading, spacing: 16) {
                    Text("Hakkımızda")
                        .font(.appHeadline(18))
                        .foregroundColor(.appTextPrimary)
                    
                    Text("Yılların deneyimi ve uzman kadromuzla sizlere en iyi hizmeti sunmak için buradayız. Modern teknikler ve kaliteli ürünlerle saçlarınıza hak ettiği bakımı veriyoruz.")
                        .font(.appBody(14))
                        .foregroundColor(.appTextSecondary)
                        .lineSpacing(4)
                }
                .padding()
                .background(Color.appSurface)
                .cornerRadius(16)
                
                // Social Media
                VStack(spacing: 12) {
                    Text("Bizi Takip Edin")
                        .font(.appHeadline(16))
                        .foregroundColor(.appTextPrimary)
                    
                    HStack(spacing: 20) {
                        SocialButton(icon: "link", name: "Instagram")
                        SocialButton(icon: "link", name: "Facebook")
                        SocialButton(icon: "link", name: "Twitter")
                    }
                }
                .padding()
                .background(Color.appSurface)
                .cornerRadius(16)
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("Hakkımızda")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SocialButton: View {
    let icon: String
    let name: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.appGold)
            
            Text(name)
                .font(.system(size: 10))
                .foregroundColor(.appTextSecondary)
        }
    }
}

struct ContactView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ContactRow(icon: "phone", title: "Telefon", value: SalonConfig.phone)
                ContactRow(icon: "envelope", title: "E-posta", value: SalonConfig.email)
                ContactRow(icon: "globe", title: "Website", value: SalonConfig.website)
                ContactRow(icon: "camera", title: "Instagram", value: SalonConfig.instagram)
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("İletişim")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ContactRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.appGold)
                .frame(width: 40, height: 40)
                .background(Color.appGold.opacity(0.2))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                Text(value)
                    .font(.appBody())
                    .foregroundColor(.appTextPrimary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

struct TermsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Kullanım Koşulları")
                    .font(.appHeadline(20))
                    .foregroundColor(.appTextPrimary)
                
                Text("""
                Son Güncelleme: Aralık 2024
                
                1. Hizmet Kullanımı
                Bu uygulamayı kullanarak aşağıdaki koşulları kabul etmiş olursunuz:
                - Randevu oluşturma ve iptal etme kurallarına uymak
                - Doğru ve güncel bilgiler sağlamak
                - Uygulamayı yasalara uygun şekilde kullanmak
                
                2. Randevu Politikası
                - Randevular en az 2 saat öncesinden iptal edilmelidir
                - Üst üste 3 randevuya gelmeme durumunda hesap askıya alınabilir
                
                3. Ödeme Koşulları
                - Tüm ödemeler randevu sonrasında yapılır
                - Fiyatlar hizmet sırasında değişebilir
                
                4. Sorumluluk Reddi
                Uygulama "olduğu gibi" sunulmaktadır. Teknik aksaklıklar için sorumluluk kabul edilmez.
                
                5. Değişiklikler
                Bu koşullar önceden haber vermeksizin değiştirilebilir.
                """)
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
                    .lineSpacing(4)
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("Kullanım Koşulları")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Gizlilik Politikası")
                    .font(.appHeadline(20))
                    .foregroundColor(.appTextPrimary)
                
                Text("""
                Son Güncelleme: Aralık 2024
                
                1. Toplanan Bilgiler
                - Ad, telefon numarası, e-posta adresi
                - Randevu geçmişi ve tercihler
                - Cihaz bilgileri ve kullanım verileri
                
                2. Bilgilerin Kullanımı
                Topladığımız bilgileri şu amaçlarla kullanırız:
                - Randevu hizmeti sunmak
                - Bildirimler göndermek
                - Hizmeti iyileştirmek
                
                3. Bilgi Paylaşımı
                Kişisel bilgilerinizi üçüncü taraflarla paylaşmıyoruz. Ancak:
                - Yasal zorunluluk durumunda
                - Güvenlik gereksinimi halinde
                paylaşım yapılabilir.
                
                4. Güvenlik
                Bilgilerinizi korumak için endüstri standardı güvenlik önlemleri kullanıyoruz.
                
                5. Haklarınız
                - Bilgilerinize erişme
                - Düzeltme talep etme
                - Silme talep etme
                haklarına sahipsiniz.
                
                6. İletişim
                Sorularınız için: \(SalonConfig.email)
                """)
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
                    .lineSpacing(4)
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("Gizlilik Politikası")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthViewModel())
}

