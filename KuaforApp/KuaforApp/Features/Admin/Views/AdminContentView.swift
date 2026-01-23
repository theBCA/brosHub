import SwiftUI

// MARK: - Admin Content View
struct AdminContentView: View {
    let branchId: String?
    @State private var selectedTab: ContentTab = .articles
    
    init(branchId: String? = nil) {
        self.branchId = branchId
    }
    
    enum ContentTab: String, CaseIterable {
        case articles = "Makaleler"
        case gallery = "Galeri"
        case announcements = "Duyurular"
    }
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Tab selector
                tabSelector
                
                // Content based on tab
                TabView(selection: $selectedTab) {
                    AdminArticlesTab()
                        .tag(ContentTab.articles)
                    
                    AdminGalleryTab(branchId: branchId)
                        .tag(ContentTab.gallery)
                    
                    AdminAnnouncementsTab(branchId: branchId)
                        .tag(ContentTab.announcements)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .navigationTitle("İçerik Yönetimi")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Tab Selector
    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(ContentTab.allCases, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    Text(tab.rawValue)
                        .font(.appBody(14))
                        .fontWeight(selectedTab == tab ? .semibold : .regular)
                        .foregroundColor(selectedTab == tab ? .appGold : .appTextSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .overlay(
                    Rectangle()
                        .fill(selectedTab == tab ? Color.appGold : Color.clear)
                        .frame(height: 2),
                    alignment: .bottom
                )
            }
        }
        .background(Color.appSurface)
    }
}

// MARK: - Admin Articles Tab
struct AdminArticlesTab: View {
    @StateObject private var viewModel = AdminArticlesViewModel()
    @State private var showAddSheet = false
    
    var body: some View {
        ZStack {
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
            } else if viewModel.articles.isEmpty {
                emptyState
            } else {
                articlesList
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddSheet = true }) {
                    Image(systemName: "plus")
                        .foregroundColor(.appGold)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddArticleView { newArticle in
                Task {
                    await viewModel.createArticle(newArticle)
                }
            }
        }
        .task {
            await viewModel.loadArticles()
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz makale yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Button(action: { showAddSheet = true }) {
                Text("Makale Ekle")
                    .font(.appBody())
                    .foregroundColor(.appGold)
            }
        }
    }
    
    private var articlesList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.articles) { article in
                    AdminContentRow(
                        title: article.title,
                        subtitle: article.shortSummary,
                        date: article.publishedAt,
                        isPublished: article.isPublished
                    )
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Admin Gallery Tab
struct AdminGalleryTab: View {
    @StateObject private var viewModel: AdminGalleryViewModel
    @State private var showAddSheet = false
    
    init(branchId: String? = nil) {
        _viewModel = StateObject(wrappedValue: AdminGalleryViewModel(branchId: branchId))
    }
    
    var body: some View {
        ZStack {
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
            } else if viewModel.hairStyles.isEmpty {
                emptyState
            } else {
                galleryGrid
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddSheet = true }) {
                    Image(systemName: "plus")
                        .foregroundColor(.appGold)
                }
            }
        }
        .task {
            await viewModel.loadHairStyles()
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz model yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Button(action: { showAddSheet = true }) {
                Text("Model Ekle")
                    .font(.appBody())
                    .foregroundColor(.appGold)
            }
        }
    }
    
    private var galleryGrid: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8)
            ], spacing: 8) {
                ForEach(viewModel.hairStyles) { style in
                    GalleryItemView(style: style)
                }
            }
            .padding(8)
        }
    }
}

// MARK: - Admin Announcements Tab
struct AdminAnnouncementsTab: View {
    @StateObject private var viewModel: AdminAnnouncementsViewModel
    @State private var showAddSheet = false
    
    init(branchId: String? = nil) {
        _viewModel = StateObject(wrappedValue: AdminAnnouncementsViewModel(branchId: branchId))
    }
    
    var body: some View {
        ZStack {
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
            } else if viewModel.announcements.isEmpty {
                emptyState
            } else {
                announcementsList
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddSheet = true }) {
                    Image(systemName: "plus")
                        .foregroundColor(.appGold)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddAnnouncementView { newAnnouncement in
                Task {
                    await viewModel.addAnnouncement(newAnnouncement)
                }
            }
        }
        .task {
            await viewModel.loadAnnouncements()
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "megaphone")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz duyuru yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
            
