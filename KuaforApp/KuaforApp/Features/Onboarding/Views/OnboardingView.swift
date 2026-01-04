import SwiftUI

// MARK: - Onboarding View
struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            image: nil,
            imageURL: SalonConfig.storePlaceholder,
            systemIcon: nil,
            title: "Bro's Hub'a Hoş Geldin",
            description: "Premium erkek kuaförü deneyimini keşfet. Stilin burada başlar.",
            color: .appGold
        ),
        OnboardingPage(
            image: nil,
            imageURL: nil,
            systemIcon: "calendar.badge.plus",
            title: "Kolay Randevu",
            description: "Birkaç tıkla istediğiniz şube ve saatte randevu alın. Bekleme yok!",
            color: .blue
        ),
        OnboardingPage(
            image: nil,
            imageURL: SalonConfig.haircutPlaceholders[0],
            systemIcon: nil,
            title: "Uzman Ekip",
            description: "Deneyimli stilistlerimizin çalışmalarını inceleyin ve size en uygun olanı seçin.",
            color: .purple
        ),
        OnboardingPage(
            image: nil,
            imageURL: nil,
            systemIcon: "bell.badge.fill",
            title: "Anlık Bildirimler",
            description: "Randevu hatırlatmaları ve özel kampanyalardan haberdar olun.",
            color: .green
        )
    ]
    
    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button(action: completeOnboarding) {
                            Text("Atla")
                                .font(.appBody(14))
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding()
                    }
                }
                
                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page Indicators
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.appGold : Color.appTextTertiary)
                            .frame(width: currentPage == index ? 12 : 8, height: currentPage == index ? 12 : 8)
                            .animation(.easeInOut(duration: 0.2), value: currentPage)
                    }
                }
                .padding(.bottom, 32)
                
                // Action Buttons
                VStack(spacing: 12) {
                    if currentPage == pages.count - 1 {
                        // Last page - show "Başla" button
                        Button(action: completeOnboarding) {
                            Text("Başlayalım")
                                .font(.appBody())
                                .fontWeight(.semibold)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.appGold)
                                .cornerRadius(12)
                        }
                    } else {
                        // Other pages - show "Devam" button
                        Button(action: nextPage) {
                            HStack {
                                Text("Devam")
                                Image(systemName: "arrow.right")
                            }
                            .font(.appBody())
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.appGold)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
    
    private func nextPage() {
        withAnimation {
            if currentPage < pages.count - 1 {
                currentPage += 1
            }
        }
    }
    
    private func completeOnboarding() {
        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let image: String?          // Asset image name
    let imageURL: String?       // Remote image URL
    let systemIcon: String?     // SF Symbol name
    let title: String
    let description: String
    let color: Color
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Image content - supports remote URL, asset, or SF Symbol
            if let imageURL = page.imageURL {
                // Remote image with rounded corners
                AsyncImage(url: URL(string: imageURL)) { phase in
                    switch phase {
                    case .empty:
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.appSurfaceSecondary)
                            .frame(width: 280, height: 200)
                            .overlay(
                                ProgressView()
                                    .tint(.appGold)
                            )
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 280, height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(page.color.opacity(0.5), lineWidth: 3)
                            )
                            .shadow(color: page.color.opacity(0.3), radius: 20, x: 0, y: 10)
                    case .failure:
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.appSurfaceSecondary)
                            .frame(width: 280, height: 200)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 40))
                                    .foregroundColor(.appTextTertiary)
                            )
                    @unknown default:
                        EmptyView()
                    }
                }
            } else if let systemIcon = page.systemIcon {
                // SF Symbol with animated background
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(page.color.opacity(0.1))
                        .frame(width: 200, height: 200)
                    
                    // Inner circle
                    Circle()
                        .fill(page.color.opacity(0.2))
                        .frame(width: 150, height: 150)
                    
                    // Icon
                    Image(systemName: systemIcon)
                        .font(.system(size: 60, weight: .light))
                        .foregroundColor(page.color)
                }
            } else if let assetImage = page.image {
                // Asset image
                Image(assetImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 200)
            }
            
            // Text content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.appTitle(28))
                    .foregroundColor(.appTextPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.appBody(16))
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
            Spacer()
        }
    }
}

// MARK: - Onboarding Wrapper (for main app)
struct OnboardingWrapper<Content: View>: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    let content: () -> Content
    
    var body: some View {
        if hasCompletedOnboarding {
            content()
        } else {
            OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
        }
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}

