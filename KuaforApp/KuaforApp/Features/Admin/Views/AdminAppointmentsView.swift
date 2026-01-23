import SwiftUI

// MARK: - Admin Appointments View
struct AdminAppointmentsView: View {
    @StateObject private var viewModel: AdminAppointmentsViewModel
    @State private var selectedDate = Date()
    
    init(branchId: String? = nil) {
        _viewModel = StateObject(wrappedValue: AdminAppointmentsViewModel(branchId: branchId))
    }
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Date picker
                datePicker
                
                // Appointments list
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
        .navigationTitle("Randevular")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedDate) { newDate in
            Task {
                await viewModel.loadAppointments(for: newDate)
            }
        }
        .task {
            await viewModel.loadAppointments(for: selectedDate)
        }
    }
    
    // MARK: - Date Picker
    private var datePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(-3..<14, id: \.self) { dayOffset in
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
            .padding(.vertical, 12)
        }
        .background(Color.appSurface.opacity(0.5))
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "calendar")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Bu tarihte randevu yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Spacer()
        }
    }
    
    // MARK: - Appointments List
    private var appointmentsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.appointments) { appointment in
                    NavigationLink(destination: AdminAppointmentDetailView(appointment: appointment)) {
                        AdminAppointmentCard(appointment: appointment)
                    }
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Date Button
struct DateButton: View {
    let date: Date
    let isSelected: Bool
    let action: () -> Void
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(dayName)
                    .font(.system(size: 11))
                    .foregroundColor(isSelected ? .black : .appTextSecondary)
                
                Text(dayNumber)
                    .font(.appHeadline(18))
                    .foregroundColor(isSelected ? .black : .appTextPrimary)
            }
            .frame(width: 50, height: 60)
            .background(isSelected ? Color.appGold : Color.appSurface)
            .cornerRadius(12)
        }
    }
}

// MARK: - Admin Appointment Detail View
struct AdminAppointmentDetailView: View {
    @StateObject private var viewModel: AdminAppointmentDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showStatusSheet = false
    
