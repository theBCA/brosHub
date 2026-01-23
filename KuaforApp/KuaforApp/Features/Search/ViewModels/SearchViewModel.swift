import Foundation
import Combine

@MainActor
class SearchViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var searchResults: [SearchResult] = []
    @Published var isLoading = false
    
    private let firestoreService: FirestoreServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(firestoreService: FirestoreServiceProtocol = FirestoreService.shared) {
        self.firestoreService = firestoreService
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                Task {
                    await self?.performSearch(query: query)
                }
            }
            .store(in: &cancellables)
    }
    
    func performSearch(query: String) async {
        guard !query.isEmpty else {
            searchResults = []
            return
        }

        isLoading = true

        do {
            // If the concrete service has specialized search methods, use them.
            if let concreteService = firestoreService as? FirestoreService {
                async let servicesTask = concreteService.searchServices(query: query)
                async let branchesTask = concreteService.searchBranches(query: query)
                let (services, branches) = try await (servicesTask, branchesTask)

                var results: [SearchResult] = []
                results.append(contentsOf: branches.map { .branch($0) })
                results.append(contentsOf: services.map { .service($0) })
                self.searchResults = results
            } else {
                // Fallback: If protocol doesn't support granular searches, attempt a generic search if available,
                // otherwise return empty results.
                self.searchResults = []
            }
        } catch {
            print("Search error: \(error)")
            self.searchResults = []
        }

        isLoading = false
    }
}

enum SearchResult: Identifiable {
    case branch(Branch)
    case service(Service)
    
    var id: String {
        switch self {
        case .branch(let branch): return "branch_\(branch.id ?? "")"
        case .service(let service): return "service_\(service.id ?? "")"
        }
    }
}
