import SwiftUI

// MARK: - Team View
struct TeamView: View {
    @StateObject private var viewModel = TeamViewModel()
    @State private var selectedStylist: Stylist?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Ekibimiz")
                        .font(.appTitle(28))
                        .foregroundColor(.appGold)
                    
                    Text("Uzman kadromuzla tanışın")
                        .font(.appBody(14))
                        .foregroundColor(.appTextSecondary)
                }
                .padding(.top, 16)
                
                // Team Grid
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.appGold)
                        .padding(40)
                } else {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(viewModel.stylists) { stylist in
                            StylistCard(stylist: stylist)
                                .onTapGesture {
                                    selectedStylist = stylist
                                }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(Color.appBackground)
        .navigationTitle("Ekibimiz")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedStylist) { stylist in
            StylistDetailView(stylist: stylist)
        }
        .task {
            await viewModel.loadStylists()
        }
    }
}

// MARK: - Stylist Card
struct StylistCard: View {
    let stylist: Stylist
    
    var body: some View {
        VStack(spacing: 12) {
            // Profile Image
            ZStack {
                Circle()
                    .fill(Color.appSurfaceSecondary)
                    .frame(width: 100, height: 100)
                
                if let imageURL = stylist.profileImageURL, !imageURL.isEmpty {
                    AsyncImage(url: URL(string: imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Image(systemName: "person.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.appTextTertiary)
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.appTextTertiary)
                }
                
                // Gold ring
                Circle()
                    .stroke(Color.appGold, lineWidth: 2)
                    .frame(width: 104, height: 104)
            }
            
            // Info
            VStack(spacing: 4) {
                Text(stylist.name)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                Text(stylist.title)
                    .font(.appCaption())
                    .foregroundColor(.appGold)
                
                if let experience = stylist.experience {
                    Text(experience)
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            // Specialties
            if !stylist.specialties.isEmpty {
                HStack(spacing: 4) {
                    ForEach(stylist.specialties.prefix(2), id: \.self) { specialty in
                        Text(specialty)
                            .font(.system(size: 10))
                            .foregroundColor(.appTextSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.appSurfaceSecondary)
                            .cornerRadius(8)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color.appSurface)
        .cornerRadius(20)
    }
}

// MARK: - Stylist Detail View
struct StylistDetailView: View {
    let stylist: Stylist
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    @State private var selectedPhotoIndex: Int?
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Profile Header
                    profileHeader
                    
                    // Tab Selector
                    tabSelector
                    
                    // Content based on tab
                    if selectedTab == 0 {
                        aboutContent
                    } else {
                        worksGallery
                    }
                    
                    // Book Appointment Button
                    NavigationLink(destination: BookingView()) {
                        HStack {
                            Image(systemName: "calendar.badge.plus")
                            Text("\(stylist.name) ile Randevu Al")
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
                    .padding(.vertical, 24)
                }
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
            .fullScreenCover(item: Binding(
                get: { selectedPhotoIndex.map { PhotoIndex(index: $0) } },
                set: { selectedPhotoIndex = $0?.index }
            )) { photoIndex in
                PhotoGalleryView(
                    photos: stylist.workPhotos,
                    selectedIndex: photoIndex.index,
                    onDismiss: { selectedPhotoIndex = nil }
                )
            }
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Profile Image
            ZStack {
                Circle()
                    .fill(Color.appSurfaceSecondary)
                    .frame(width: 120, height: 120)
                
                if let imageURL = stylist.profileImageURL, !imageURL.isEmpty {
                    AsyncImage(url: URL(string: imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Image(systemName: "person.fill")
                            .font(.system(size: 45))
                            .foregroundColor(.appTextTertiary)
                    }
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 45))
                        .foregroundColor(.appTextTertiary)
                }
                
                Circle()
                    .stroke(Color.appGold, lineWidth: 3)
                    .frame(width: 126, height: 126)
            }
            
            VStack(spacing: 6) {
                Text(stylist.name)
                    .font(.appHeadline(22))
                    .foregroundColor(.appTextPrimary)
                
                Text(stylist.title)
                    .font(.appBody(14))
                    .foregroundColor(.appGold)
                
                if let experience = stylist.experience {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                        Text(experience)
                            .font(.appCaption())
                    }
                    .foregroundColor(.appTextSecondary)
                }
            }
            
            // Stats Row
            if !stylist.workPhotos.isEmpty || !stylist.specialties.isEmpty {
                HStack(spacing: 40) {
                    StatItem(value: "\(stylist.workPhotos.count)", label: "Çalışma")
                    StatItem(value: "\(stylist.specialties.count)", label: "Uzmanlık")
                }
                .padding(.top, 8)
            }
        }
        .padding(.vertical, 24)
    }
    
    // MARK: - Tab Selector
    private var tabSelector: some View {
        HStack(spacing: 0) {
            TabButton(title: "Hakkında", isSelected: selectedTab == 0) {
                withAnimation { selectedTab = 0 }
            }
            
            TabButton(title: "Çalışmalar (\(stylist.workPhotos.count))", isSelected: selectedTab == 1) {
                withAnimation { selectedTab = 1 }
            }
        }
        .background(Color.appSurface)
    }
    
    // MARK: - About Content
    private var aboutContent: some View {
        VStack(spacing: 16) {
            // Bio
            if let bio = stylist.bio, !bio.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Hakkında", icon: "person.text.rectangle")
                    
                    Text(bio)
                        .font(.appBody(14))
                        .foregroundColor(.appTextSecondary)
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.appSurface)
                .cornerRadius(16)
            }
            
            // Specialties
            if !stylist.specialties.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Uzmanlık Alanları", icon: "star.fill")
                    
                    FlowLayout(spacing: 8) {
                        ForEach(stylist.specialties, id: \.self) { specialty in
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.appGold)
                                Text(specialty)
                                    .font(.appCaption())
                            }
                            .foregroundColor(.appTextPrimary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.appGold.opacity(0.15))
                            .cornerRadius(20)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.appSurface)
                .cornerRadius(16)
            }
            
            // Preview of work (if available)
            if !stylist.workPhotos.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        SectionHeader(title: "Son Çalışmalar", icon: "photo.stack")
                        Spacer()
                        Button(action: { withAnimation { selectedTab = 1 } }) {
                            Text("Tümünü Gör")
                                .font(.appCaption())
                                .foregroundColor(.appGold)
                        }
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Array(stylist.workPhotos.prefix(5).enumerated()), id: \.offset) { index, photoURL in
                                AsyncImage(url: URL(string: photoURL)) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.appSurfaceSecondary)
                                        .overlay(ProgressView().tint(.appGold))
                                }
                                .frame(width: 140, height: 180)
                                .clipped()
                                .cornerRadius(12)
                                .onTapGesture {
                                    selectedPhotoIndex = index
                                }
                            }
                        }
                    }
                }
                .padding(16)
                .background(Color.appSurface)
                .cornerRadius(16)
            }
        }
        .padding(16)
    }
    
    // MARK: - Works Gallery
    private var worksGallery: some View {
        VStack(alignment: .leading, spacing: 16) {
            if stylist.workPhotos.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 50))
                        .foregroundColor(.appTextTertiary)
                    
                    Text("Henüz çalışma fotoğrafı yok")
                        .font(.appBody())
                        .foregroundColor(.appTextSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(60)
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 4),
                    GridItem(.flexible(), spacing: 4),
                    GridItem(.flexible(), spacing: 4)
                ], spacing: 4) {
                    ForEach(Array(stylist.workPhotos.enumerated()), id: \.offset) { index, photoURL in
                        AsyncImage(url: URL(string: photoURL)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle()
                                .fill(Color.appSurfaceSecondary)
                                .overlay(ProgressView().tint(.appGold))
                        }
                        .frame(height: 130)
                        .clipped()
                        .onTapGesture {
                            selectedPhotoIndex = index
                        }
                    }
                }
            }
        }
        .padding(.top, 4)
    }
}

