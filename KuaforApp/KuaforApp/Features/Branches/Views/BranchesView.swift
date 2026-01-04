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
                // Map
                Map(coordinateRegion: $region, annotationItems: [branch]) { branch in
                    MapMarker(coordinate: branch.coordinate, tint: .appGold)
                }
                .frame(height: 200)
                .cornerRadius(16)
                .onTapGesture {
                    openInMaps()
                }
                
                // Branch Info
                VStack(alignment: .leading, spacing: 16) {
                    // Name and status
                    HStack {
                        Text(branch.name)
                            .font(.appTitle(24))
                            .foregroundColor(.appTextPrimary)
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Circle()
                                .fill(branch.isOpenNow() ? Color.green : Color.red)
                                .frame(width: 10, height: 10)
                            
                            Text(branch.isOpenNow() ? "Açık" : "Kapalı")
                                .font(.appBody(14))
                                .foregroundColor(branch.isOpenNow() ? .green : .red)
                        }
                    }
                    
                    // Address
                    InfoRow(icon: "mappin.circle.fill", title: "Adres", value: branch.fullAddress)
                    
                    // Phone
                    Button(action: callBranch) {
                        InfoRow(icon: "phone.fill", title: "Telefon", value: branch.formattedPhone, isLink: true)
                    }
                    
                    // Email
                    if let email = branch.email {
                        Button(action: { emailBranch(email) }) {
                            InfoRow(icon: "envelope.fill", title: "E-posta", value: email, isLink: true)
                        }
                    }
                }
                .padding(.horizontal, 16)
                
                // Working Hours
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
                .padding(.horizontal, 16)
                
                // Book Appointment Button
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
                .padding(.horizontal, 16)
                
                // Directions Button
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
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 16)
        }
        .background(Color.appBackground)
        .navigationTitle(branch.name)
        .navigationBarTitleDisplayMode(.inline)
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

