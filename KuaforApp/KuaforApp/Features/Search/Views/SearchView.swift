import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.appGold)
                        .padding()
                } else if viewModel.searchResults.isEmpty && !viewModel.searchText.isEmpty {
                    if #available(iOS 17.0, *) {
                        ContentUnavailableView.search(text: viewModel.searchText)
                    } else {
                        VStack(spacing: 16) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 60))
                                .foregroundColor(.appTextTertiary)
                            VStack(spacing: 4) {
                                Text("Sonuç bulunamadı")
                                    .font(.appBody())
                                    .fontWeight(.semibold)
                                Text("\"\(viewModel.searchText)\" için eşleşme yok")
                                    .font(.appCaption())
                                    .foregroundColor(.appTextSecondary)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else if viewModel.searchResults.isEmpty && viewModel.searchText.isEmpty {
                     VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 60))
                            .foregroundColor(.appTextTertiary)
                        Text("Hizmet veya şube arayın")
                            .font(.appBody())
                            .foregroundColor(.appTextSecondary)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(viewModel.searchResults) { result in
                            switch result {
                            case .branch(let branch):
                                NavigationLink(destination: BranchDetailView(branch: branch)) {
                                    BranchRow(branch: branch)
                                }
                            case .service(let service):
                                // For services, we might want to book it or show which branches have it.
                                // For MVP, let's just go to BookingView with pre-selected service if possible,
                                // or just show it generic.
                                // Better: Go to BranchesView filtering by this service?
                                // Or BookingView() with preselection.
                                NavigationLink(destination: BookingView(preselectedServices: [service])) {
                                    ServiceRow(service: service)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .background(Color.appBackground)
            .navigationTitle("Ara")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $viewModel.searchText, prompt: "Hizmet veya şube ara...")
            .toolbar {
                 ToolbarItem(placement: .navigationBarTrailing) {
                     Button("Kapat") {
                         dismiss()
                     }
                     .foregroundColor(.appGold)
                 }
            }
        }
    }
}

struct BranchRow: View {
    let branch: Branch
    
    var body: some View {
        HStack(spacing: 12) {
            if let imageURLString = branch.imageURL, let url = URL(string: imageURLString) {
                AsyncImage(url: url) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.appSurface
                }
                .frame(width: 50, height: 50)
                .cornerRadius(8)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.appSurface)
                    .frame(width: 50, height: 50)
                    .overlay(Image(systemName: "building.2.fill").foregroundColor(.appTextTertiary))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(branch.name)
                    .font(.appBody())
                    .fontWeight(.semibold)
                
                Text(branch.district)
                    .font(.appCaption())
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ServiceRow: View {
    let service: Service
    
    var body: some View {
        HStack(spacing: 12) {
             RoundedRectangle(cornerRadius: 8)
                .fill(Color.appSurface)
                .frame(width: 50, height: 50)
                .overlay(Image(systemName: "scissors").foregroundColor(.appGold))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(service.name)
                    .font(.appBody())
                    .fontWeight(.semibold)
                
                Text(service.formattedPrice)
                    .font(.appCaption())
                    .foregroundColor(.appGold)
            }
        }
        .padding(.vertical, 4)
    }
}