// MARK: - Supporting Views
struct StatItem: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.appHeadline(20))
                .foregroundColor(.appGold)
            Text(label)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(title)
                    .font(.appBody(14))
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? .appGold : .appTextSecondary)
                
                Rectangle()
                    .fill(isSelected ? Color.appGold : Color.clear)
                    .frame(height: 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.appGold)
            Text(title)
                .font(.appHeadline(16))
                .foregroundColor(.appTextPrimary)
        }
    }
}

struct PhotoIndex: Identifiable {
    let id = UUID()
    let index: Int
}

// MARK: - Photo Gallery View (Full Screen)
struct PhotoGalleryView: View {
    let photos: [String]
    @State var selectedIndex: Int
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            TabView(selection: $selectedIndex) {
                ForEach(Array(photos.enumerated()), id: \.offset) { index, photoURL in
                    AsyncImage(url: URL(string: photoURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        ProgressView()
                            .tint(.appGold)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))
            
            // Close button
            VStack {
                HStack {
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                }
                Spacer()
                
                // Photo counter
                Text("\(selectedIndex + 1) / \(photos.count)")
                    .font(.appCaption())
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Flow Layout (for tags)
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return CGSize(width: proposal.width ?? 0, height: result.height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var positions: [CGPoint] = []
        var height: CGFloat = 0
        
        init(in width: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > width && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                
                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }
            
            height = y + rowHeight
        }
    }
}

// MARK: - Stylist Model
struct Stylist: Identifiable, Codable {
    var id: String?
    let name: String
    let title: String
    var experience: String?
    var bio: String?
    var profileImageURL: String?
    var specialties: [String]
    var workPhotos: [String]
    var branchId: String?
    var isActive: Bool
    var sortOrder: Int
    
    init(
        id: String? = nil,
        name: String,
        title: String,
        experience: String? = nil,
        bio: String? = nil,
        profileImageURL: String? = nil,
        specialties: [String] = [],
        workPhotos: [String] = [],
        branchId: String? = nil,
        isActive: Bool = true,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.title = title
        self.experience = experience
        self.bio = bio
        self.profileImageURL = profileImageURL
        self.specialties = specialties
        self.workPhotos = workPhotos
        self.branchId = branchId
        self.isActive = isActive
        self.sortOrder = sortOrder
    }
}

// MARK: - Team ViewModel
@MainActor
class TeamViewModel: ObservableObject {
    @Published var stylists: [Stylist] = []
    @Published var isLoading = false
    @Published var error: String?
    
    func loadStylists() async {
        isLoading = true
        error = nil
        
        do {
            stylists = try await FirestoreService.shared.fetchStylists()
            
            // If no stylists found, show empty state
            if stylists.isEmpty {
                // Seed data will be created by AppDelegate on first launch
                print("No stylists found - waiting for seed data")
            }
        } catch {
            self.error = error.localizedDescription
            print("Error loading stylists: \(error)")
        }
        
        isLoading = false
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        TeamView()
    }
}

