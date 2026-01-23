import SwiftUI

// MARK: - Appointments View
struct AppointmentsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = AppointmentsViewModel()
    @State private var selectedFilter: AppointmentFilter = .upcoming
    
    enum AppointmentFilter: String, CaseIterable {
        case upcoming = "Yaklaşan"
        case past = "Geçmiş"
        case all = "Tümü"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                if !authViewModel.isAuthenticated {
                    loginRequiredView
                } else if viewModel.isLoading {
                    ProgressView()
                        .tint(.appGold)
                } else {
                    appointmentsContent
                }
            }
            .navigationTitle("Randevularım")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if authViewModel.isAuthenticated {
                        NavigationLink(destination: BookingView()) {
                            Image(systemName: "plus")
                                .foregroundColor(.appGold)
                        }
                    }
                }
            }
            .refreshable {
                if authViewModel.isAuthenticated {
                    await viewModel.loadAppointments(userId: authViewModel.currentUser?.id)
                }
            }
        }
        .task {
            if authViewModel.isAuthenticated {
                await viewModel.loadAppointments(userId: authViewModel.currentUser?.id)
            }
        }
    }
    
    // MARK: - Login Required View
    private var loginRequiredView: some View {
        VStack(spacing: 24) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.appGold)
            
            Text("Giriş Yapın")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            Text("Randevularınızı görmek için giriş yapmanız gerekiyor")
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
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
    
    // MARK: - Appointments Content
    private var appointmentsContent: some View {
        VStack(spacing: 0) {
            // Filter tabs
            filterTabs
            
            // Appointments list
            if filteredAppointments.isEmpty {
                emptyStateView
            } else {
                appointmentsList
            }
        }
    }
    
    // MARK: - Filter Tabs
    private var filterTabs: some View {
        HStack(spacing: 0) {
            ForEach(AppointmentFilter.allCases, id: \.self) { filter in
                Button(action: { selectedFilter = filter }) {
                    Text(filter.rawValue)
                        .font(.appBody(14))
                        .fontWeight(selectedFilter == filter ? .semibold : .regular)
                        .foregroundColor(selectedFilter == filter ? .appGold : .appTextSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .overlay(
                    Rectangle()
                        .fill(selectedFilter == filter ? Color.appGold : Color.clear)
                        .frame(height: 2),
                    alignment: .bottom
                )
            }
        }
        .background(Color.appSurface)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "calendar")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text(emptyStateMessage)
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            if selectedFilter == .upcoming {
                NavigationLink(destination: BookingView()) {
                    Text("Randevu Al")
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color.appGold)
                        .cornerRadius(25)
                }
            }
            
            Spacer()
        }
        .padding(32)
    }
    
    private var emptyStateMessage: String {
        switch selectedFilter {
        case .upcoming:
            return "Yaklaşan randevunuz yok"
        case .past:
            return "Geçmiş randevunuz yok"
        case .all:
            return "Henüz randevunuz yok"
        }
    }
    
    // MARK: - Appointments List
    private var appointmentsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredAppointments) { appointment in
                    NavigationLink(destination: AppointmentDetailView(appointment: appointment)) {
                        AppointmentListCard(appointment: appointment)
                    }
                }
            }
            .padding(16)
        }
    }
    
    private var filteredAppointments: [Appointment] {
        switch selectedFilter {
        case .upcoming:
            return viewModel.appointments.filter { $0.isUpcoming }
        case .past:
            return viewModel.appointments.filter { $0.isPast || $0.status == .cancelled }
        case .all:
            return viewModel.appointments
        }
    }
}

// MARK: - Appointment List Card
struct AppointmentListCard: View {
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
            
