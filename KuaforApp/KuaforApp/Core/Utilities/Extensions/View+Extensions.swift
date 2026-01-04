import SwiftUI

// MARK: - Rounded Corner Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - View Extensions
extension View {
    
    /// Apply gold gradient background
    func goldGradientBackground() -> some View {
        self.background(
            LinearGradient(
                colors: [Color.appGoldDark, Color.appGold, Color.appGoldLight],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
    
    /// Apply standard card styling
    func cardStyle(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(Color.appSurface)
            .cornerRadius(16)
    }
    
    /// Hide keyboard
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    /// Conditional modifier
    @ViewBuilder
    func `if`<V: View>(_ condition: Bool, transform: (Self) -> V) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    /// Apply shimmer loading effect (simplified)
    @ViewBuilder
    func shimmer(isActive: Bool = true) -> some View {
        if isActive {
            self.redacted(reason: .placeholder)
        } else {
            self
        }
    }
    
    /// Apply login required overlay (simplified)
    @ViewBuilder
    func requiresLogin(
        isAuthenticated: Bool,
        onLoginTap: @escaping () -> Void
    ) -> some View {
        if isAuthenticated {
            self
        } else {
            self
                .disabled(true)
                .overlay(
                    VStack(spacing: 16) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.appGold)
                        
                        Text("Giriş Yapın")
                            .font(.appHeadline())
                            .foregroundColor(.appTextPrimary)
                        
                        Text("Bu özelliği kullanmak için giriş yapmanız gerekiyor")
                            .font(.appBody(14))
                            .foregroundColor(.appTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button(action: onLoginTap) {
                            Text("Giriş Yap")
                                .font(.appBody())
                                .foregroundColor(.black)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 12)
                                .background(Color.appGold)
                                .cornerRadius(25)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.opacity(0.9))
                )
        }
    }
}

// MARK: - String Extensions
extension String {
    var isValidPhoneNumber: Bool {
        let phoneRegex = "^[0-9+]{10,14}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: self.replacingOccurrences(of: " ", with: ""))
    }
    
    var formattedPhoneNumber: String {
        let cleaned = self.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        guard cleaned.count == 10 else { return self }
        
        let areaCode = cleaned.prefix(3)
        let firstPart = cleaned.dropFirst(3).prefix(3)
        let secondPart = cleaned.dropFirst(6).prefix(2)
        let thirdPart = cleaned.dropFirst(8)
        
        return "(\(areaCode)) \(firstPart) \(secondPart) \(thirdPart)"
    }
}

// MARK: - Date Extensions
extension Date {
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    var isTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }
    
    var isPast: Bool {
        self < Date()
    }
    
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    var endOfDay: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!.addingTimeInterval(-1)
    }
    
    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self)!
    }
    
    func adding(hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: hours, to: self)!
    }
    
    func adding(minutes: Int) -> Date {
        Calendar.current.date(byAdding: .minute, value: minutes, to: self)!
    }
    
    var relativeDescription: String {
        if isToday {
            return "Bugün"
        } else if isTomorrow {
            return "Yarın"
        } else {
            return Formatters.dateFormatter.string(from: self)
        }
    }
}
