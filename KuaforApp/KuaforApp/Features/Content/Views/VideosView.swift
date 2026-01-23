import SwiftUI
import AVKit

// MARK: - Videos View
struct VideosView: View {
    @StateObject private var viewModel = VideosViewModel()
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
            } else if viewModel.videos.isEmpty {
                emptyStateView
            } else {
                videosList
            }
        }
        .navigationTitle("Videolar")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadVideos()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "play.rectangle")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz video yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
        }
    }
    
    private var videosList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.videos) { video in
                    NavigationLink(destination: VideoDetailView(content: video)) {
                        VideoCard(video: video)
                    }
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Video Card
struct VideoCard: View {
    let video: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Thumbnail
            ZStack {
                if let thumbnailURL = video.thumbnailURL {
                    AsyncImage(url: URL(string: thumbnailURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.appSurfaceSecondary)
                    }
                } else {
                    Rectangle()
                        .fill(Color.appSurfaceSecondary)
                }
                
                // Play button overlay
                Circle()
                    .fill(Color.black.opacity(0.6))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "play.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .offset(x: 2)
                    )
            }
            .frame(height: 200)
            .clipped()
            .cornerRadius(12)
            
            // Info
            VStack(alignment: .leading, spacing: 8) {
                Text(video.title)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                    .lineLimit(2)
                
                HStack {
                    if let category = video.category {
                        Text(category)
                            .font(.appCaption())
                            .foregroundColor(.appGold)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "eye")
                        Text("\(video.viewCount)")
                    }
                    .font(.appCaption())
                    .foregroundColor(.appTextTertiary)
                }
            }
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Video Detail View
struct VideoDetailView: View {
    let content: Content
    @State private var showPlayer = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Video player or thumbnail
                ZStack {
                    if showPlayer, let videoURL = content.videoURL {
                        // For YouTube videos, we would use a web view
                        // For local videos, we use AVKit
                        if videoURL.contains("youtube") {
                            YouTubePlayerView(videoURL: videoURL)
                                .frame(height: 220)
                        } else if let url = URL(string: videoURL) {
                            VideoPlayer(player: AVPlayer(url: url))
                                .frame(height: 220)
                        }
                    } else {
                        // Thumbnail with play button
                        ZStack {
                            if let thumbnailURL = content.thumbnailURL {
                                AsyncImage(url: URL(string: thumbnailURL)) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Rectangle()
                                        .fill(Color.appSurfaceSecondary)
                                }
                            } else {
                                Rectangle()
                                    .fill(Color.appSurfaceSecondary)
                            }
                            
                            Button(action: { showPlayer = true }) {
                                Circle()
                                    .fill(Color.appGold)
                                    .frame(width: 80, height: 80)
                                    .overlay(
                                        Image(systemName: "play.fill")
                                            .font(.system(size: 32))
                                            .foregroundColor(.black)
                                            .offset(x: 3)
                                    )
                            }
                        }
                        .frame(height: 220)
                    }
                }
                .clipped()
                .cornerRadius(16)
                
                // Info
                VStack(alignment: .leading, spacing: 16) {
                    Text(content.title)
                        .font(.appTitle(24))
                        .foregroundColor(.appTextPrimary)
                    
                    // Meta
                    HStack {
                        if let category = content.category {
                            Text(category)
                                .font(.appCaption())
                                .foregroundColor(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.appGold)
                                .cornerRadius(12)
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
                    
                    // Description
                    if !content.body.isEmpty {
                        Divider()
                            .background(Color.appTextTertiary)
                        
                        Text(content.body)
                            .font(.appBody())
                            .foregroundColor(.appTextSecondary)
                            .lineSpacing(4)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 16)
        }
        .background(Color.appBackground)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - YouTube Player View
struct YouTubePlayerView: UIViewRepresentable {
    let videoURL: String
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .black
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        // Extract video ID from YouTube URL
        if let videoId = extractYouTubeId(from: videoURL) {
            let embedURL = "https://www.youtube.com/embed/\(videoId)?playsinline=1"
            if let url = URL(string: embedURL) {
                let request = URLRequest(url: url)
                webView.load(request)
            }
        }
    }
    
    private func extractYouTubeId(from url: String) -> String? {
        // Handle various YouTube URL formats
        let patterns = [
            "(?<=v=)[a-zA-Z0-9_-]+",
            "(?<=be/)[a-zA-Z0-9_-]+",
            "(?<=embed/)[a-zA-Z0-9_-]+"
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: url, range: NSRange(url.startIndex..., in: url)),
               let range = Range(match.range, in: url) {
                return String(url[range])
            }
        }
        
        return nil
    }
}

import WebKit

// MARK: - Videos ViewModel
@MainActor
class VideosViewModel: ObservableObject {
    @Published var videos: [Content] = []
    @Published var isLoading = false
    
    private let firestoreService = FirestoreService.shared
    
    func loadVideos() async {
        isLoading = true
        
        do {
            videos = try await firestoreService.fetchVideos(limit: 20)
        } catch {
            print("Error loading videos: \(error)")
        }
        
        isLoading = false
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        VideosView()
    }
}

