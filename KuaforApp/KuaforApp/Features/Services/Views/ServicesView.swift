import SwiftUI

// MARK: - Services View
struct ServicesView: View {
    @StateObject private var viewModel = ServicesViewModel()
    @State private var selectedCategory: AppConstants.ServiceCategory?
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
                    .tint(.appGold)
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        // Category Filter
                        categoryFilter
                        
                        // Services List
                        servicesListView
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                }
            }
        }
        .navigationTitle("Hizmetler")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadServices()
        }
    }
    
    // MARK: - Category Filter
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                CategoryChip(
                    title: "Tümü",
                    icon: "square.grid.2x2",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                
                ForEach(AppConstants.ServiceCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        title: category.displayName,
                        icon: category.icon,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
        }
    }
    
    // MARK: - Services List
    private var servicesListView: some View {
        LazyVStack(spacing: 16) {
            ForEach(filteredGroupedServices, id: \.category) { group in
                VStack(alignment: .leading, spacing: 12) {
                    // Category Header
                    HStack {
                        Image(systemName: group.category.icon)
                            .foregroundColor(.appGold)
                        
                        Text(group.category.displayName)
                            .font(.appHeadline(18))
                            .foregroundColor(.appTextPrimary)
                    }
                    
                    // Services in category
                    ForEach(group.services) { service in
                        ServiceCard(service: service)
                    }
                }
            }
        }
    }
    
    private var filteredGroupedServices: [(category: AppConstants.ServiceCategory, services: [Service])] {
        let grouped = Service.groupedByCategory(viewModel.services)
        
        if let selectedCategory = selectedCategory {
            return grouped.filter { $0.category == selectedCategory }
        }
        
        return grouped
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                
                Text(title)
                    .font(.appCaption())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color.appGold : Color.appSurface)
            .foregroundColor(isSelected ? .black : .appTextSecondary)
            .cornerRadius(20)
        }
    }
}

// MARK: - Service Card
struct ServiceCard: View {
    let service: Service
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Icon
            Image(systemName: service.categoryIcon)
                .font(.system(size: 24))
                .foregroundColor(.appGold)
                .frame(width: 50, height: 50)
                .background(Color.appGold.opacity(0.1))
                .cornerRadius(12)
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(service.name)
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.appTextPrimary)
                
                if !service.description.isEmpty {
                    Text(service.description)
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 16) {
                    // Duration
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                        Text(service.formattedDuration)
                            .font(.appCaption())
                    }
                    .foregroundColor(.appTextTertiary)
                    
                    // Price
                    Text(service.formattedPrice)
                        .font(.appBody(14))
                        .fontWeight(.semibold)
                        .foregroundColor(.appGold)
                }
            }
            
            Spacer()
            
            // Book button
            NavigationLink(destination: BookingView(preselectedServices: [service])) {
                Text("Al")
                    .font(.appCaption())
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.appGold)
                    .cornerRadius(20)
            }
        }
        .padding(16)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Services ViewModel
@MainActor
class ServicesViewModel: ObservableObject {
    @Published var services: [Service] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let firestoreService = FirestoreService.shared
    
    func loadServices() async {
        isLoading = true
        error = nil
        
        do {
            services = try await firestoreService.fetchServices()
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ServicesView()
            .environmentObject(AuthViewModel())
    }
}

