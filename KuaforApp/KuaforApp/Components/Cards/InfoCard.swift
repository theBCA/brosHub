import SwiftUI

// MARK: - Info Card
struct InfoCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(16)
            .background(Color.appSurface)
            .cornerRadius(16)
    }
}

// MARK: - Loading Card
struct LoadingCard: View {
    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(.appGold)
            
            Text("Yükleniyor...")
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Empty State Card
struct EmptyStateCard: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.appTextTertiary)
            
            Text(title)
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            Text(message)
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.appGold)
                        .cornerRadius(25)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Error Card
struct ErrorCard: View {
    let message: String
    let retryAction: (() -> Void)?
    
    init(_ message: String, retryAction: (() -> Void)? = nil) {
        self.message = message
        self.retryAction = retryAction
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 32))
                .foregroundColor(.orange)
            
            Text(message)
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            if let retryAction = retryAction {
                Button(action: retryAction) {
                    Text("Tekrar Dene")
                        .font(.appCaption())
                        .foregroundColor(.appGold)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.appSurface)
        .cornerRadius(16)
    }
}

// MARK: - Preview
#Preview {
    ScrollView {
        VStack(spacing: 16) {
            InfoCard {
                Text("This is an info card")
                    .foregroundColor(.appTextPrimary)
            }
            
            LoadingCard()
            
            EmptyStateCard(
                icon: "calendar",
                title: "Randevu Yok",
                message: "Henüz randevunuz bulunmuyor",
                actionTitle: "Randevu Al"
            ) {}
            
            ErrorCard("Bir hata oluştu") {}
        }
        .padding()
    }
    .background(Color.appBackground)
}

