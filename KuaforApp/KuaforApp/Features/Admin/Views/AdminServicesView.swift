import SwiftUI

// MARK: - Admin Services View
struct AdminServicesView: View {
    @StateObject private var viewModel: AdminServicesViewModel
    @State private var showingAddService = false
    @State private var selectedService: Service?
    
    init(branchId: String? = nil) {
        _viewModel = StateObject(wrappedValue: AdminServicesViewModel(branchId: branchId))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.appGold)
                            .padding(40)
                    } else if viewModel.services.isEmpty {
                        emptyState
                    } else {
                        // Group by category
                        ForEach(AppConstants.ServiceCategory.allCases, id: \.self) { category in
                            let categoryServices = viewModel.services.filter { $0.category == category }
                            if !categoryServices.isEmpty {
                                categorySection(category: category, services: categoryServices)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Hizmet Yönetimi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddService = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.appGold)
                    }
                }
            }
            .sheet(isPresented: $showingAddService) {
                AddEditServiceView(viewModel: viewModel)
            }
            .sheet(item: $selectedService) { service in
                AddEditServiceView(viewModel: viewModel, existingService: service)
            }
            .task {
                await viewModel.loadServices()
            }
        }
    }
    
    private func categorySection(category: AppConstants.ServiceCategory, services: [Service]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(category.displayName)
                .font(.appHeadline(16))
                .foregroundColor(.appGold)
            
            LazyVStack(spacing: 8) {
                ForEach(services) { service in
                    AdminServiceRow(service: service)
                        .onTapGesture {
                            selectedService = service
                        }
                }
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "scissors")
                .font(.system(size: 50))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz hizmet eklenmemiş")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Button(action: { showingAddService = true }) {
                HStack {
                    Image(systemName: "plus")
                    Text("Hizmet Ekle")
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

// MARK: - Admin Service Row
struct AdminServiceRow: View {
    let service: Service
    
    var body: some View {
        HStack(spacing: 12) {
            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(service.name)
                        .font(.appBody())
                        .fontWeight(.medium)
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    Text(service.formattedPrice)
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.appGold)
                }
                
                HStack {
                    Image(systemName: "clock")
                        .font(.system(size: 12))
                    Text("\(service.durationMinutes) dk")
                        .font(.appCaption())
                    
                    Spacer()
                    
                    Circle()
                        .fill(service.isActive ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    
                    Text(service.isActive ? "Aktif" : "Pasif")
                        .font(.system(size: 12))
                        .foregroundColor(service.isActive ? .green : .red)
                }
                .foregroundColor(.appTextSecondary)
            }
            
            Image(systemName: "chevron.right")
                .foregroundColor(.appTextTertiary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

// MARK: - Add/Edit Service View
struct AddEditServiceView: View {
    @ObservedObject var viewModel: AdminServicesViewModel
    var existingService: Service?
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var category: AppConstants.ServiceCategory = .haircut
    @State private var durationMinutes = 30
    @State private var priceText = ""
    @State private var description = ""
    @State private var isActive = true
    @State private var sortOrder = 0
    
    @State private var isSaving = false
    
    var isEditing: Bool { existingService != nil }
    
    let durations = [15, 20, 30, 45, 60, 90, 120]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Basic Info
                    basicInfoSection
                    
                    // Category & Duration
                    categorySection
                    
                    // Pricing
                    pricingSection
                    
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
            .navigationTitle(isEditing ? "Hizmet Düzenle" : "Yeni Hizmet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appTextSecondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveService) {
                        if isSaving {
                            ProgressView()
                                .tint(.appGold)
                        } else {
                            Text("Kaydet")
                                .fontWeight(.semibold)
                                .foregroundColor(.appGold)
                        }
                    }
                    .disabled(name.isEmpty || priceText.isEmpty || isSaving)
                }
            }
            .onAppear {
                if let service = existingService {
                    name = service.name
                    category = service.category
                    durationMinutes = service.durationMinutes
                    priceText = String(format: "%.2f", Double(service.priceInCents) / 100)
                    description = service.description ?? ""
                    isActive = service.isActive
                    sortOrder = service.sortOrder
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
            
            CustomTextField(title: "Hizmet Adı", text: $name, placeholder: "Erkek Saç Kesimi")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Açıklama (Opsiyonel)")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                TextEditor(text: $description)
                    .frame(height: 80)
                    .padding(8)
                    .background(Color.appSurfaceSecondary)
                    .cornerRadius(8)
                    .foregroundColor(.appTextPrimary)
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var categorySection: some View {
        VStack(spacing: 16) {
            Text("Kategori & Süre")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Kategori")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                Picker("Kategori", selection: $category) {
                    ForEach(AppConstants.ServiceCategory.allCases, id: \.self) { cat in
                        Text(cat.displayName).tag(cat)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Süre")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                Picker("Süre", selection: $durationMinutes) {
                    ForEach(durations, id: \.self) { duration in
                        Text("\(duration) dakika").tag(duration)
                    }
                }
                .pickerStyle(.menu)
                .tint(.appGold)
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var pricingSection: some View {
        VStack(spacing: 16) {
            Text("Fiyatlandırma")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Fiyat (₺)")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                HStack {
                    TextField("0.00", text: $priceText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(PlainTextFieldStyle())
                        .padding(12)
                        .background(Color.appSurfaceSecondary)
                        .cornerRadius(8)
                        .foregroundColor(.appTextPrimary)
                    
                    Text("₺")
                        .font(.appHeadline(18))
                        .foregroundColor(.appGold)
                }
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
        Button(action: deleteService) {
            HStack {
                Image(systemName: "trash")
                Text("Hizmeti Sil")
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
    private func saveService() {
        guard let price = Double(priceText.replacingOccurrences(of: ",", with: ".")) else { return }
        
        isSaving = true
        
        Task {
            let service = Service(
                id: existingService?.id,
                name: name,
                description: (description.isEmpty ? nil as String? : description) ?? "",
                category: category,
                durationMinutes: durationMinutes,
                priceInCents: Int(price * 100),
                imageURL: existingService?.imageURL,
                branchId: existingService?.branchId ?? viewModel.branchId,
                isActive: isActive,
                sortOrder: sortOrder
            )
            
            if isEditing {
                await viewModel.updateService(service)
            } else {
                await viewModel.addService(service)
            }
            
            isSaving = false
            dismiss()
        }
    }
    
    private func deleteService() {
        guard let service = existingService else { return }
        
        Task {
            await viewModel.deleteService(service)
            dismiss()
        }
    }
}

// MARK: - Admin Services ViewModel
@MainActor
class AdminServicesViewModel: ObservableObject {
    @Published var services: [Service] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let firestoreService: FirestoreServiceProtocol
    let branchId: String?
    
    init(branchId: String? = nil, firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.branchId = branchId
        self.firestoreService = firestoreService
    }
    
    func loadServices() async {
        isLoading = true
        do {
            if let branchId = branchId {
                services = try await firestoreService.fetchServices(forBranch: branchId)
            } else {
                services = try await firestoreService.fetchAllServices()
            }
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func addService(_ service: Service) async {
        var newService = service
        // Force branchId if in a branch context
        if let branchId = branchId {
            newService.branchId = branchId
        }
        
        do {
            try await FirestoreService.shared.createService(newService)
            await loadServices()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func updateService(_ service: Service) async {
        do {
            try await FirestoreService.shared.updateService(service)
            await loadServices()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func deleteService(_ service: Service) async {
        guard let id = service.id else { return }
        do {
            try await FirestoreService.shared.deleteService(id: id)
            await loadServices()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    AdminServicesView()
}