    init(appointment: Appointment) {
        _viewModel = StateObject(wrappedValue: AdminAppointmentDetailViewModel(appointment: appointment))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Status Header
                statusHeader
                
                // Customer Info
                customerInfoSection
                
                // Appointment Details
                appointmentDetailsSection
                
                // Actions
                actionsSection
            }
            .padding(16)
        }
        .background(Color.appBackground)
        .navigationTitle("Randevu Detayı")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showStatusSheet) {
            StatusChangeSheet(
                currentStatus: viewModel.appointment.status,
                onStatusChange: { newStatus in
                    Task {
                        await viewModel.updateStatus(to: newStatus)
                    }
                }
            )
            .presentationDetents([.medium])
        }
    }
    
    // MARK: - Status Header
    private var statusHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.appointment.formattedDate)
                    .font(.appTitle(24))
                    .foregroundColor(.appTextPrimary)
                
                Text(viewModel.appointment.formattedTimeRange)
                    .font(.appHeadline())
                    .foregroundColor(.appGold)
            }
            
            Spacer()
            
            Button(action: { showStatusSheet = true }) {
                StatusBadge(status: viewModel.appointment.status)
            }
        }
        .padding(20)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Customer Info Section
    private var customerInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Müşteri Bilgileri")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "person.fill")
                        .foregroundColor(.appGold)
                    
                    Text(viewModel.appointment.customerName)
                        .font(.appBody())
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                }
                
                Divider().background(Color.appTextTertiary)
                
                Button(action: callCustomer) {
                    HStack {
                        Image(systemName: "phone.fill")
                            .foregroundColor(.appGold)
                        
                        Text(viewModel.appointment.customerPhone.formattedPhoneNumber)
                            .font(.appBody())
                            .foregroundColor(.appGold)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.up.right")
                            .foregroundColor(.appTextTertiary)
                    }
                }
                
                Divider().background(Color.appTextTertiary)
                
                NavigationLink(destination: ChatView(conversationId: viewModel.appointment.customerId, isAdmin: true)) {
                    HStack {
                        Image(systemName: "bubble.left.and.bubble.right")
                            .foregroundColor(.appGold)
                        
                        Text("Mesaj Gönder")
                            .font(.appBody())
                            .foregroundColor(.appGold)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.appTextTertiary)
                    }
                }
            }
            .padding(16)
            .background(Color.appSurface)
            .cornerRadius(16)
        }
    }
    
    // MARK: - Appointment Details Section
    private var appointmentDetailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Randevu Detayları")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 12) {
                DetailRow(icon: "mappin.circle.fill", title: "Şube", value: viewModel.appointment.branchName)
                
                Divider().background(Color.appTextTertiary)
                
                DetailRow(icon: "scissors", title: "Hizmetler", value: viewModel.appointment.servicesDescription)
                
                Divider().background(Color.appTextTertiary)
                
                DetailRow(icon: "clock", title: "Süre", value: viewModel.appointment.formattedDuration)
                
                if let notes = viewModel.appointment.notes, !notes.isEmpty {
                    Divider().background(Color.appTextTertiary)
                    DetailRow(icon: "note.text", title: "Not", value: notes)
                }
                
                Divider().background(Color.appTextTertiary)
                
                HStack {
                    Text("Ücret")
                        .font(.appHeadline())
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    Text(viewModel.appointment.formattedPrice)
                        .font(.appHeadline())
                        .foregroundColor(.appGold)
                }
            }
            .padding(16)
            .background(Color.appSurface)
            .cornerRadius(16)
        }
    }
    
    // MARK: - Actions Section
    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button(action: { showStatusSheet = true }) {
                HStack {
                    Image(systemName: "arrow.triangle.2.circlepath")
                    Text("Durumu Değiştir")
                }
                .font(.appBody())
                .fontWeight(.semibold)
                .foregroundColor(.appGold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.appSurface)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.appGold, lineWidth: 1)
                )
            }
        }
    }
    
    private func callCustomer() {
        let phone = viewModel.appointment.customerPhone.replacingOccurrences(of: " ", with: "")
        if let url = URL(string: "tel://\(phone)") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Status Change Sheet
struct StatusChangeSheet: View {
    let currentStatus: AppConstants.AppointmentStatus
    let onStatusChange: (AppConstants.AppointmentStatus) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(AppConstants.AppointmentStatus.allCases, id: \.self) { status in
                    Button(action: {
                        onStatusChange(status)
                        dismiss()
                    }) {
                        HStack {
                            Circle()
                                .fill(status.color)
                                .frame(width: 12, height: 12)
                            
                            Text(status.displayName)
                                .foregroundColor(.appTextPrimary)
                            
                            Spacer()
                            
                            if status == currentStatus {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.appGold)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle("Durum Değiştir")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appGold)
                }
            }
        }
    }
}

// MARK: - ViewModels
@MainActor
class AdminAppointmentsViewModel: ObservableObject {
    @Published var appointments: [Appointment] = []
    @Published var isLoading = false
    
    private let firestoreService: FirestoreServiceProtocol
    let branchId: String?
    
    init(branchId: String? = nil, firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.branchId = branchId
        self.firestoreService = firestoreService
    }
    
    func loadAppointments(for date: Date) async {
        isLoading = true
        
        do {
            if let branchId = branchId {
                appointments = try await firestoreService.fetchAppointments(forBranch: branchId, date: date)
            } else {
                appointments = try await firestoreService.fetchAllAppointments(forDate: date)
            }
        } catch {
            print("Error loading appointments: \(error)")
        }
        
        isLoading = false
    }
}

@MainActor
class AdminAppointmentDetailViewModel: ObservableObject {
    @Published var appointment: Appointment
    @Published var isLoading = false
    
    private let firestoreService: FirestoreServiceProtocol
    
    init(appointment: Appointment, firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.appointment = appointment
        self.firestoreService = firestoreService
    }
    
    func updateStatus(to status: AppConstants.AppointmentStatus) async {
        guard let appointmentId = appointment.id else { return }
        
        isLoading = true
        
        do {
            try await firestoreService.updateAppointmentStatus(appointmentId: appointmentId, status: status, cancelReason: nil)
            appointment.status = status
        } catch {
            print("Error updating status: \(error)")
        }
        
        isLoading = false
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        AdminAppointmentsView()
    }
}

