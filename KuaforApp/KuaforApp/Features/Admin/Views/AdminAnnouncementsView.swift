import SwiftUI
import FirebaseFirestore

// MARK: - Admin Announcements View
struct AdminAnnouncementsView: View {
    @StateObject private var viewModel: AdminAnnouncementsViewModel
    @State private var showingAddAnnouncement = false
    @State private var selectedAnnouncement: Announcement?
    
    init(branchId: String? = nil) {
        _viewModel = StateObject(wrappedValue: AdminAnnouncementsViewModel(branchId: branchId))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.appGold)
                            .padding(40)
                    } else if viewModel.announcements.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.announcements) { announcement in
                                AnnouncementAdminCard(announcement: announcement)
                                    .onTapGesture {
                                        selectedAnnouncement = announcement
                                    }
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Duyurular")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddAnnouncement = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.appGold)
                    }
                }
            }
            .sheet(isPresented: $showingAddAnnouncement) {
                AddEditAnnouncementView(viewModel: viewModel)
            }
            .sheet(item: $selectedAnnouncement) { announcement in
                AddEditAnnouncementView(viewModel: viewModel, existingAnnouncement: announcement)
            }
            .task {
                await viewModel.loadAnnouncements()
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "megaphone")
                .font(.system(size: 50))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz duyuru yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Button(action: { showingAddAnnouncement = true }) {
                HStack {
                    Image(systemName: "plus")
                    Text("Duyuru Ekle")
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

// MARK: - Announcement Admin Card
struct AnnouncementAdminCard: View {
    let announcement: Announcement
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                // Type Icon
                Image(systemName: announcement.type.icon)
                    .font(.system(size: 20))
                    .foregroundColor(announcement.type.color)
                    .frame(width: 40, height: 40)
                    .background(announcement.type.color.opacity(0.2))
                    .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(announcement.title)
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.appTextPrimary)
                    
                    Text(announcement.type.displayName)
                        .font(.appCaption())
                        .foregroundColor(announcement.type.color)
                }
                
                Spacer()
                
                // Status
                VStack(alignment: .trailing, spacing: 4) {
                    Circle()
                        .fill(announcement.isActive ? Color.green : Color.red)
                        .frame(width: 10, height: 10)
                    
                    Text(announcement.isActive ? "Aktif" : "Pasif")
                        .font(.system(size: 11))
                        .foregroundColor(announcement.isActive ? .green : .red)
                }
            }
            
            Text(announcement.message)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
                .lineLimit(2)
            
            // Date Range
            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 12))
                
                Text("\(announcement.startDate.formatted(date: .abbreviated, time: .omitted))\(announcement.endDate.map { " - \($0.formatted(date: .abbreviated, time: .omitted))" } ?? "")")
                    .font(.system(size: 12))
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
            }
            .foregroundColor(.appTextTertiary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

// MARK: - Add/Edit Announcement View
struct AddEditAnnouncementView: View {
    @ObservedObject var viewModel: AdminAnnouncementsViewModel
    var existingAnnouncement: Announcement?
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var message = ""
    @State private var type: Announcement.AnnouncementType = .info
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(7 * 24 * 60 * 60) // 1 week
    @State private var isActive = true
    @State private var actionURL = ""
    
    @State private var isSaving = false
    
    var isEditing: Bool { existingAnnouncement != nil }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Content
                    contentSection
                    
                    // Type
                    typeSection
                    
                    // Date Range
                    dateSection
                    
                    // Action URL (Optional)
                    actionSection
                    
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
            .navigationTitle(isEditing ? "Duyuru Düzenle" : "Yeni Duyuru")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appTextSecondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveAnnouncement) {
                        if isSaving {
                            ProgressView()
                                .tint(.appGold)
                        } else {
                            Text("Kaydet")
                                .fontWeight(.semibold)
                                .foregroundColor(.appGold)
                        }
                    }
                    .disabled(title.isEmpty || message.isEmpty || isSaving)
                }
            }
            .onAppear {
                if let announcement = existingAnnouncement {
                    title = announcement.title
                    message = announcement.message
                    type = announcement.type
                    startDate = announcement.startDate
                    endDate = announcement.endDate ?? Date().addingTimeInterval(7 * 24 * 60 * 60)
                    isActive = announcement.isActive
                    actionURL = announcement.actionURL ?? ""
                }
            }
        }
    }
    
    // MARK: - Sections
    private var contentSection: some View {
        VStack(spacing: 16) {
            Text("İçerik")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            CustomTextField(title: "Başlık", text: $title, placeholder: "Yılbaşı Kampanyası!")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Mesaj")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                
                TextEditor(text: $message)
                    .frame(height: 100)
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
    
    private var typeSection: some View {
        VStack(spacing: 16) {
            Text("Duyuru Tipi")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(Announcement.AnnouncementType.allCases, id: \.self) { announcementType in
                    TypeSelectionCard(
                        type: announcementType,
                        isSelected: type == announcementType
                    ) {
                        type = announcementType
                    }
                }
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var dateSection: some View {
        VStack(spacing: 16) {
            Text("Yayın Tarihi")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Başlangıç")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    
                    DatePicker("", selection: $startDate, displayedComponents: .date)
                        .labelsHidden()
                        .tint(.appGold)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Bitiş")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    
                    DatePicker("", selection: $endDate, in: startDate..., displayedComponents: .date)
                        .labelsHidden()
                        .tint(.appGold)
                }
            }
        }
        .padding()
        .background(Color.appSurface)
        .cornerRadius(16)
    }
    
    private var actionSection: some View {
        VStack(spacing: 16) {
            Text("Aksiyon (Opsiyonel)")
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            CustomTextField(title: "URL veya Sayfa", text: $actionURL, placeholder: "https://... veya booking")
            
            Text("Duyuruya tıklandığında açılacak sayfa veya link")
                .font(.system(size: 12))
                .foregroundColor(.appTextTertiary)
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
        Button(action: deleteAnnouncement) {
            HStack {
                Image(systemName: "trash")
                Text("Duyuruyu Sil")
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
    private func saveAnnouncement() {
        isSaving = true
        
        Task {
            let announcement = Announcement(
                id: existingAnnouncement?.id,
                title: title,
                message: message,
                type: type,
                actionURL: actionURL.isEmpty ? nil as String? : actionURL,
                isActive: isActive,
                startDate: startDate,
                endDate: endDate,
                createdAt: existingAnnouncement?.createdAt ?? Date()
            )
            
            if isEditing {
                await viewModel.updateAnnouncement(announcement)
            } else {
                await viewModel.addAnnouncement(announcement)
            }
            
            isSaving = false
            dismiss()
        }
    }
    
    private func deleteAnnouncement() {
        guard let announcement = existingAnnouncement else { return }
        
        Task {
            await viewModel.deleteAnnouncement(announcement)
            dismiss()
        }
    }
}

// MARK: - Type Selection Card
struct TypeSelectionCard: View {
    let type: Announcement.AnnouncementType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: type.icon)
                    .font(.system(size: 20))
                    .foregroundColor(type.color)
                
                Text(type.displayName)
                    .font(.appCaption())
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.appGold)
                }
            }
            .padding(12)
            .background(isSelected ? Color.appGold.opacity(0.15) : Color.appSurfaceSecondary)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.appGold : Color.clear, lineWidth: 2)
            )
        }
    }
}

