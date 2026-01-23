import SwiftUI
import FirebaseFirestore

// MARK: - Admin Branches View
struct AdminBranchesView: View {
    @StateObject private var viewModel = AdminBranchesViewModel()
    @State private var showingAddBranch = false
    @State private var selectedBranch: Branch?
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.appGold)
                            .padding(40)
                    } else if viewModel.branches.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.branches) { branch in
                                AdminBranchRow(branch: branch)
                                    .onTapGesture {
                                        selectedBranch = branch
                                    }
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Şube Yönetimi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddBranch = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.appGold)
                    }
                }
            }
            .sheet(isPresented: $showingAddBranch) {
                AddEditBranchView(viewModel: viewModel)
            }
            .sheet(item: $selectedBranch) { branch in
                AddEditBranchView(viewModel: viewModel, existingBranch: branch)
            }
            .task {
                await viewModel.loadBranches()
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "mappin.slash")
                .font(.system(size: 50))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz şube eklenmemiş")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Button(action: { showingAddBranch = true }) {
                HStack {
                    Image(systemName: "plus")
                    Text("Şube Ekle")
                }
                .font(.appBody())
                .foregroundColor(.black)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.appGold)
                .cornerRadius(12)
            }
        }
        .padding(40)
    }
}

// MARK: - Admin Branch Row
struct AdminBranchRow: View {
    let branch: Branch
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.appGold.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.appGold)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(branch.name)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Text(branch.fullAddress)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(1)
                
                HStack {
                    Text(branch.phone)
                        .font(.system(size: 12))
                        .foregroundColor(.appTextTertiary)
                    
                    Spacer()
                    
                    Circle()
                        .fill(branch.isActive ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    
                    Text(branch.isActive ? "Aktif" : "Pasif")
                        .font(.system(size: 12))
                        .foregroundColor(branch.isActive ? .green : .red)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.appTextTertiary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

// MARK: - Add/Edit Branch View
struct AddEditBranchView: View {
    @ObservedObject var viewModel: AdminBranchesViewModel
    var existingBranch: Branch?
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var address = ""
    @State private var city = "İstanbul"
    @State private var district = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var isActive = true
    @State private var workingHours: [Branch.WorkingHour] = []
    
    @State private var isSaving = false
    
    var isEditing: Bool { existingBranch != nil }
    
    let cities = ["İstanbul", "Ankara", "İzmir", "Bursa", "Antalya", "Adana", "Konya", "Gaziantep"]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Basic Info
                    basicInfoSection
                    
                    // Location
                    locationSection
                    
                    // Contact
                    contactSection
                    
                    // Working Hours
                    workingHoursSection
                    
                    // Status
                    statusSection
                    
                    // Delete Button (if editing)
                    if isEditing {
                        deleteButton
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle(isEditing ? "Şube Düzenle" : "Yeni Şube")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appTextSecondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveBranch) {
                        if isSaving {
                            ProgressView()
                                .tint(.appGold)
                        } else {
                            Text("Kaydet")
                                .fontWeight(.semibold)
                                .foregroundColor(.appGold)
                        }
                    }
                    .disabled(name.isEmpty || address.isEmpty || district.isEmpty || isSaving)
                }
            }
            .onAppear {
                if let branch = existingBranch {
                    name = branch.name
                    address = branch.address
                    city = branch.city
                    district = branch.district
                    phone = branch.phone
                    email = branch.email ?? ""
                    isActive = branch.isActive
                    workingHours = branch.workingHours
                } else {
                    // Default working hours
                    workingHours = (1...7).map { day in
                        Branch.WorkingHour(
                            dayOfWeek: day,
                            openTime: day == 1 ? "10:00" : "09:00",
                            closeTime: day == 1 ? "18:00" : "21:00",
                            isOpen: true
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Sections
    private var basicInfoSection: some View {
        VStack(spacing: 16) {
            Text("Temel Bilgiler")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            CustomTextField(title: "Şube Adı", text: $name, placeholder: "Kadıköy Şubesi")
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var locationSection: some View {
        VStack(spacing: 16) {
            Text("Konum")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            CustomTextField(title: "Adres", text: $address, placeholder: "Cadde, Sokak, No")
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Şehir")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    
                    Picker("Şehir", selection: $city) {
                        ForEach(cities, id: \.self) { city in
                            Text(city).tag(city)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.appGold)
                }
                
                CustomTextField(title: "İlçe", text: $district, placeholder: "Kadıköy")
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var contactSection: some View {
        VStack(spacing: 16) {
            Text("İletişim")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            CustomTextField(title: "Telefon", text: $phone, placeholder: "+90 212 345 67 89")
            CustomTextField(title: "E-posta (Opsiyonel)", text: $email, placeholder: "sube@broshub.com")
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var workingHoursSection: some View {
        VStack(spacing: 16) {
            Text("Çalışma Saatleri")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ForEach(0..<workingHours.count, id: \.self) { index in
                WorkingHourRow(workingHour: $workingHours[index])
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var statusSection: some View {
        HStack {
            Text("Durum")
                .font(.appBody())
                .foregroundColor(.appTextPrimary)
            
            Spacer()
            
            Toggle("", isOn: $isActive)
                .tint(.appGold)
            
            Text(isActive ? "Aktif" : "Pasif")
                .font(.appCaption())
                .foregroundColor(isActive ? .green : .red)
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var deleteButton: some View {
        Button(action: deleteBranch) {
            HStack {
                Image(systemName: "trash")
                Text("Şubeyi Sil")
            }
            .font(.appBody())
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.red.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Actions
    private func saveBranch() {
        isSaving = true
        
        Task {
            let branch = Branch(
                id: existingBranch?.id,
                name: name,
                address: address,
                city: city,
                district: district,
                phone: phone,
                email: email.isEmpty ? nil : email,
                location: existingBranch?.location ?? GeoPoint(latitude: 41.0, longitude: 29.0),
                workingHours: workingHours,
                isActive: isActive
            )
            
            if isEditing {
                await viewModel.updateBranch(branch)
            } else {
                await viewModel.addBranch(branch)
            }
            
            isSaving = false
            dismiss()
        }
    }
    
    private func deleteBranch() {
        guard let branch = existingBranch else { return }
        
        Task {
            await viewModel.deleteBranch(branch)
            dismiss()
        }
    }
}

// MARK: - Working Hour Row
struct WorkingHourRow: View {
    @Binding var workingHour: Branch.WorkingHour
    
    let days = ["", "Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi"]
    
    var body: some View {
        HStack {
            Text(days[workingHour.dayOfWeek])
                .font(.appCaption())
                .foregroundColor(.appTextPrimary)
                .frame(width: 80, alignment: .leading)
            
            Toggle("", isOn: Binding(
                get: { workingHour.isOpen },
                set: { newValue in
                    workingHour = Branch.WorkingHour(
                        dayOfWeek: workingHour.dayOfWeek,
                        openTime: workingHour.openTime,
                        closeTime: workingHour.closeTime,
                        isOpen: newValue
                    )
                }
            ))
            .tint(.appGold)
            .labelsHidden()
            
            if workingHour.isOpen {
                HStack(spacing: 4) {
                    TimePickerButton(time: Binding(
                        get: { workingHour.openTime },
                        set: { newValue in
                            workingHour = Branch.WorkingHour(
                                dayOfWeek: workingHour.dayOfWeek,
                                openTime: newValue,
                                closeTime: workingHour.closeTime,
                                isOpen: workingHour.isOpen
                            )
                        }
                    ))
                    
                    Text("-")
                        .foregroundColor(.appTextSecondary)
                    
                    TimePickerButton(time: Binding(
                        get: { workingHour.closeTime },
                        set: { newValue in
                            workingHour = Branch.WorkingHour(
                                dayOfWeek: workingHour.dayOfWeek,
                                openTime: workingHour.openTime,
                                closeTime: newValue,
                                isOpen: workingHour.isOpen
                            )
                        }
                    ))
                }
            } else {
                Text("Kapalı")
                    .font(.appCaption())
                    .foregroundColor(.red)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Time Picker Button
struct TimePickerButton: View {
    @Binding var time: String
    @State private var showingPicker = false
    
    var body: some View {
        Button(action: { showingPicker = true }) {
            Text(time)
                .font(.appCaption())
                .foregroundColor(.appGold)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.appGold.opacity(0.2))
                .cornerRadius(6)
        }
        .sheet(isPresented: $showingPicker) {
            TimePickerSheet(time: $time)
        }
    }
}

// MARK: - Time Picker Sheet
struct TimePickerSheet: View {
    @Binding var time: String
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationStack {
            VStack {
                DatePicker("", selection: $selectedDate, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
            }
            .navigationTitle("Saat Seç")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Tamam") {
                        let formatter = DateFormatter()
                        formatter.dateFormat = "HH:mm"
                        time = formatter.string(from: selectedDate)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                if let date = formatter.date(from: time) {
                    selectedDate = date
                }
            }
        }
        .presentationDetents([.height(300)])
    }
}

// MARK: - Admin Branches ViewModel
@MainActor
class AdminBranchesViewModel: ObservableObject {
    @Published var branches: [Branch] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let firestoreService: FirestoreServiceProtocol
    
    init(firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.firestoreService = firestoreService
    }
    
    func loadBranches() async {
        isLoading = true
        do {
            branches = try await firestoreService.fetchAllBranches()
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func addBranch(_ branch: Branch) async {
        do {
            try await firestoreService.createBranch(branch)
            await loadBranches()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func updateBranch(_ branch: Branch) async {
        do {
            try await firestoreService.updateBranch(branch)
            await loadBranches()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func deleteBranch(_ branch: Branch) async {
        guard let id = branch.id else { return }
        do {
            try await firestoreService.deleteBranch(id: id)
            await loadBranches()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    AdminBranchesView()
}

