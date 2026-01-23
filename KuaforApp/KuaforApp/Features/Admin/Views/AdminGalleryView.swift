import SwiftUI

// MARK: - Admin Gallery View
struct AdminGalleryView: View {
    @StateObject private var viewModel = AdminGalleryViewModel()
    @StateObject private var imageUploader = ImageUploadService.shared
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var showingAddSheet = false
    @State private var selectedHairStyle: HairStyle?
    init(branchId: String? = nil) {
        _viewModel = StateObject(wrappedValue: AdminGalleryViewModel(branchId: branchId))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Upload Progress
                    if imageUploader.isUploading {
                        uploadProgressView
                    }
                    
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.appGold)
                            .padding(40)
                    } else if viewModel.hairStyles.isEmpty {
                        emptyState
                    } else {
                        galleryGrid
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Galeri Yönetimi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.appGold)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddHairStyleView(viewModel: viewModel)
            }
            .sheet(item: $selectedHairStyle) { hairStyle in
                EditHairStyleView(viewModel: viewModel, hairStyle: hairStyle)
            }
            .task {
                await viewModel.loadHairStyles()
            }
        }
    }
    
    private var uploadProgressView: some View {
        HStack {
            ProgressView(value: imageUploader.uploadProgress)
                .tint(.appGold)
            
            Text("\(Int(imageUploader.uploadProgress * 100))%")
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(12)
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 50))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz galeri fotoğrafı yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Button(action: { showingAddSheet = true }) {
                HStack {
                    Image(systemName: "plus")
                    Text("Fotoğraf Ekle")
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
    
    private var galleryGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            ForEach(viewModel.hairStyles) { hairStyle in
                GalleryItemCard(hairStyle: hairStyle)
                    .onTapGesture {
                        selectedHairStyle = hairStyle
                    }
            }
        }
    }
}

// MARK: - Gallery Item Card
struct GalleryItemCard: View {
    let hairStyle: HairStyle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Image
            ZStack(alignment: .topTrailing) {
                AsyncImage(url: URL(string: hairStyle.imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.appSurfaceSecondary)
                        .overlay(
                            ProgressView()
                                .tint(.appGold)
                        )
                }
                .frame(height: 180)
                .clipped()
                .cornerRadius(12)
                
                // Featured badge
                if hairStyle.isFeatured {
                    Image(systemName: "star.fill")
                        .foregroundColor(.appGold)
                        .padding(8)
                        .background(Color.black.opacity(0.6))
                        .clipShape(Circle())
                        .padding(8)
                }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(hairStyle.name)
                    .font(.appCaption())
                    .fontWeight(.medium)
                    .foregroundColor(.appTextPrimary)
                    .lineLimit(1)
                
                Text(hairStyle.category)
                    .font(.system(size: 11))
                    .foregroundColor(.appTextSecondary)
            }
        }
    }
}

// MARK: - Add Hair Style View
struct AddHairStyleView: View {
    @ObservedObject var viewModel: AdminGalleryViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var imageUploader = ImageUploadService.shared
    
    @State private var name = ""
    @State private var category = "Modern"
    @State private var selectedImage: UIImage?
    @State private var isFeatured = false
    @State private var showingImagePicker = false
    @State private var isSaving = false
    
    let categories = ["Modern", "Klasik", "Fade", "Undercut", "Textured", "Pompadour", "Buzz Cut", "Diğer"]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Image Selection
                    imageSection
                    
                    // Details
                    detailsSection
                    
