import SwiftUI
import MapKit

// MARK: - Branches List View
struct BranchesView: View {
    @StateObject private var viewModel = BranchesViewModel()
    @State private var showMap = false
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
            } else if viewModel.branches.isEmpty {
                emptyStateView
            } else {
                if showMap {
                    BranchesMapView(branches: viewModel.branches)
                } else {
                    branchListView
                }
            }
        }
        .navigationTitle("Şubeler")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showMap.toggle() }) {
                    Image(systemName: showMap ? "list.bullet" : "map")
                        .foregroundColor(.appGold)
                }
            }
        }
        .task {
            await viewModel.loadBranches()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "mappin.slash")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Şube bulunamadı")
                .font(.appHeadline())
                .foregroundColor(.appTextSecondary)
        }
    }
    
    private var branchListView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.branches) { branch in
                    NavigationLink(destination: BranchDetailView(branch: branch)) {
                        BranchCard(branch: branch)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Branch Card
struct BranchCard: View {
    let branch: Branch
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Image
            if let imageURL = branch.imageURL {
                AsyncImage(url: URL(string: imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.appSurfaceSecondary)
                }
                .frame(height: 150)
                .clipped()
                .cornerRadius(12)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(branch.name)
                        .font(.appHeadline(18))
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    // Open/Closed indicator
                    HStack(spacing: 4) {
                        Circle()
                            .fill(branch.isOpenNow() ? Color.green : Color.red)
                            .frame(width: 8, height: 8)
                        
                        Text(branch.isOpenNow() ? "Açık" : "Kapalı")
                            .font(.appCaption())
                            .foregroundColor(branch.isOpenNow() ? .green : .red)
                    }
                }
                
                HStack {
                    Image(systemName: "mappin.circle")
                        .foregroundColor(.appGold)
                    
                    Text(branch.fullAddress)
                        .font(.appBody(14))
                        .foregroundColor(.appTextSecondary)
                        .lineLimit(1)
                }
                
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.appGold)
                    
                    Text("Bugün: \(branch.todayWorkingHours())")
                        .font(.appBody(14))
                        .foregroundColor(.appTextSecondary)
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Branch Detail View
struct BranchDetailView: View {
    let branch: Branch
    @State private var region: MKCoordinateRegion
    
    init(branch: Branch) {
        self.branch = branch
        _region = State(initialValue: MKCoordinateRegion(
            center: branch.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // MARK: - Gallery Carousel
                if !branch.galleryURLs.isEmpty {
                    TabView {
                        ForEach(branch.galleryURLs, id: \.self) { url in
                            AsyncImage(url: URL(string: url)) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Rectangle()
                                    .fill(Color.appSurfaceSecondary)
                            }
                        }
                    }
                    .tabViewStyle(.page)
                    .frame(height: 250)
                } else if let imageURL = branch.imageURL {
                    // Fallback to main image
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
                
                VStack(alignment: .leading, spacing: 24) {
                    // MARK: - Header Info
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(branch.name)
                                .font(.appTitle(28))
                                .foregroundColor(.appTextPrimary)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(branch.isOpenNow() ? Color.green : Color.red)
                                    .frame(width: 8, height: 8)
                                Text(branch.isOpenNow() ? "Açık" : "Kapalı")
                                    .font(.appCaption())
                                    .foregroundColor(branch.isOpenNow() ? .green : .red)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.appSurface)
                            .cornerRadius(12)
                        }
                        
                        // Address Link
                        Button(action: openInMaps) {
                            HStack(alignment: .top) {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(.appGold)
                                Text(branch.fullAddress)
                                    .font(.appBody(14))
                                    .foregroundColor(.appTextSecondary)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                    }
                    
                    // MARK: - About Section
                    if let description = branch.description {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Hakkında")
                                .font(.appHeadline(18))
                                .foregroundColor(.appTextPrimary)
                            
                            Text(description)
                                .font(.appBody(14))
                                .foregroundColor(.appTextSecondary)
                                .lineSpacing(4)
                        }
                    }
                    
                    // MARK: - Team Section
                    TeamSection(branchId: branch.id ?? "")
                    
                    // MARK: - Contact Info
                    VStack(alignment: .leading, spacing: 12) {
                        Text("İletişim")
                            .font(.appHeadline(18))
                            .foregroundColor(.appTextPrimary)
                            
                        VStack(spacing: 0) {
                            ContactRow(icon: "phone.fill", title: "Telefon", value: branch.formattedPhone) {
                                callBranch()
                            }
                            
                            if let email = branch.email {
                                Divider().background(Color.appSurface)
                                ContactRow(icon: "envelope.fill", title: "E-posta", value: email) {
                                    emailBranch(email)
                                }
                            }
                            
                            if let website = branch.websiteURL {
                                Divider().background(Color.appSurface)
                                ContactRow(icon: "globe", title: "Web Sitesi", value: website) {
                                    if let url = URL(string: website) {
                                        UIApplication.shared.open(url)
                                    }
                                }
                            }
                        }
                        .background(Color.appSurface)
                        .cornerRadius(12)
                    }
                    
                    // MARK: - Working Hours
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Çalışma Saatleri")
                            .font(.appHeadline(18))
                            .foregroundColor(.appTextPrimary)
                        
                        VStack(spacing: 8) {
                            ForEach(branch.workingHours.sorted { $0.dayOfWeek < $1.dayOfWeek }, id: \.dayOfWeek) { hours in
                                HStack {
                                    Text(hours.dayName)
                                        .font(.appBody(14))
                                        .foregroundColor(.appTextSecondary)
                                        .frame(width: 100, alignment: .leading)
                                    
                                    Spacer()
                                    
                                    Text(hours.displayHours)
                                        .font(.appBody(14))
                                        .foregroundColor(hours.isOpen ? .appTextPrimary : .appTextTertiary)
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.appSurface)
                        .cornerRadius(12)
                    }
                    
                    // MARK: - Location Map
                    Map(coordinateRegion: $region, annotationItems: [branch]) { branch in
                        MapMarker(coordinate: branch.coordinate, tint: .appGold)
                    }
                    .frame(height: 200)
                    .cornerRadius(16)
                    .onTapGesture {
                        openInMaps()
                    }
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        NavigationLink(destination: BookingView(preselectedBranch: branch)) {
                            HStack {
                                Image(systemName: "calendar.badge.plus")
                                Text("Randevu Al")
                            }
                            .font(.appBody())
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.appGold)
                            .cornerRadius(12)
                        }
                        
                        Button(action: openInMaps) {
                            HStack {
                                Image(systemName: "arrow.triangle.turn.up.right.diamond")
                                Text("Yol Tarifi Al")
                            }
                            .font(.appBody())
                            .fontWeight(.semibold)
                            .foregroundColor(.appGold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.appSurface)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.appGold, lineWidth: 1)
                            )
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(16)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background(Color.appBackground)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Helper Views
    struct ContactRow: View {
        let icon: String
        let title: String
        let value: String
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(.appGold)
                        .frame(width: 24)
                    
                    Text(title)
                        .font(.appBody(14))
                        .foregroundColor(.appTextSecondary)
                    
                    Spacer()
                    
                    Text(value)
                        .font(.appBody(14))
                        .foregroundColor(.appTextPrimary)
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(.appTextTertiary)
                }
                .padding(16)
            }
        }
    }
    
    struct TeamSection: View {
        let branchId: String
        @State private var stylists: [Stylist] = []
        
        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                if !stylists.isEmpty {
                    Text("Ekibimiz")
                        .font(.appHeadline(18))
                        .foregroundColor(.appTextPrimary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(stylists) { stylist in
                                NavigationLink(destination: StylistDetailView(stylist: stylist)) {
                                    VStack(spacing: 8) {
                                        AsyncImage(url: URL(string: stylist.profileImageURL ?? "")) { image in
                                            image
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                        } placeholder: {
                                            Image(systemName: "person.fill")
                                                .foregroundColor(.appTextTertiary)
                                        }
                                        .frame(width: 80, height: 80)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(Color.appGold, lineWidth: 1))
                                        
                                        Text(stylist.name)
                                            .font(.appCaption())
                                            .foregroundColor(.appTextPrimary)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(1)
                                            .frame(width: 90)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .task {
                do {
                    stylists = try await FirestoreService.shared.fetchStylists(forBranch: branchId)
                } catch {
                    print("Error loading branch staff: \(error)")
                }
            }
        }
    }
    
    private func callBranch() {
        let phone = branch.phone.replacingOccurrences(of: " ", with: "")
        if let url = URL(string: "tel://\(phone)") {
            UIApplication.shared.open(url)
        }
    }
    
    private func emailBranch(_ email: String) {
        if let url = URL(string: "mailto:\(email)") {
            UIApplication.shared.open(url)
        }
    }
    
    private func openInMaps() {
        let destination = MKMapItem(placemark: MKPlacemark(coordinate: branch.coordinate))
        destination.name = branch.name
        destination.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    var isLink: Bool = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.appGold)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appCaption())
                    .foregroundColor(.appTextTertiary)
                
                Text(value)
                    .font(.appBody(14))
                    .foregroundColor(isLink ? .appGold : .appTextPrimary)
            }
            
            Spacer()
            
            if isLink {
                Image(systemName: "chevron.right")
                    .foregroundColor(.appTextTertiary)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Branches Map View
struct BranchesMapView: View {
    let branches: [Branch]
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 41.0082, longitude: 28.9784), // Istanbul
        span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
    )
    
    var body: some View {
        Map(coordinateRegion: $region, annotationItems: branches) { branch in
            MapAnnotation(coordinate: branch.coordinate) {
                NavigationLink(destination: BranchDetailView(branch: branch)) {
                    VStack(spacing: 4) {
                        Image(systemName: "scissors")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.black)
                            .padding(8)
                            .background(Color.appGold)
                            .clipShape(Circle())
                        
                        Text(branch.name)
                            .font(.appCaption())
                            .foregroundColor(.appTextPrimary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.appSurface)
                            .cornerRadius(8)
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Branches ViewModel
@MainActor
class BranchesViewModel: ObservableObject {
    @Published var branches: [Branch] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let firestoreService = FirestoreService.shared
    
    func loadBranches() async {
        isLoading = true
        error = nil
        
        do {
            branches = try await firestoreService.fetchBranches()
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        BranchesView()
    }
}