            Button(action: { showAddSheet = true }) {
                Text("Duyuru Oluştur")
                    .font(.appBody())
                    .foregroundColor(.appGold)
            }
        }
    }
    
    private var announcementsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.announcements) { announcement in
                    AdminAnnouncementRow(announcement: announcement)
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Admin Content Row
struct AdminContentRow: View {
    let title: String
    let subtitle: String
    let date: Date?
    let isPublished: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                    .lineLimit(1)
                
                Text(subtitle)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(1)
                
                if let date = date {
                    Text(Formatters.shortDateFormatter.string(from: date))
                        .font(.system(size: 10))
                        .foregroundColor(.appTextTertiary)
                }
            }
            
            Spacer()
            
            // Status indicator
            Circle()
                .fill(isPublished ? Color.green : Color.orange)
                .frame(width: 10, height: 10)
            
            Image(systemName: "chevron.right")
                .foregroundColor(.appTextTertiary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

// MARK: - Admin Announcement Row
struct AdminAnnouncementRow: View {
    let announcement: Announcement
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(announcement.title)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Circle()
                    .fill(announcement.isCurrentlyActive ? Color.green : Color.gray)
                    .frame(width: 10, height: 10)
            }
            
            Text(announcement.message)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
                .lineLimit(2)
            
            HStack {
                Text("Başlangıç: \(Formatters.shortDateFormatter.string(from: announcement.startDate))")
                    .font(.system(size: 10))
                    .foregroundColor(.appTextTertiary)
                
                if let endDate = announcement.endDate {
                    Text("• Bitiş: \(Formatters.shortDateFormatter.string(from: endDate))")
                        .font(.system(size: 10))
                        .foregroundColor(.appTextTertiary)
                }
            }
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(12)
    }
}

// MARK: - Add Article View
struct AddArticleView: View {
    let onCreate: (Content) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var bodyText = ""
    @State private var summary = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Başlık") {
                    TextField("Makale başlığı", text: $title)
                }
                
                Section("Özet") {
                    TextField("Kısa özet", text: $summary)
                }
                
                Section("İçerik") {
                    TextEditor(text: $bodyText)
                        .frame(minHeight: 200)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle("Yeni Makale")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appGold)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kaydet") {
                        let article = Content(
                            type: .article,
                            title: title,
                            body: bodyText,
                            summary: summary,
                            isPublished: true,
                            publishedAt: Date()
                        )
                        onCreate(article)
                        dismiss()
                    }
                    .foregroundColor(.appGold)
                    .disabled(title.isEmpty || bodyText.isEmpty)
                }
            }
        }
    }
}

// MARK: - Add Announcement View
struct AddAnnouncementView: View {
    let onCreate: (Announcement) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var message = ""
    @State private var startDate = Date()
    @State private var endDate = Date().adding(days: 7)
    @State private var hasEndDate = true
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Başlık") {
                    TextField("Duyuru başlığı", text: $title)
                }
                
                Section("Mesaj") {
                    TextEditor(text: $message)
                        .frame(minHeight: 100)
                }
                
                Section("Tarih Aralığı") {
                    DatePicker("Başlangıç", selection: $startDate, displayedComponents: .date)
                    
                    Toggle("Bitiş tarihi var", isOn: $hasEndDate)
                    
                    if hasEndDate {
                        DatePicker("Bitiş", selection: $endDate, in: startDate..., displayedComponents: .date)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle("Yeni Duyuru")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                        .foregroundColor(.appGold)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Yayınla") {
                        let announcement = Announcement(
                            title: title,
                            message: message,
                            startDate: startDate,
                            endDate: hasEndDate ? endDate : nil
                        )
                        onCreate(announcement)
                        dismiss()
                    }
                    .foregroundColor(.appGold)
                    .disabled(title.isEmpty || message.isEmpty)
                }
            }
        }
    }
}

// MARK: - ViewModels
@MainActor
class AdminArticlesViewModel: ObservableObject {
    @Published var articles: [Content] = []
    @Published var isLoading = false
    
    private let firestoreService = FirestoreService.shared
    
    func loadArticles() async {
        isLoading = true
        
        do {
            articles = try await firestoreService.fetchArticles(limit: 100)
        } catch {
            print("Error loading articles: \(error)")
        }
        
        isLoading = false
    }
    
    func createArticle(_ article: Content) async {
        do {
            _ = try await firestoreService.createContent(article)
            await loadArticles()
        } catch {
            print("Error creating article: \(error)")
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        AdminContentView()
    }
}

