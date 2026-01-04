import SwiftUI

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showEditSheet = false
    @State private var showLogoutAlert = false
    @State private var showDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                if authViewModel.isAuthenticated {
                    authenticatedProfileView
                } else {
                    guestProfileView
                }
            }
            .navigationTitle("Profil")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Guest Profile View
    private var guestProfileView: some View {
        VStack(spacing: 32) {
            // Avatar
            Image(systemName: "person.crop.circle")
                .font(.system(size: 100))
                .foregroundColor(.appTextTertiary)
            
            VStack(spacing: 8) {
                Text("Hoş Geldiniz")
                    .font(.appHeadline())
                    .foregroundColor(.appTextPrimary)
                
                Text("Hesabınıza giriş yaparak randevularınızı yönetin")
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: {
                authViewModel.showLoginSheet()
            }) {
                Text("Giriş Yap")
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .padding(.horizontal, 48)
                    .padding(.vertical, 16)
                    .background(Color.appGold)
                    .cornerRadius(25)
            }
        }
        .padding(32)
    }
    
    // MARK: - Authenticated Profile View
    private var authenticatedProfileView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Profile Header
                profileHeader
                
                // Menu Sections
                accountSection
                
                preferencesSection
                
                aboutSection
                
                // Logout Button
                logoutButton
                
                // App Version
                Text("Versiyon \(AppConstants.appVersion)")
                    .font(.appCaption())
                    .foregroundColor(.appTextTertiary)
                    .padding(.top, 16)
            }
            .padding(16)
        }
        .sheet(isPresented: $showEditSheet) {
            EditProfileView()
        }
        .alert("Çıkış Yap", isPresented: $showLogoutAlert) {
            Button("İptal", role: .cancel) {}
            Button("Çıkış Yap", role: .destructive) {
                authViewModel.signOut()
            }
        } message: {
            Text("Hesabınızdan çıkış yapmak istediğinize emin misiniz?")
        }
        .alert("Hesabı Sil", isPresented: $showDeleteAlert) {
            Button("İptal", role: .cancel) {}
            Button("Sil", role: .destructive) {
                Task {
                    await authViewModel.deleteAccount()
                }
            }
        } message: {
            Text("Hesabınız kalıcı olarak silinecektir. Bu işlem geri alınamaz.")
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar
            if let imageURL = authViewModel.currentUser?.profileImageURL,
               let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    avatarPlaceholder
                }
                .frame(width: 100, height: 100)
                .clipShape(Circle())
            } else {
                avatarPlaceholder
            }
            
            // Name & Phone
            VStack(spacing: 4) {
                Text(authViewModel.currentUser?.displayName ?? "")
                    .font(.appHeadline())
                    .foregroundColor(.appTextPrimary)
                
                Text(authViewModel.currentUser?.phone.formattedPhoneNumber ?? "")
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
            }
            
            // Edit button
            Button(action: { showEditSheet = true }) {
                HStack {
                    Image(systemName: "pencil")
                    Text("Profili Düzenle")
                }
                .font(.appCaption())
                .foregroundColor(.appGold)
            }
        }
        .padding(.vertical, 16)
    }
    
    private var avatarPlaceholder: some View {
        ZStack {
            Circle()
                .fill(Color.appSurface)
            
            Text(String(authViewModel.currentUser?.displayName.prefix(1) ?? "?").uppercased())
                .font(.appTitle(36))
                .foregroundColor(.appGold)
        }
        .frame(width: 100, height: 100)
    }
    
    // MARK: - Account Section
    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hesap")
                .font(.appCaption())
                .foregroundColor(.appTextTertiary)
                .padding(.leading, 4)
            
            VStack(spacing: 0) {
                NavigationLink(destination: AppointmentsView()) {
                    ProfileMenuItem(icon: "calendar", title: "Randevularım")
                }
                
                Divider().background(Color.appTextTertiary).padding(.leading, 52)
                
                NavigationLink(destination: ChatListView()) {
                    ProfileMenuItem(icon: "bubble.left.and.bubble.right", title: "Mesajlarım")
                }
            }
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Preferences Section
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tercihler")
                .font(.appCaption())
                .foregroundColor(.appTextTertiary)
                .padding(.leading, 4)
            
            VStack(spacing: 0) {
                NavigationLink(destination: NotificationSettingsView()) {
                    ProfileMenuItem(icon: "bell", title: "Bildirimler")
                }
            }
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hakkında")
                .font(.appCaption())
                .foregroundColor(.appTextTertiary)
                .padding(.leading, 4)
            
            VStack(spacing: 0) {
                Button(action: openPrivacyPolicy) {
                    ProfileMenuItem(icon: "lock.shield", title: "Gizlilik Politikası")
                }
                
                Divider().background(Color.appTextTertiary).padding(.leading, 52)
                
                Button(action: openTerms) {
                    ProfileMenuItem(icon: "doc.text", title: "Kullanım Koşulları")
                }
                
                Divider().background(Color.appTextTertiary).padding(.leading, 52)
                
                Button(action: { showDeleteAlert = true }) {
                    ProfileMenuItem(icon: "trash", title: "Hesabı Sil", isDestructive: true)
                }
            }
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Logout Button
    private var logoutButton: some View {
        Button(action: { showLogoutAlert = true }) {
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
    }
    
    private func openPrivacyPolicy() {
        if let url = URL(string: "https://example.com/privacy") {
            UIApplication.shared.open(url)
        }
    }
    
    private func openTerms() {
        if let url = URL(string: "https://example.com/terms") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Profile Menu Item
struct ProfileMenuItem: View {
    let icon: String
    let title: String
    var isDestructive: Bool = false
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(isDestructive ? .red : .appGold)
                .frame(width: 24)
            
            Text(title)
                .font(.appBody(14))
                .foregroundColor(isDestructive ? .red : .appTextPrimary)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.appTextTertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var isSaving = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("İsim", text: $name)
                }
                
                Section {
                    HStack {
                        Text("Telefon")
                        Spacer()
                        Text(authViewModel.currentUser?.phone.formattedPhoneNumber ?? "")
                            .foregroundColor(.secondary)
                    }
                } footer: {
                    Text("Telefon numaranızı değiştirmek için destek ile iletişime geçin.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle("Profili Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appGold)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kaydet") {
                        Task {
                            isSaving = true
                            await authViewModel.updateName(name)
                            isSaving = false
                            dismiss()
                        }
                    }
                    .foregroundColor(.appGold)
                    .disabled(isSaving || name.isEmpty)
                }
            }
        }
        .onAppear {
            name = authViewModel.currentUser?.name ?? ""
        }
    }
}

// MARK: - Notification Settings View
struct NotificationSettingsView: View {
    @State private var appointmentReminders = true
    @State private var chatMessages = true
    @State private var promotions = true
    
    var body: some View {
        Form {
            Section {
                Toggle("Randevu Hatırlatmaları", isOn: $appointmentReminders)
                Toggle("Sohbet Mesajları", isOn: $chatMessages)
                Toggle("Kampanyalar ve Duyurular", isOn: $promotions)
            } footer: {
                Text("Bildirim tercihlerinizi istediğiniz zaman değiştirebilirsiniz.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.appBackground)
        .navigationTitle("Bildirimler")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview
#Preview {
    ProfileView()
        .environmentObject(AuthViewModel())
}

