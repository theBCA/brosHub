import SwiftUI

// MARK: - Articles View
struct ArticlesView: View {
    @StateObject private var viewModel = ArticlesViewModel()
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
            } else if viewModel.articles.isEmpty {
                emptyStateView
            } else {
                articlesList
            }
        }
        .navigationTitle("Makaleler")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadArticles()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "newspaper")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz makale yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
        }
    }
    
    private var articlesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Featured article
                if let featured = viewModel.articles.first(where: { $0.isFeatured }) {
                    NavigationLink(destination: ArticleDetailView(content: featured)) {
                        FeaturedArticleCard(article: featured)
                    }
                }
                
                // Other articles
                ForEach(viewModel.articles.filter { !$0.isFeatured }) { article in
                    NavigationLink(destination: ArticleDetailView(content: article)) {
                        ArticleCard(article: article)
                    }
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Featured Article Card
struct FeaturedArticleCard: View {
    let article: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Image
            if let imageURL = article.displayImageURL {
                AsyncImage(url: URL(string: imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.appSurfaceSecondary)
                }
                .frame(height: 200)
                .clipped()
                .cornerRadius(12)
            }
            
            // Featured badge
            Text("ÖNE ÇIKAN")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.black)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.appGold)
                .cornerRadius(4)
            
            // Title
            Text(article.title)
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
                .lineLimit(2)
            
            // Summary
            Text(article.shortSummary)
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .lineLimit(2)
            
            // Meta info
            HStack {
                if let date = article.publishedAt {
                    Text(Formatters.shortDateFormatter.string(from: date))
                        .font(.appCaption())
                        .foregroundColor(.appTextTertiary)
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "eye")
                    Text("\(article.viewCount)")
                }
                .font(.appCaption())
                .foregroundColor(.appTextTertiary)
            }
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Article Card
struct ArticleCard: View {
    let article: Content
    
    var body: some View {
        HStack(spacing: 12) {
            // Image
            if let imageURL = article.displayImageURL {
                AsyncImage(url: URL(string: imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.appSurfaceSecondary)
                }
                .frame(width: 100, height: 100)
                .clipped()
                .cornerRadius(12)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text(article.title)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                    .lineLimit(2)
                
                Text(article.shortSummary)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(2)
                
                HStack {
                    if let date = article.publishedAt {
                        Text(Formatters.shortDateFormatter.string(from: date))
                            .font(.system(size: 10))
                            .foregroundColor(.appTextTertiary)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 2) {
                        Image(systemName: "eye")
                        Text("\(article.viewCount)")
                    }
                    .font(.system(size: 10))
                    .foregroundColor(.appTextTertiary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.appTextTertiary)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Article Detail View
struct ArticleDetailView: View {
    let content: Content
    @StateObject private var viewModel: ArticleDetailViewModel
    
    init(content: Content) {
        self.content = content
        _viewModel = StateObject(wrappedValue: ArticleDetailViewModel(content: content))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Image
                if let imageURL = content.displayImageURL {
                    AsyncImage(url: URL(string: imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.appSurfaceSecondary)
                    }
                    .frame(height: 250)
                    .clipped()
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    // Title
                    Text(content.title)
                        .font(.appTitle(24))
                        .foregroundColor(.appTextPrimary)
                    
                    // Meta
                    HStack {
                        if let author = content.authorName {
                            Text(author)
                                .font(.appCaption())
                                .foregroundColor(.appGold)
                        }
                        
                        if let date = content.publishedAt {
                            Text("•")
                                .foregroundColor(.appTextTertiary)
                            
                            Text(Formatters.dateFormatter.string(from: date))
                                .font(.appCaption())
                                .foregroundColor(.appTextTertiary)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "eye")
                            Text("\(content.viewCount)")
                        }
                        .font(.appCaption())
                        .foregroundColor(.appTextTertiary)
                    }
                    
                    // Tags
                    if !content.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(content.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.system(size: 11))
                                        .foregroundColor(.appTextSecondary)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color.appSurface)
                                        .cornerRadius(12)
                                }
                            }
                        }
                    }
                    
                    Divider()
                        .background(Color.appTextTertiary)
                    
                    // Body
                    Text(content.body)
                        .font(.appBody())
                        .foregroundColor(.appTextPrimary)
                        .lineSpacing(6)
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 32)
        }
        .background(Color.appBackground)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.incrementViewCount()
        }
    }
}

// MARK: - ViewModels
@MainActor
class ArticlesViewModel: ObservableObject {
    @Published var articles: [Content] = []
    @Published var isLoading = false
    
    private let firestoreService = FirestoreService.shared
    
    func loadArticles() async {
        isLoading = true
        
        do {
            articles = try await firestoreService.fetchArticles(limit: 20)
        } catch {
            print("Error loading articles: \(error)")
        }
        
        isLoading = false
    }
}

@MainActor
class ArticleDetailViewModel: ObservableObject {
    let content: Content
    
    private let firestoreService = FirestoreService.shared
    
    init(content: Content) {
        self.content = content
    }
    
    func incrementViewCount() async {
        guard let contentId = content.id else { return }
        
        do {
            try await firestoreService.incrementContentViewCount(contentId: contentId)
        } catch {
            print("Error incrementing view count: \(error)")
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ArticlesView()
    }
}

