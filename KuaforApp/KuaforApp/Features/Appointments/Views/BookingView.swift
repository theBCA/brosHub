import SwiftUI

// MARK: - Booking View
struct BookingView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = BookingViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var preselectedBranch: Branch?
    var preselectedServices: [Service]?
    
    init(preselectedBranch: Branch? = nil, preselectedServices: [Service]? = nil) {
        self.preselectedBranch = preselectedBranch
        self.preselectedServices = preselectedServices
    }
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            if !authViewModel.isAuthenticated {
                loginRequiredView
            } else {
                bookingContent
            }
        }
        .navigationTitle("Randevu Al")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadInitialData()
            
            // Apply preselections
            if let branch = preselectedBranch {
                viewModel.selectedBranch = branch
            }
            if let services = preselectedServices {
                viewModel.selectedServices = Set(services)
            }
        }
        .alert("Başarılı!", isPresented: $viewModel.showSuccessAlert) {
            Button("Tamam") {
                dismiss()
            }
        } message: {
            Text("Randevunuz başarıyla oluşturuldu. Size hatırlatma göndereceğiz.")
        }
        .alert("Hata", isPresented: .constant(viewModel.error != nil)) {
            Button("Tamam") {
                viewModel.error = nil
            }
        } message: {
            Text(viewModel.error ?? "")
        }
    }
    
    // MARK: - Login Required View
    private var loginRequiredView: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.fill")
                .font(.system(size: 60))
                .foregroundColor(.appGold)
            
            Text("Giriş Yapın")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            Text("Randevu almak için giriş yapmanız gerekiyor")
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                authViewModel.showLoginSheet {
                    // Reload after login
                    Task {
                        await viewModel.loadInitialData()
                    }
                }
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
    
    // MARK: - Booking Content
    private var bookingContent: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Step indicator
                StepIndicator(currentStep: viewModel.currentStep)
                
                // Content based on step
                switch viewModel.currentStep {
                case .selectBranch:
                    branchSelectionStep
                case .selectServices:
                    servicesSelectionStep
                case .selectStaff:
                    staffSelectionStep
                case .selectDateTime:
                    dateTimeSelectionStep
                case .confirmation:
                    confirmationStep
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }
    
    // MARK: - Branch Selection Step
    private var branchSelectionStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Şube Seçin")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            ForEach(viewModel.branches) { branch in
                SelectableCard(
                    isSelected: viewModel.selectedBranch?.id == branch.id,
                    action: { viewModel.selectedBranch = branch }
                ) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(branch.name)
                                .font(.appBody())
                                .fontWeight(.semibold)
                                .foregroundColor(.appTextPrimary)
                            
                            Text(branch.fullAddress)
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                        
                        Spacer()
                        
                        if viewModel.selectedBranch?.id == branch.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.appGold)
                        }
                    }
                }
            }
            
            // Next button
            nextButton(enabled: viewModel.selectedBranch != nil) {
                Task {
                    if let branchId = viewModel.selectedBranch?.id {
                        await viewModel.loadServices(for: branchId)
                        await viewModel.loadStylists(for: branchId)
                    }
                    viewModel.currentStep = .selectServices
                }
            }
        }
    }
    
    // MARK: - Services Selection Step
    private var servicesSelectionStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Hizmet Seçin")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            Text("Bir veya daha fazla hizmet seçebilirsiniz")
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
            
            ForEach(viewModel.services) { service in
                SelectableCard(
                    isSelected: viewModel.selectedServices.contains(service),
                    action: {
                        if viewModel.selectedServices.contains(service) {
                            viewModel.selectedServices.remove(service)
                        } else {
                            viewModel.selectedServices.insert(service)
                        }
                    }
                ) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(service.name)
                                .font(.appBody())
                                .fontWeight(.semibold)
                                .foregroundColor(.appTextPrimary)
                            
                            HStack(spacing: 12) {
                                Text(service.formattedDuration)
                                    .font(.appCaption())
                                    .foregroundColor(.appTextSecondary)
                                
                                Text(service.formattedPrice)
                                    .font(.appCaption())
                                    .foregroundColor(.appGold)
                            }
                        }
                        
                        Spacer()
                        
                        if viewModel.selectedServices.contains(service) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.appGold)
                        }
                    }
                }
            }
            
            // Summary
            if !viewModel.selectedServices.isEmpty {
                summaryCard
            }
            
            // Navigation buttons
            HStack(spacing: 16) {
                backButton {
                    viewModel.currentStep = .selectBranch
                }
                
                nextButton(enabled: !viewModel.selectedServices.isEmpty) {
                    viewModel.currentStep = .selectStaff
                }
            }
        }
    }
    
    // MARK: - Staff Selection Step
    private var staffSelectionStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Personel Seçin (Opsiyonel)")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            Text("Herhangi bir personel seçerseniz, müsait olan ilk kişi atanır")
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
            
            // "Any Staff" Option
            SelectableCard(
                isSelected: viewModel.selectedStylist == nil,
                action: { viewModel.selectedStylist = nil }
            ) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color.appSurfaceSecondary)
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: "person.2.fill")
                            .foregroundColor(.appTextTertiary)
                    }
                    
                    Text("Herhangi bir personel")
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.appTextPrimary)
                        .padding(.leading, 8)
                    
                    Spacer()
                    
                    if viewModel.selectedStylist == nil {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.appGold)
                    }
                }
            }
            
            // Stylist List
            ForEach(viewModel.stylists) { stylist in
                SelectableCard(
                    isSelected: viewModel.selectedStylist?.id == stylist.id,
                    action: { viewModel.selectedStylist = stylist }
                ) {
                    HStack {
                        // Avatar
                        if let url = stylist.profileImageURL, !url.isEmpty {
                            AsyncImage(url: URL(string: url)) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Circle().fill(Color.appSurfaceSecondary)
                            }
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(Color.appSurfaceSecondary)
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.appTextTertiary)
                                )
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(stylist.name)
                                .font(.appBody())
                                .fontWeight(.semibold)
                                .foregroundColor(.appTextPrimary)
                            
                            Text(stylist.title)
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(.leading, 8)
                        
                        Spacer()
                        
                        if viewModel.selectedStylist?.id == stylist.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.appGold)
                        }
                    }
                }
            }
            
            // Navigation
            HStack(spacing: 16) {
                backButton {
                    viewModel.currentStep = .selectServices
                }
                
                nextButton(enabled: true) {
                    Task {
                        await viewModel.loadAvailableSlots()
                    }
                    viewModel.currentStep = .selectDateTime
                }
            }
        }
    }
    
    // MARK: - Date Time Selection Step
    private var dateTimeSelectionStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Tarih ve Saat Seçin")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            // Date picker - works on iOS 16+
            DatePicker(
                "Tarih",
                selection: $viewModel.selectedDate,
                in: Date()...,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .tint(.appGold)
            .colorScheme(.dark)
            .onChange(of: viewModel.selectedDate) { _ in
                Task {
                    await viewModel.loadAvailableSlots()
                }
            }
            
            // Time slots
            Text("Müsait Saatler")
                .font(.appBody())
                .fontWeight(.semibold)
                .foregroundColor(.appTextPrimary)
            
            if viewModel.isLoadingSlots {
                ProgressView()
                    .tint(.appGold)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if viewModel.availableSlots.isEmpty {
                Text("Bu tarihte müsait saat bulunmuyor")
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                timeSlotsGrid
            }
            
            // Navigation buttons
            HStack(spacing: 16) {
                backButton {
                    viewModel.currentStep = .selectStaff
                }
                
                nextButton(enabled: viewModel.selectedTimeSlot != nil) {
                    viewModel.currentStep = .confirmation
                }
            }
        }
    }
    
    // MARK: - Time Slots Grid
    private var timeSlotsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            ForEach(viewModel.availableSlots) { slot in
                Button(action: {
                    if slot.isAvailable {
                        viewModel.selectedTimeSlot = slot
                    }
                }) {
                    Text(slot.formattedTime)
                        .font(.appCaption())
                        .foregroundColor(
                            slot.isAvailable
                            ? (viewModel.selectedTimeSlot?.id == slot.id ? .black : .appTextPrimary)
                            : .appTextTertiary
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            slot.isAvailable
                            ? (viewModel.selectedTimeSlot?.id == slot.id ? Color.appGold : Color.appSurface)
                            : Color.appSurface.opacity(0.5)
                        )
                        .cornerRadius(8)
                }
                .disabled(!slot.isAvailable)
            }
        }
    }
    
    // MARK: - Confirmation Step
    private var confirmationStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Randevu Özeti")
                .font(.appHeadline(18))
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 16) {
                // Branch
                ConfirmationRow(icon: "mappin.circle.fill", title: "Şube", value: viewModel.selectedBranch?.name ?? "")
                
                Divider().background(Color.appTextTertiary)
                
                // Staff
                if let staffName = viewModel.selectedStylist?.name {
                    ConfirmationRow(icon: "person.fill", title: "Personel", value: staffName)
                    Divider().background(Color.appTextTertiary)
                }
                
                // Date & Time
                ConfirmationRow(
                    icon: "calendar",
                    title: "Tarih & Saat",
                    value: "\(viewModel.selectedDate.relativeDescription), \(viewModel.selectedTimeSlot?.formattedTime ?? "")"
                )
                
                Divider().background(Color.appTextTertiary)
                
                // Services
                ConfirmationRow(
                    icon: "scissors",
                    title: "Hizmetler",
                    value: viewModel.selectedServices.map { $0.name }.joined(separator: ", ")
                )
                
                Divider().background(Color.appTextTertiary)
                
                // Duration
                ConfirmationRow(
                    icon: "clock",
                    title: "Süre",
                    value: Formatters.formatDuration(viewModel.totalDuration)
                )
                
                Divider().background(Color.appTextTertiary)
                
                // Price
                HStack {
                    Text("Toplam")
                        .font(.appHeadline())
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    Text(Formatters.formatPrice(viewModel.totalPrice))
                        .font(.appHeadline())
                        .foregroundColor(.appGold)
                }
            }
            .padding(16)
            .background(Color.appSurface)
            .cornerRadius(16)
            
            // Notes
            VStack(alignment: .leading, spacing: 8) {
                Text("Not (Opsiyonel)")
                    .font(.appBody(14))
                    .foregroundColor(.appTextSecondary)
                
                TextField("Eklemek istediğiniz bir not var mı?", text: $viewModel.notes, axis: .vertical)
                    .font(.appBody(14))
                    .foregroundColor(.appTextPrimary)
                    .padding(12)
                    .background(Color.appSurface)
                    .cornerRadius(12)
                    .lineLimit(3...6)
            }
            
            // Navigation buttons
            HStack(spacing: 16) {
                backButton {
                    viewModel.currentStep = .selectDateTime
                }
                
                Button(action: {
                    Task {
                        await viewModel.createAppointment(user: authViewModel.currentUser!)
                    }
                }) {
                    HStack {
                        if viewModel.isCreating {
                            ProgressView()
                                .tint(.black)
                        } else {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Randevuyu Onayla")
                        }
                    }
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.appGold)
                    .cornerRadius(12)
                }
                .disabled(viewModel.isCreating)
            }
        }
    }
    
    // MARK: - Summary Card
    private var summaryCard: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Seçilen Hizmetler")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                Spacer()
                
                Text("\(viewModel.selectedServices.count) hizmet")
                    .font(.appCaption())
                    .foregroundColor(.appGold)
            }
            
            HStack {
                Text("Toplam Süre")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                Spacer()
                
                Text(Formatters.formatDuration(viewModel.totalDuration))
                    .font(.appCaption())
                    .foregroundColor(.appTextPrimary)
            }
            
            HStack {
                Text("Toplam Ücret")
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Text(Formatters.formatPrice(viewModel.totalPrice))
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appGold)
            }
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
    
    // MARK: - Buttons
    private func nextButton(enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("Devam")
                .font(.appBody())
                .fontWeight(.semibold)
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(enabled ? Color.appGold : Color.appGold.opacity(0.5))
                .cornerRadius(12)
        }
        .disabled(!enabled)
    }
    
    private func backButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("Geri")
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
    
    
    // MARK: - Step Indicator
    struct StepIndicator: View {
        let currentStep: BookingViewModel.BookingStep
        
        var body: some View {
            HStack(spacing: 0) {
                ForEach(BookingViewModel.BookingStep.allCases, id: \.self) { step in
                    StepDot(
                        number: step.number,
                        title: step.title,
                        isActive: step.rawValue <= currentStep.rawValue,
                        isCurrent: step == currentStep
                    )
                    
                    if step != .confirmation {
                        Rectangle()
                            .fill(step.rawValue < currentStep.rawValue ? Color.appGold : Color.appTextTertiary)
                            .frame(height: 2)
                    }
                }
            }
            .padding(.bottom, 16)
        }
    }
    
    struct StepDot: View {
        let number: Int
        let title: String
        let isActive: Bool
        let isCurrent: Bool
        
        var body: some View {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isActive ? Color.appGold : Color.appSurface)
                        .frame(width: 32, height: 32)
                    
                    if isActive && !isCurrent {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                    } else {
                        Text("\(number)")
                            .font(.appCaption())
                            .fontWeight(.bold)
                            .foregroundColor(isActive ? .black : .appTextTertiary)
                    }
                }
                
                Text(title)
                    .font(.system(size: 10))
                    .foregroundColor(isActive ? .appTextPrimary : .appTextTertiary)
                    .lineLimit(1)
            }
            .frame(width: 60)
        }
    }
    
    // MARK: - Selectable Card
    struct SelectableCard<Content: View>: View {
        let isSelected: Bool
        let action: () -> Void
        let content: () -> Content
        
        var body: some View {
            Button(action: action) {
                content()
                    .padding(16)
                    .background(Color.appSurface)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.appGold : Color.clear, lineWidth: 2)
                    )
            }
        }
    }
    
    // MARK: - Confirmation Row
    struct ConfirmationRow: View {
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
    
    // MARK: - Booking ViewModel
    @MainActor
    class BookingViewModel: ObservableObject {
        enum BookingStep: Int, CaseIterable {
            case selectBranch = 0
            case selectServices = 1
            case selectStaff = 2
            case selectDateTime = 3
            case confirmation = 4
            
            var number: Int { rawValue + 1 }
            
            var title: String {
                switch self {
                case .selectBranch: return "Şube"
                case .selectServices: return "Hizmet"
                case .selectStaff: return "Personel"
                case .selectDateTime: return "Tarih"
                case .confirmation: return "Onay"
                }
            }
        }
        
        // Preview mode flag - set to false for production
        private let previewMode = false
        
        @Published var currentStep: BookingStep = .selectBranch
        @Published var branches: [Branch] = []
        @Published var services: [Service] = []
        @Published var stylists: [Stylist] = []
        @Published var availableSlots: [TimeSlot] = []
        
        @Published var selectedBranch: Branch?
        @Published var selectedServices: Set<Service> = []
        @Published var selectedStylist: Stylist?
        @Published var selectedDate: Date = Date().adding(days: 1)
        @Published var selectedTimeSlot: TimeSlot?
        @Published var notes: String = ""
        
        @Published var isLoading = false
        @Published var isLoadingSlots = false
        @Published var isCreating = false
        @Published var error: String?
        @Published var showSuccessAlert = false
        
        private let firestoreService: FirestoreServiceProtocol
        
        init(firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
            self.firestoreService = firestoreService
        }
        
        var totalDuration: Int {
            selectedServices.reduce(0) { $0 + $1.durationMinutes }
        }
        
        var totalPrice: Int {
            selectedServices.reduce(0) { $0 + $1.priceInCents }
        }
        
        func loadInitialData() async {
            isLoading = true
            
            if previewMode {
                // Load mock data for preview
                branches = MockData.branches
                services = MockData.services
            } else {
                async let branchesTask = firestoreService.fetchBranches()
                // We load services after branch selection now, but load generic ones initially or empty
                // For now, let's keep loading generic services to avoid issues,
                // but we will reload when branch is selected.
                async let servicesTask = firestoreService.fetchServices()
                
                do {
                    branches = try await branchesTask
                    services = try await servicesTask
                } catch {
                    self.error = error.localizedDescription
                }
            }
            
            isLoading = false
        }
        
        func loadAvailableSlots() async {
            guard selectedBranch != nil else { return }
            
            isLoadingSlots = true
            selectedTimeSlot = nil
            
            if previewMode {
                // Generate mock time slots
                availableSlots = MockData.generateTimeSlots(for: selectedDate)
            } else {
                guard let branchId = selectedBranch?.id else {
                    isLoadingSlots = false
                    return
                }
                
                do {
                    availableSlots = try await firestoreService.fetchAvailableTimeSlots(
                        branchId: branchId,
                        staffId: selectedStylist?.id, // Pass selected staff ID
                        date: selectedDate,
                        duration: totalDuration
                    )
                } catch {
                    self.error = error.localizedDescription
                }
            }
            
            isLoadingSlots = false
        }
        
        func createAppointment(user: User) async {
            guard let branch = selectedBranch,
                  let timeSlot = selectedTimeSlot else {
                error = "Eksik bilgi"
                return
            }
            
            isCreating = true
            
            if previewMode {
                // Simulate network delay
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                showSuccessAlert = true
            } else {
                guard let branchId = branch.id,
                      let userId = user.id else {
                    error = "Eksik bilgi"
                    isCreating = false
                    return
                }
                
                let appointment = Appointment(
                    customerId: userId,
                    customerName: user.displayName,
                    customerPhone: user.phone,
                    branchId: branchId,
                    branchName: branch.name,
                    staffId: selectedStylist?.id,
                    staffName: selectedStylist?.name,
                    serviceIds: selectedServices.compactMap { $0.id },
                    serviceNames: selectedServices.map { $0.name },
                    dateTime: timeSlot.time,
                    endTime: timeSlot.time.adding(minutes: totalDuration),
                    totalDurationMinutes: totalDuration,
                    totalPriceInCents: totalPrice,
                    status: .pending,
                    notes: notes.isEmpty ? nil : notes
                )
                
                do {
                    _ = try await firestoreService.createAppointment(appointment)
                    
                    // Schedule local reminders
                    await NotificationService.shared.scheduleAppointmentReminder(appointment: appointment)
                    
                    showSuccessAlert = true
                } catch {
                    self.error = error.localizedDescription
                }
            }
            
            isCreating = false
        }
        
        func loadServices(for branchId: String) async {
            guard !previewMode else { return }
            isLoading = true
            do {
                services = try await FirestoreService.shared.fetchServices(forBranch: branchId)
            } catch {
                print("Error loading services for branch: \(error)")
            }
            isLoading = false
        }
        
        func loadStylists(for branchId: String) async {
            guard !previewMode else { return }
            isLoading = true
            do {
                stylists = try await FirestoreService.shared.fetchStylists(forBranch: branchId)
            } catch {
                print("Error loading stylists: \(error)")
            }
            isLoading = false
        }
    }
    
    // MARK: - Mock Data for Preview
    struct MockData {
        static let branches: [Branch] = Branch.mockList
        
        static let services: [Service] = [
            Service(id: "1", name: "Erkek Saç Kesimi", category: .haircut, durationMinutes: 30, priceInCents: 25000, isActive: true, sortOrder: 1),
            Service(id: "2", name: "Sakal Kesimi", category: .beard, durationMinutes: 20, priceInCents: 15000, isActive: true, sortOrder: 2),
            Service(id: "3", name: "Saç + Sakal", category: .haircut, durationMinutes: 45, priceInCents: 35000, isActive: true, sortOrder: 3),
            Service(id: "4", name: "Saç Şekillendirme", category: .styling, durationMinutes: 15, priceInCents: 10000, isActive: true, sortOrder: 4),
            Service(id: "5", name: "Saç Boyama", category: .coloring, durationMinutes: 60, priceInCents: 50000, isActive: true, sortOrder: 5),
            Service(id: "6", name: "Keratin Bakım", category: .treatment, durationMinutes: 90, priceInCents: 80000, isActive: true, sortOrder: 6),
            Service(id: "7", name: "Diğer Hizmetler", category: .other, durationMinutes: 25, priceInCents: 18000, isActive: true, sortOrder: 7)
        ]
        
        static func generateTimeSlots(for date: Date) -> [TimeSlot] {
            var slots: [TimeSlot] = []
            let calendar = Calendar.current
            let baseDate = calendar.startOfDay(for: date)
            
            // Generate slots from 09:00 to 20:00
            for hour in 9..<20 {
                for minute in [0, 30] {
                    if let slotTime = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: baseDate) {
                        // Randomly mark some as unavailable
                        let isAvailable = [true, true, true, false].randomElement() ?? true
                        let isPast = slotTime < Date()
                        slots.append(TimeSlot(time: slotTime, isAvailable: isAvailable && !isPast))
                    }
                }
            }
            
            return slots
        }
    }
    
    // MARK: - Preview
    #Preview {
        NavigationStack {
            BookingView()
                .environmentObject(AuthViewModel())
        }
    }
    
}

