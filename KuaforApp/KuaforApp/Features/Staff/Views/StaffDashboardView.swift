import SwiftUI
import FirebaseAuth

// MARK: - Staff Dashboard View
struct StaffDashboardView: View {
    @StateObject private var viewModel = StaffDashboardViewModel()
    @State private var selectedDate = Date()
    @State private var showProfile = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Date Picker strip
                    datePicker
                        .padding(.vertical, 8)
                    
                    // Appointments List
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .tint(.appGold)
                        Spacer()
                    } else if viewModel.appointments.isEmpty {
                        emptyStateView
                    } else {
                        appointmentsList
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showProfile) {
                StaffProfileView(viewModel: viewModel)
            }
            .onChange(of: selectedDate) { newDate in
                Task {
                    await viewModel.loadAppointments(for: newDate)
                }
            }
            .task {
                await viewModel.loadAppointments(for: selectedDate)
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date().formatted(date: .long, time: .omitted))
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                Text(viewModel.currentUser?.name ?? "Hoşgeldin")
                    .font(.appTitle(24))
                    .foregroundColor(.appTextPrimary)
            }
            
            Spacer()
            
            Button(action: { showProfile = true }) {
                if let url = viewModel.currentUser?.profileImageURL, !url.isEmpty {
                    AsyncImage(url: URL(string: url)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Image(systemName: "person.circle.fill")
                            .foregroundColor(.appTextTertiary)
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.appGold, lineWidth: 1))
                } else {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.appGold)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.appSurface)
    }
    
    // MARK: - Date Picker
    private var datePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(0..<14, id: \.self) { dayOffset in
                    let date = Date().adding(days: dayOffset)
                    DateButton(
                        date: date,
                        isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate)
                    ) {
                        selectedDate = date
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    // MARK: - Appointments List
    private var appointmentsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                // Summary Card
                HStack(spacing: 12) {
                    summaryCard(title: "Bugünkü Randevular", value: "\(viewModel.appointments.count)", icon: "calendar")
                    summaryCard(title: "Toplam Süre", value: viewModel.totalDuration, icon: "clock")
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                
                ForEach(viewModel.appointments) { appointment in
                    StaffAppointmentCard(appointment: appointment)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
        }
    }
    
    private func summaryCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.appGold)
                Spacer()
            }
            
            Text(value)
                .font(.appHeadline(20))
                .foregroundColor(.appTextPrimary)
            
            Text(title)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Bu tarihte randevu yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Spacer()
        }
    }
}

// MARK: - Staff Appointment Card
struct StaffAppointmentCard: View {
    let appointment: Appointment
    
    var body: some View {
        HStack(spacing: 12) {
            // Time Column
            VStack(spacing: 4) {
                Text(Formatters.timeFormatter.string(from: appointment.dateTime))
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appGold)
                
                Text(Formatters.timeFormatter.string(from: appointment.endTime))
                    .font(.appCaption())
                    .foregroundColor(.appTextTertiary)
            }
            .frame(width: 60)
            
            // Divider
            Rectangle()
                .fill(Color.appGold)
                .frame(width: 2)
            
            // Info Column
            VStack(alignment: .leading, spacing: 4) {
                Text(appointment.customerName)
                    .font(.appBody(14))
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Text(appointment.servicesDescription)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(2)
                
                if let notes = appointment.notes, !notes.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "note.text")
                        Text(notes)
                    }
                    .font(.appCaption(10))
                    .foregroundColor(.orange)
                    .padding(.top, 2)
                }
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

// MARK: - Staff Profile View
struct StaffProfileView: View {
    @ObservedObject var viewModel: StaffDashboardViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                if let user = viewModel.currentUser {
                    Section {
                        HStack {
                            Spacer()
                            VStack(spacing: 12) {
                                if let url = user.profileImageURL, !url.isEmpty {
                                    AsyncImage(url: URL(string: url)) { image in
                                        image.resizable().aspectRatio(contentMode: .fill)
                                    } placeholder: {
                                        Image(systemName: "person.circle.fill").foregroundColor(.gray)
                                    }
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                                }
                                
                                Text(user.name)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Text(user.role == .admin ? "Salon Sahibi / Yönetici" : "Personel")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                        .listRowBackground(Color.clear)
                        .padding(.vertical)
                    }
                    
                    Section("Hesap Bilgileri") {
                        LabeledContent("Telefon", value: user.phone)
                        if let email = user.email {
                            LabeledContent("E-posta", value: email)
                        }
                    }
                    
                    Section {
                        Button("Çıkış Yap") {
                            try? AuthService.shared.signOut()
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Profilim")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
    }
}

// MARK: - ViewModel
@MainActor
class StaffDashboardViewModel: ObservableObject {
    @Published var appointments: [Appointment] = []
    @Published var isLoading = false
    @Published var currentUser: User?
    
    private let firestoreService = FirestoreService.shared
    
    var totalDuration: String {
        let minutes = appointments.reduce(0) { $0 + $1.totalDurationMinutes }
        let hours = minutes / 60
        let mins = minutes % 60
        if hours > 0 {
            return "\(hours) sa \(mins) dk"
        }
        return "\(mins) dk"
    }
    
    func loadAppointments(for date: Date) async {
        isLoading = true
        
        // 1. Get current user to get their user ID (which acts as staffId)
        if currentUser == nil {
            if let uid = FirebaseAuth.Auth.auth().currentUser?.uid {
                currentUser = try? await firestoreService.fetchUser(uid)
            }
        }
        
        guard let userId = currentUser?.id else {
            isLoading = false
            return
        }
        
        // 2. Fetch appointments for this staff member
        // Staff ID in Appointment is basically the User ID of the staff
        do {
            // First try to find Linked Stylist ID if separate, but simplifies if User.id == Staff.userId
            // For now, we assume the Appointment.staffId matches the User.id
            appointments = try await firestoreService.fetchAppointments(forStaff: userId, date: date)
        } catch {
            print("Error loading staff appointments: \(error)")
        }
        
        isLoading = false
    }
}