@MainActor
class AdminAnnouncementsViewModel: ObservableObject {
    @Published var announcements: [Announcement] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let db = Firestore.firestore()
    let branchId: String?
    
    init(branchId: String? = nil) {
        self.branchId = branchId
    }
    
    func loadAnnouncements() async {
        isLoading = true
        do {
            let query: Query = {
                var q = db.collection("announcements")
                if let branchId = branchId {
                    return q.whereField("branchId", isEqualTo: branchId)
                }
                return q
            }()
            
            let snapshot = try await query
                .order(by: "createdAt", descending: true)
                .getDocuments()
            
            announcements = snapshot.documents.compactMap { try? $0.data(as: Announcement.self) }
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
    
    func addAnnouncement(_ announcement: Announcement) async {
        do {
            let docRef = db.collection("announcements").document()
            var newAnnouncement = announcement
            newAnnouncement.id = docRef.documentID
            // Set branchId if in a branch context
            if let branchId = branchId {
                newAnnouncement.branchId = branchId
            }
            try docRef.setData(from: newAnnouncement)
            await loadAnnouncements()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func updateAnnouncement(_ announcement: Announcement) async {
        guard let id = announcement.id else { return }
        do {
            try db.collection("announcements").document(id).setData(from: announcement)
            await loadAnnouncements()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    func deleteAnnouncement(_ announcement: Announcement) async {
        guard let id = announcement.id else { return }
        do {
            try await db.collection("announcements").document(id).delete()
            await loadAnnouncements()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    AdminAnnouncementsView()
}