                    // Featured Toggle
                    featuredSection
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Yeni Saç Modeli")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appTextSecondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveHairStyle) {
                        if isSaving {
                            ProgressView()
                                .tint(.appGold)
                        } else {
                            Text("Kaydet")
                                .fontWeight(.semibold)
                                .foregroundColor(.appGold)
                        }
                    }
                    .disabled(name.isEmpty || selectedImage == nil || isSaving)
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(selectedImage: $selectedImage)
            }
        }
    }
    
    private var imageSection: some View {
        VStack(spacing: 12) {
            Text("Fotoğraf")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Button(action: { showingImagePicker = true }) {
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 250)
                        .clipped()
                        .cornerRadius(16)
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appSurfaceSecondary)
                        .frame(height: 250)
                        .overlay(
                            VStack(spacing: 12) {
                                Image(systemName: "photo.badge.plus")
                                    .font(.system(size: 40))
                                Text("Fotoğraf Seç")
                                    .font(.appBody())
                            }
                            .foregroundColor(.appTextTertiary)
                        )
                }
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var detailsSection: some View {
        VStack(spacing: 16) {
            Text("Detaylar")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            CustomTextField(title: "Model Adı", text: $name, placeholder: "Modern Fade")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Kategori")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                Picker("Kategori", selection: $category) {
                    ForEach(categories, id: \.self) { cat in
                        Text(cat).tag(cat)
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
    
    private var featuredSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Öne Çıkan")
                    .font(.appBody())
                    .foregroundColor(.appTextPrimary)
                
                Text("Ana sayfada gösterilir")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $isFeatured)
                .tint(.appGold)
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private func saveHairStyle() {
        guard let image = selectedImage else { return }
        
        isSaving = true
        
        Task {
            // Compress and upload image
            let resized = ImageUploadService.resizeImage(image)
            guard let data = ImageUploadService.compressImage(resized) else {
                isSaving = false
                return
            }
            
            do {
                let imageURL = try await imageUploader.uploadGalleryPhoto(imageData: data)
                
                let hairStyle = HairStyle(
                    id: nil,
                    name: name,
                    imageURL: imageURL,
                    category: category,
                    isFeatured: isFeatured,
                    sortOrder: viewModel.hairStyles.count
                )
                
                await viewModel.addHairStyle(hairStyle)
                dismiss()
            } catch {
                print("Error saving hair style: \(error)")
            }
            
            isSaving = false
        }
    }
}

// MARK: - Edit Hair Style View
struct EditHairStyleView: View {
    @ObservedObject var viewModel: AdminGalleryViewModel
    let hairStyle: HairStyle
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var category: String = ""
    @State private var isFeatured: Bool = false
    @State private var isSaving = false
    
    let categories = ["Modern", "Klasik", "Fade", "Undercut", "Textured", "Pompadour", "Buzz Cut", "Diğer"]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Current Image
                    AsyncImage(url: URL(string: hairStyle.imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.appSurfaceSecondary)
                    }
                    .frame(height: 250)
                    .clipped()
                    .cornerRadius(16)
                    .padding()
                    .background(Color.appSurface)
                    .cornerRadius(16)
                    
                    // Details
                    VStack(spacing: 16) {
                        Text("Detaylar")
                            .font(.appHeadline(16))
                            .foregroundColor(.appTextPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        CustomTextField(title: "Model Adı", text: $name, placeholder: "Modern Fade")
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Kategori")
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                            
                            Picker("Kategori", selection: $category) {
                                ForEach(categories, id: \.self) { cat in
                                    Text(cat).tag(cat)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.appGold)
                        }
                    }
                    .padding()
                    .background(Color.appSurface)
                    .cornerRadius(16)
                    
                    // Featured Toggle
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Öne Çıkan")
                                .font(.appBody())
                                .foregroundColor(.appTextPrimary)
                            
                            Text("Ana sayfada gösterilir")
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $isFeatured)
                            .tint(.appGold)
                    }
                    .padding()
                    .background(Color.appSurface)
                    .cornerRadius(16)
                    
                    // Delete Button
                    Button(action: deleteHairStyle) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Fotoğrafı Sil")
                        }
                        .font(.appBody())
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appTextSecondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: updateHairStyle) {
                        if isSaving {
                            ProgressView()
                                .tint(.appGold)
                        } else {
                            Text("Kaydet")
                                .fontWeight(.semibold)
                                .foregroundColor(.appGold)
                        }
                    }
                    .disabled(name.isEmpty || isSaving)
                }
            }
            .onAppear {
                name = hairStyle.name
                category = hairStyle.category
                isFeatured = hairStyle.isFeatured
            }
        }
    }
    
    private func updateHairStyle() {
        isSaving = true
        
        Task {
            var updated = hairStyle
            updated.name = name
            updated.category = category
            updated.isFeatured = isFeatured
            
            await viewModel.updateHairStyle(updated)
            isSaving = false
            dismiss()
        }
    }
    
    private func deleteHairStyle() {
        Task {
            await viewModel.deleteHairStyle(hairStyle)
            dismiss()
        }
    }
}

@MainActor
class AdminGalleryViewModel: ObservableObject {
    @Published var hairStyles: [HairStyle] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let db = Firestore.firestore()
    let branchId: String?
    
    init(branchId: String? = nil) {
        self.branchId = branchId
    }
    
    func loadHairStyles() async {
        isLoading = true
        do {
            let query: Query = {
                if let branchId = branchId {
                    return db.collection("hairStyles").whereField("branchId", isEqualTo: branchId)
                } else {
                    return db.collection("hairStyles")
                }
            }()
            
            let snapshot = try await query.getDocuments()
            hairStyles = snapshot.documents.compactMap { try? $0.data(as: HairStyle.self) }
                .sorted { $0.sortOrder < $1.sortOrder }
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func addHairStyle(_ hairStyle: HairStyle) async {
        do {
            let docRef = db.collection("hairStyles").document()
            var newHairStyle = hairStyle
            newHairStyle.id = docRef.documentID
            // Set branchId if in a branch context
            if let branchId = branchId {
                newHairStyle.branchId = branchId
            }
            try docRef.setData(from: newHairStyle)
            
            // Optimistic update
            self.hairStyles.append(newHairStyle)
            self.hairStyles.sort { $0.sortOrder < $1.sortOrder }
        } catch {
            self.error = error.localizedDescription
            await loadHairStyles() // Revert/Reload on error
        }
    }
    
    func updateHairStyle(_ hairStyle: HairStyle) async {
        guard let id = hairStyle.id else { return }
        do {
            try db.collection("hairStyles").document(id).setData(from: hairStyle)
            await loadHairStyles()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func deleteHairStyle(_ hairStyle: HairStyle) async {
        guard let id = hairStyle.id else { return }
        do {
            // Also delete the image from storage
            if !hairStyle.imageURL.isEmpty {
                try? await ImageUploadService.shared.deleteImage(url: hairStyle.imageURL)
            }
            try await db.collection("hairStyles").document(id).delete()
            await loadHairStyles()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

import FirebaseFirestore

#Preview {
    AdminGalleryView()
}

