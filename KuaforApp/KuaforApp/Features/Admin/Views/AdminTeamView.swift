import SwiftUI
import PhotosUI

// MARK: - Admin Team View
struct AdminTeamView: View {
    @StateObject private var viewModel: AdminTeamViewModel
    @State private var showingAddStylist = false
    @State private var selectedStylist: Stylist?
    
    init(branchId: String? = nil) {
        _viewModel = StateObject(wrappedValue: AdminTeamViewModel(branchId: branchId))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.appGold)
                            .padding(40)
                    } else if viewModel.stylists.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.stylists) { stylist in
                                AdminStylistRow(stylist: stylist)
                                    .onTapGesture {
                                        selectedStylist = stylist
                                    }
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Ekip Yönetimi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddStylist = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.appGold)
                    }
                }
            }
            .sheet(isPresented: $showingAddStylist) {
                AddEditStylistView(viewModel: viewModel)
            }
            .sheet(item: $selectedStylist) { stylist in
                AddEditStylistView(viewModel: viewModel, existingStylist: stylist)
            }
            .task {
                await viewModel.loadStylists()
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.2.slash")
                .font(.system(size: 50))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz ekip üyesi eklenmemiş")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Button(action: { showingAddStylist = true }) {
                HStack {
                    Image(systemName: "plus")
                    Text("Ekip Üyesi Ekle")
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

// MARK: - Admin Stylist Row
struct AdminStylistRow: View {
    let stylist: Stylist
    
    var body: some View {
        HStack(spacing: 16) {
            // Profile Image
            ZStack {
                Circle()
                    .fill(Color.appSurfaceSecondary)
                    .frame(width: 60, height: 60)
                
                if let imageURL = stylist.profileImageURL, !imageURL.isEmpty {
                    AsyncImage(url: URL(string: imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Image(systemName: "person.fill")
                            .foregroundColor(.appTextTertiary)
                    }
                    .frame(width: 60, height: 60)
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.appTextTertiary)
                }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(stylist.name)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Text(stylist.title)
                    .font(.appCaption())
                    .foregroundColor(.appGold)
                
                HStack {
                    Text("\(stylist.workPhotos.count) çalışma fotoğrafı")
                        .font(.system(size: 12))
                        .foregroundColor(.appTextSecondary)
                    
                    Spacer()
                    
                    Circle()
                        .fill(stylist.isActive ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    
                    Text(stylist.isActive ? "Aktif" : "Pasif")
                        .font(.system(size: 12))
                        .foregroundColor(stylist.isActive ? .green : .red)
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

// MARK: - Add/Edit Stylist View
struct AddEditStylistView: View {
    @ObservedObject var viewModel: AdminTeamViewModel
    var existingStylist: Stylist?
    
    @Environment(\.dismiss) private var dismiss
    @StateObject private var imageUploader = ImageUploadService.shared
    
    @State private var name = ""
    @State private var title = ""
    @State private var experience = ""
    @State private var bio = ""
    @State private var specialties: [String] = []
    @State private var newSpecialty = ""
    @State private var isActive = true
    
    @State private var profileImage: UIImage?
    @State private var profileImageURL: String?
    @State private var workPhotos: [String] = []
    @State private var newWorkImage: UIImage?
    
    @State private var showingProfilePicker = false
    @State private var showingWorkPicker = false
    @State private var isSaving = false
    
    var isEditing: Bool { existingStylist != nil }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Photo Section
                    profilePhotoSection
                    
                    // Basic Info
                    basicInfoSection
                    
                    // Specialties
                    specialtiesSection
                    
                    // Work Photos
                    workPhotosSection
                    
                    // Status Toggle
                    statusSection
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle(isEditing ? "Ekip Üyesi Düzenle" : "Yeni Ekip Üyesi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appTextSecondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveStylist) {
                        if isSaving {
                            ProgressView()
                                .tint(.appGold)
                        } else {
                            Text("Kaydet")
                                .fontWeight(.semibold)
                                .foregroundColor(.appGold)
                        }
                    }
                    .disabled(name.isEmpty || title.isEmpty || isSaving)
                }
            }
            .sheet(isPresented: $showingProfilePicker) {
                ImagePicker(selectedImage: $profileImage)
            }
            .sheet(isPresented: $showingWorkPicker) {
                ImagePicker(selectedImage: $newWorkImage)
            }
            .onChange(of: newWorkImage) { newImage in
                if let image = newImage {
                    uploadWorkPhoto(image)
                    newWorkImage = nil
                }
            }
            .onAppear {
                if let stylist = existingStylist {
                    name = stylist.name
                    title = stylist.title
                    experience = stylist.experience ?? ""
                    bio = stylist.bio ?? ""
                    specialties = stylist.specialties
                    isActive = stylist.isActive
                    profileImageURL = stylist.profileImageURL
                    workPhotos = stylist.workPhotos
                }
            }
        }
    }
    
    // MARK: - Profile Photo Section
    private var profilePhotoSection: some View {
        VStack(spacing: 12) {
            Text("Profil Fotoğrafı")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Button(action: { showingProfilePicker = true }) {
                ZStack {
                    Circle()
                        .fill(Color.appSurfaceSecondary)
                        .frame(width: 120, height: 120)
                    
                    if let image = profileImage {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                    } else if let url = profileImageURL, !url.isEmpty {
                        AsyncImage(url: URL(string: url)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            ProgressView()
                                .tint(.appGold)
                        }
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 30))
                            Text("Fotoğraf Ekle")
                                .font(.appCaption())
                        }
                        .foregroundColor(.appTextTertiary)
                    }
                    
                    // Edit overlay
                    Circle()
                        .stroke(Color.appGold, lineWidth: 3)
                        .frame(width: 124, height: 124)
                }
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        VStack(spacing: 16) {
            Text("Temel Bilgiler")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                CustomTextField(title: "İsim", text: $name, placeholder: "Ahmet Yılmaz")
                CustomTextField(title: "Ünvan", text: $title, placeholder: "Kıdemli Stilist")
                CustomTextField(title: "Deneyim", text: $experience, placeholder: "10 yıl deneyim")
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Hakkında")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    
                    TextEditor(text: $bio)
                        .frame(height: 100)
                        .padding(8)
                        .background(Color.appSurfaceSecondary)
                        .cornerRadius(8)
                        .foregroundColor(.appTextPrimary)
                }
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Specialties Section
    private var specialtiesSection: some View {
        VStack(spacing: 16) {
            Text("Uzmanlık Alanları")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Current specialties
            if !specialties.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(specialties, id: \.self) { specialty in
                        HStack(spacing: 4) {
                            Text(specialty)
                                .font(.appCaption())
                            
                            Button(action: {
                                specialties.removeAll { $0 == specialty }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 14))
                            }
                        }
                        .foregroundColor(.appTextPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.appGold.opacity(0.2))
                        .cornerRadius(20)
                    }
                }
            }
            
            // Add new specialty
            HStack {
                TextField("Yeni uzmanlık ekle", text: $newSpecialty)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(12)
                    .background(Color.appSurfaceSecondary)
                    .cornerRadius(8)
                    .foregroundColor(.appTextPrimary)
                
                Button(action: addSpecialty) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.appGold)
                }
                .disabled(newSpecialty.isEmpty)
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Work Photos Section
    private var workPhotosSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Çalışma Fotoğrafları")
                    .font(.appHeadline(16))
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Button(action: { showingWorkPicker = true }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("Ekle")
                    }
                    .font(.appCaption())
                    .foregroundColor(.appGold)
                }
            }
            
            if imageUploader.isUploading {
                HStack {
                    ProgressView()
                        .tint(.appGold)
                    Text("Yükleniyor...")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            if workPhotos.isEmpty {
                Text("Henüz çalışma fotoğrafı eklenmemiş")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                    .padding()
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(workPhotos, id: \.self) { photoURL in
                        ZStack(alignment: .topTrailing) {
                            AsyncImage(url: URL(string: photoURL)) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.appSurfaceSecondary)
                                    .overlay(ProgressView().tint(.appGold))
                            }
                            .frame(height: 100)
                            .clipped()
                            .cornerRadius(8)
                            
                            Button(action: {
                                workPhotos.removeAll { $0 == photoURL }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.red)
                                    .background(Circle().fill(.white))
                            }
                            .padding(4)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    // MARK: - Status Section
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
    
    // MARK: - Actions
    private func addSpecialty() {
        guard !newSpecialty.isEmpty else { return }
        specialties.append(newSpecialty)
        newSpecialty = ""
    }
    
    private func uploadWorkPhoto(_ image: UIImage) {
        let resized = ImageUploadService.resizeImage(image)
        guard let data = ImageUploadService.compressImage(resized) else { return }
        
        Task {
            do {
                let stylistId = existingStylist?.id ?? UUID().uuidString
                let url = try await imageUploader.uploadStylistWork(stylistId: stylistId, imageData: data)
                workPhotos.append(url)
            } catch {
                print("Error uploading work photo: \(error)")
            }
        }
    }
    
    private func saveStylist() {
        isSaving = true
        
        Task {
            // Upload profile photo if changed
            var finalProfileURL = profileImageURL
            if let profileImage = profileImage {
                let resized = ImageUploadService.resizeImage(profileImage)
                if let data = ImageUploadService.compressImage(resized) {
                    let stylistId = existingStylist?.id ?? UUID().uuidString
                    finalProfileURL = try? await imageUploader.uploadStylistPhoto(stylistId: stylistId, imageData: data)
                }
            }
            
            let stylist = Stylist(
                id: existingStylist?.id,
                name: name,
                title: title,
                experience: experience.isEmpty ? nil : experience,
                bio: bio.isEmpty ? nil : bio,
                profileImageURL: finalProfileURL,
                specialties: specialties,
                workPhotos: workPhotos,
                branchId: existingStylist?.branchId ?? viewModel.branchId, // Use existing or inherited branchId
                isActive: isActive,
                sortOrder: existingStylist?.sortOrder ?? viewModel.stylists.count
            )
            
            if isEditing {
                await viewModel.updateStylist(stylist)
            } else {
                await viewModel.addStylist(stylist)
            }
            
            isSaving = false
            dismiss()
        }
    }
}

// MARK: - Custom Text Field
struct CustomTextField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .padding(12)
                .background(Color.appSurfaceSecondary)
                .cornerRadius(8)
                .foregroundColor(.appTextPrimary)
        }
    }
}

