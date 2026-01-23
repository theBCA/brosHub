import SwiftUI

// MARK: - Gallery View
struct GalleryView: View {
    @StateObject private var viewModel = GalleryViewModel()
    @State private var selectedCategory: String = "Tümü"
    @State private var selectedStyle: HairStyle?
    
    private let categories = ["Tümü", "Erkek", "Kadın", "Çocuk"]
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
            } else {
                VStack(spacing: 0) {
                    // Category filter
                    categoryFilter
                    
                    // Gallery grid
                    galleryGrid
                }
            }
        }
        .navigationTitle("Saç Modelleri")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadHairStyles()
        }
        .sheet(item: $selectedStyle) { style in
            HairStyleDetailSheet(style: style)
        }
    }
    
    // MARK: - Category Filter
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { category in
                    Button(action: { selectedCategory = category }) {
                        Text(category)
                            .font(.appCaption())
                            .fontWeight(selectedCategory == category ? .semibold : .regular)
                            .foregroundColor(selectedCategory == category ? .black : .appTextSecondary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(selectedCategory == category ? Color.appGold : Color.appSurface)
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.appSurface.opacity(0.5))
    }
    
    // MARK: - Gallery Grid
    private var galleryGrid: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8)
            ], spacing: 8) {
                ForEach(filteredStyles) { style in
                    GalleryItemView(style: style)
                        .onTapGesture {
                            selectedStyle = style
                        }
                }
            }
            .padding(8)
        }
    }
    
    private var filteredStyles: [HairStyle] {
        if selectedCategory == "Tümü" {
            return viewModel.hairStyles
        }
        return viewModel.hairStyles.filter { $0.category == selectedCategory }
    }
}

// MARK: - Gallery Item View
struct GalleryItemView: View {
    let style: HairStyle
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                // Image
                AsyncImage(url: URL(string: style.imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.appSurfaceSecondary)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.system(size: 24))
                                .foregroundColor(.appTextTertiary)
                        )
                }
                .frame(width: geometry.size.width, height: geometry.size.width * 1.3)
                .clipped()
                
                // Gradient overlay
                LinearGradient(
                    colors: [.clear, .black.opacity(0.7)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                
                // Title
                Text(style.name)
                    .font(.appCaption())
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .cornerRadius(12)
        }
        .aspectRatio(0.77, contentMode: .fit)
    }
}

// MARK: - Hair Style Detail Sheet
struct HairStyleDetailSheet: View {
    let style: HairStyle
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Image
                    AsyncImage(url: URL(string: style.imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.appSurfaceSecondary)
                            .aspectRatio(0.75, contentMode: .fit)
                            .overlay(
                                ProgressView()
                                    .tint(.appGold)
                            )
                    }
                    .cornerRadius(16)
                    
                    // Info
                    VStack(alignment: .leading, spacing: 16) {
                        Text(style.name)
                            .font(.appTitle(24))
                            .foregroundColor(.appTextPrimary)
                        
                        HStack {
                            Text(style.category)
                                .font(.appCaption())
                                .foregroundColor(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.appGold)
                                .cornerRadius(12)
                            
                            ForEach(style.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.appCaption())
                                    .foregroundColor(.appTextSecondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.appSurface)
                                    .cornerRadius(12)
                            }
                        }
                        
                        if let description = style.description, !description.isEmpty {
                            Text(description)
                                .font(.appBody(14))
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    
                    // Book button
                    NavigationLink(destination: BookingView()) {
                        HStack {
                            Image(systemName: "calendar.badge.plus")
                            Text("Bu Model İçin Randevu Al")
                        }
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.appGold)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 16)
            }
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.appTextTertiary)
                    }
                }
            }
        }
    }
}

// MARK: - Gallery ViewModel
@MainActor
class GalleryViewModel: ObservableObject {
    @Published var hairStyles: [HairStyle] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let firestoreService = FirestoreService.shared
    
    func loadHairStyles() async {
        isLoading = true
        
        do {
            hairStyles = try await firestoreService.fetchHairStyles(category: nil, limit: 50)
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        GalleryView()
    }
}