            HStack {
                Spacer()
                
                Text(appointment.formattedPrice)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appGold)
            }
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Appointment Detail View
struct AppointmentDetailView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel: AppointmentDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showCancelAlert = false
    @State private var showRescheduleSheet = false
    
    init(appointment: Appointment) {
        _viewModel = StateObject(wrappedValue: AppointmentDetailViewModel(appointment: appointment))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Status Header
                statusHeader
                
                // Details Card
                detailsCard
                
                // Actions
                if viewModel.appointment.canCancel {
                    actionsSection
                }
            }
            .padding(16)
        }
        .background(Color.appBackground)
        .navigationTitle("Randevu Detayı")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Randevuyu İptal Et", isPresented: $showCancelAlert) {
            Button("İptal", role: .cancel) {}
            Button("Evet, İptal Et", role: .destructive) {
                Task {
                    await viewModel.cancelAppointment()
                    dismiss()
                }
            }
        } message: {
            Text("Bu randevuyu iptal etmek istediğinizden emin misiniz?")
        }
        .sheet(isPresented: $showRescheduleSheet) {
            RescheduleView(appointment: viewModel.appointment) {
                Task {
                    await viewModel.refreshAppointment()
                }
            }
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
            
            StatusBadge(status: viewModel.appointment.status)
        }
        .padding(20)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Details Card
    private var detailsCard: some View {
        VStack(spacing: 16) {
            DetailRow(icon: "mappin.circle.fill", title: "Şube", value: viewModel.appointment.branchName)
            
            Divider().background(Color.appTextTertiary)
            
            DetailRow(icon: "scissors", title: "Hizmetler", value: viewModel.appointment.servicesDescription)
            
            Divider().background(Color.appTextTertiary)
            
            DetailRow(icon: "clock", title: "Süre", value: viewModel.appointment.formattedDuration)
            
            if let staffName = viewModel.appointment.staffName {
                Divider().background(Color.appTextTertiary)
                DetailRow(icon: "person.fill", title: "Personel", value: staffName)
            }
            
            if let notes = viewModel.appointment.notes, !notes.isEmpty {
                Divider().background(Color.appTextTertiary)
                DetailRow(icon: "note.text", title: "Not", value: notes)
            }
            
            Divider().background(Color.appTextTertiary)
            
            HStack {
                Text("Toplam")
                    .font(.appHeadline())
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Text(viewModel.appointment.formattedPrice)
                    .font(.appHeadline())
                    .foregroundColor(.appGold)
            }
        }
        .padding(20)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Actions Section
    private var actionsSection: some View {
        VStack(spacing: 12) {
            // Reschedule button
            Button(action: { showRescheduleSheet = true }) {
                HStack {
                    Image(systemName: "calendar.badge.clock")
                    Text("Tarihi Değiştir")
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
            
            // Cancel button
            Button(action: { showCancelAlert = true }) {
                HStack {
                    Image(systemName: "xmark.circle")
                    Text("İptal Et")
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
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.appGold)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appCaption())
                    .foregroundColor(.appTextTertiary)
                
                Text(value)
                    .font(.appBody(14))
                    .foregroundColor(.appTextPrimary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Reschedule View
struct RescheduleView: View {
    let appointment: Appointment
    let onRescheduled: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDate: Date
    @State private var selectedTimeSlot: TimeSlot?
    @State private var availableSlots: [TimeSlot] = []
    @State private var isLoading = false
    @State private var isSaving = false
    
    private let firestoreService = FirestoreService.shared
    
    init(appointment: Appointment, onRescheduled: @escaping () -> Void) {
        self.appointment = appointment
        self.onRescheduled = onRescheduled
        _selectedDate = State(initialValue: appointment.dateTime)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Date picker
                    DatePicker(
                        "Yeni Tarih",
                        selection: $selectedDate,
                        in: Date()...,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .tint(.appGold)
                    .colorScheme(.dark)
                    .onChange(of: selectedDate) { _ in
                        Task {
                            await loadSlots()
                        }
                    }
                    
                    // Time slots
                    Text("Müsait Saatler")
                        .font(.appHeadline())
                        .foregroundColor(.appTextPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    if isLoading {
                        ProgressView()
                            .tint(.appGold)
                    } else {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                            ForEach(availableSlots) { slot in
                                Button(action: {
                                    if slot.isAvailable {
                                        selectedTimeSlot = slot
                                    }
                                }) {
                                    Text(slot.formattedTime)
                                        .font(.appCaption())
                                        .foregroundColor(
                                            slot.isAvailable
                                                ? (selectedTimeSlot?.id == slot.id ? .black : .appTextPrimary)
                                                : .appTextTertiary
                                        )
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            slot.isAvailable
                                                ? (selectedTimeSlot?.id == slot.id ? Color.appGold : Color.appSurface)
                                                : Color.appSurface.opacity(0.5)
                                        )
                                        .cornerRadius(8)
                                }
                                .disabled(!slot.isAvailable)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.appBackground)
            .navigationTitle("Tarihi Değiştir")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appGold)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kaydet") {
                        Task {
                            await reschedule()
                        }
                    }
                    .foregroundColor(.appGold)
                    .disabled(selectedTimeSlot == nil || isSaving)
                }
            }
        }
        .task {
            await loadSlots()
        }
    }
    
    private func loadSlots() async {
        isLoading = true
        selectedTimeSlot = nil
        
        do {
            availableSlots = try await firestoreService.fetchAvailableTimeSlots(
                branchId: appointment.branchId,
                staffId: appointment.staffId,
                date: selectedDate,
                duration: appointment.totalDurationMinutes
            )
        } catch {
            print("Error loading slots: \(error)")
        }
        
        isLoading = false
    }
    
    private func reschedule() async {
        guard let appointmentId = appointment.id,
              let slot = selectedTimeSlot else { return }
        
        isSaving = true
        
        do {
            let newEndTime = slot.time.adding(minutes: appointment.totalDurationMinutes)
            try await firestoreService.rescheduleAppointment(
                appointmentId: appointmentId,
                newDateTime: slot.time,
                newEndTime: newEndTime
            )
            
            onRescheduled()
            dismiss()
        } catch {
            print("Error rescheduling: \(error)")
        }
        
        isSaving = false
    }
}

// MARK: - Appointments ViewModel
@MainActor
class AppointmentsViewModel: ObservableObject {
    @Published var appointments: [Appointment] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let firestoreService = FirestoreService.shared
    
    func loadAppointments(userId: String?) async {
        guard let userId = userId else { return }
        
        isLoading = true
        error = nil
        
        do {
            appointments = try await firestoreService.fetchAppointments(forCustomer: userId)
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
}

// MARK: - Appointment Detail ViewModel
@MainActor
class AppointmentDetailViewModel: ObservableObject {
    @Published var appointment: Appointment
    @Published var isLoading = false
    
    private let firestoreService = FirestoreService.shared
    
    init(appointment: Appointment) {
        self.appointment = appointment
    }
    
    func cancelAppointment() async {
        guard let appointmentId = appointment.id else { return }
        
        isLoading = true
        
        do {
            try await firestoreService.updateAppointmentStatus(
                appointmentId: appointmentId,
                status: .cancelled,
                cancelReason: nil
            )
            
            // Cancel local reminders
            NotificationService.shared.cancelAppointmentReminders(appointmentId: appointmentId)
            
            appointment.status = .cancelled
        } catch {
            print("Error cancelling appointment: \(error)")
        }
        
        isLoading = false
    }
    
    func refreshAppointment() async {
        // Reload appointment data after reschedule
        // This would typically fetch fresh data from Firestore
    }
}

// MARK: - Preview
#Preview {
    AppointmentsView()
        .environmentObject(AuthViewModel())
}