// MARK: - Admin Team ViewModel
@MainActor
class AdminTeamViewModel: ObservableObject {
    @Published var stylists: [Stylist] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let firestoreService: FirestoreServiceProtocol
    let branchId: String?
    
    init(branchId: String? = nil, firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.branchId = branchId
        self.firestoreService = firestoreService
    }
    
    func loadStylists() async {
        isLoading = true
        do {
            if let branchId = branchId {
                stylists = try await firestoreService.fetchStylists(forBranch: branchId)
            } else {
                stylists = try await firestoreService.fetchStylists()
            }
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func addStylist(_ stylist: Stylist) async {
        var newStylist = stylist
        // If we are in a branch context, force the branchId
        if let branchId = branchId {
            newStylist.branchId = branchId
        }
        
        do {
            let id = try await firestoreService.createStylist(newStylist)
            
            // Optimistic update
            var createdStylist = newStylist
            createdStylist.id = id
            self.stylists.append(createdStylist)
            self.stylists.sort { $0.sortOrder < $1.sortOrder }
        } catch {
            self.error = error.localizedDescription
            await loadStylists() // Revert/Reload on error
        }
    }
    
    func updateStylist(_ stylist: Stylist) async {
        do {
            try await firestoreService.updateStylist(stylist)
            await loadStylists()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func deleteStylist(_ stylist: Stylist) async {
        guard let id = stylist.id else { return }
        do {
            try await firestoreService.deleteStylist(id: id)
            await loadStylists()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    AdminTeamView()
}

