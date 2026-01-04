import SwiftUI
import AuthenticationServices

// MARK: - Login Sheet View
struct LoginSheetView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Logo
                    VStack(spacing: 16) {
                        Image(systemName: "scissors")
                            .font(.system(size: 60))
                            .foregroundColor(.appGold)
                        
                        Text(SalonConfig.salonName)
                            .font(.appTitle(28))
                            .foregroundColor(.appGold)
                            .tracking(6)
                    }
                    .padding(.top, 40)
                    
                    // Content based on step
                    switch authViewModel.loginStep {
                    case .selectMethod:
                        selectMethodView
                    case .phone:
                        phoneInputView
                    case .verification:
                        verificationInputView
                    case .email:
                        emailInputView
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                    .foregroundColor(.appGold)
                }
            }
        }
    }
    
    // MARK: - Phone Input View
    private var phoneInputView: some View {
        VStack(spacing: 24) {
            Text("Telefon Numaranızı Girin")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            Text("Size bir doğrulama kodu göndereceğiz")
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            // Phone Input
            HStack {
                Text("+90")
                    .font(.appBody())
                    .foregroundColor(.appTextSecondary)
                    .padding(.leading, 16)
                
                TextField("5XX XXX XX XX", text: $authViewModel.phoneNumber)
                    .font(.appBody())
                    .foregroundColor(.appTextPrimary)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    .padding(.vertical, 16)
                    .padding(.trailing, 16)
            }
            .background(Color.appSurface)
            .cornerRadius(12)
            
            // Error message
            if let error = authViewModel.error {
                Text(error)
                    .font(.appCaption())
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            // Continue button
            Button(action: {
                Task {
                    await authViewModel.sendVerificationCode()
                }
            }) {
                HStack {
                    if authViewModel.isLoading {
                        ProgressView()
                            .tint(.black)
                    } else {
                        Text("Devam Et")
                            .font(.appBody())
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.appGold)
                .foregroundColor(.black)
                .cornerRadius(12)
            }
            .disabled(authViewModel.isLoading || authViewModel.phoneNumber.isEmpty)
            .opacity(authViewModel.phoneNumber.isEmpty ? 0.6 : 1)
        }
    }
    
    // MARK: - Verification Input View
    private var verificationInputView: some View {
        VStack(spacing: 24) {
            Text("Doğrulama Kodu")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            Text("Telefonunuza gelen 6 haneli kodu girin")
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            // Code Input
            TextField("XXXXXX", text: $authViewModel.verificationCode)
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundColor(.appTextPrimary)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .multilineTextAlignment(.center)
                .padding(.vertical, 16)
                .background(Color.appSurface)
                .cornerRadius(12)
                .onChange(of: authViewModel.verificationCode) { newValue in
                    // Auto-verify when 6 digits entered
                    if newValue.count == 6 {
                        Task {
                            await authViewModel.verifyCode()
                        }
                    }
                }
            
            // Error message
            if let error = authViewModel.error {
                Text(error)
                    .font(.appCaption())
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            // Verify button
            Button(action: {
                Task {
                    await authViewModel.verifyCode()
                }
            }) {
                HStack {
                    if authViewModel.isLoading {
                        ProgressView()
                            .tint(.black)
                    } else {
                        Text("Doğrula")
                            .font(.appBody())
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.appGold)
                .foregroundColor(.black)
                .cornerRadius(12)
            }
            .disabled(authViewModel.isLoading || authViewModel.verificationCode.count != 6)
            .opacity(authViewModel.verificationCode.count != 6 ? 0.6 : 1)
            
            // Back button
            Button(action: {
                authViewModel.loginStep = .phone
                authViewModel.verificationCode = ""
                authViewModel.error = nil
            }) {
                Text("Numarayı Değiştir")
                    .font(.appBody(14))
                    .foregroundColor(.appGold)
            }
        }
    }
    
    // MARK: - Select Method View
    private var selectMethodView: some View {
        VStack(spacing: 24) {
            Text("Giriş Yap")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            Text("Nasıl giriş yapmak istersiniz?")
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 12) {
                // Phone option
                Button(action: {
                    authViewModel.loginStep = .phone
                }) {
                    HStack(spacing: 16) {
                        Image(systemName: "phone.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.appGold)
                            .frame(width: 24)
                        
                        Text("Telefon ile Giriş")
                            .font(.appBody())
                            .foregroundColor(.appTextPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.appTextTertiary)
                    }
                    .padding(16)
                    .background(Color.appSurface)
                    .cornerRadius(12)
                }
                
                // Email option
                Button(action: {
                    authViewModel.loginStep = .email
                }) {
                    HStack(spacing: 16) {
                        Image(systemName: "envelope.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.appGold)
                            .frame(width: 24)
                        
                        Text("E-posta ile Giriş")
                            .font(.appBody())
                            .foregroundColor(.appTextPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.appTextTertiary)
                    }
                    .padding(16)
                    .background(Color.appSurface)
                    .cornerRadius(12)
                }
                
                // Apple Sign In
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { _ in
                    // Handled by our async method
                }
                .signInWithAppleButtonStyle(.white)
                .frame(height: 50)
                .cornerRadius(12)
                .onTapGesture {
                    Task {
                        await authViewModel.signInWithApple()
                    }
                }
            }
        }
    }
    
    // MARK: - Email Input View
    private var emailInputView: some View {
        VStack(spacing: 24) {
            Text(authViewModel.isSignUpMode ? "Hesap Oluştur" : "E-posta ile Giriş")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 16) {
                // Name field (only for sign up)
                if authViewModel.isSignUpMode {
                    TextField("Ad Soyad", text: $authViewModel.userName)
                        .font(.appBody())
                        .foregroundColor(.appTextPrimary)
                        .textContentType(.name)
                        .autocapitalization(.words)
                        .padding(16)
                        .background(Color.appSurface)
                        .cornerRadius(12)
                }
                
                // Email field
                TextField("E-posta", text: $authViewModel.email)
                    .font(.appBody())
                    .foregroundColor(.appTextPrimary)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding(16)
                    .background(Color.appSurface)
                    .cornerRadius(12)
                
                // Password field
                SecureField("Şifre", text: $authViewModel.password)
                    .font(.appBody())
                    .foregroundColor(.appTextPrimary)
                    .textContentType(authViewModel.isSignUpMode ? .newPassword : .password)
                    .padding(16)
                    .background(Color.appSurface)
                    .cornerRadius(12)
                
                // Confirm password (only for sign up)
                if authViewModel.isSignUpMode {
                    SecureField("Şifre Tekrar", text: $authViewModel.confirmPassword)
                        .font(.appBody())
                        .foregroundColor(.appTextPrimary)
                        .textContentType(.newPassword)
                        .padding(16)
                        .background(Color.appSurface)
                        .cornerRadius(12)
                }
            }
            
            // Error message
            if let error = authViewModel.error {
                Text(error)
                    .font(.appCaption())
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            // Success message
            if let success = authViewModel.successMessage {
                Text(success)
                    .font(.appCaption())
                    .foregroundColor(.green)
                    .multilineTextAlignment(.center)
            }
            
            // Submit button
            Button(action: {
                Task {
                    if authViewModel.isSignUpMode {
                        await authViewModel.signUpWithEmail()
                    } else {
                        await authViewModel.signInWithEmail()
                    }
                }
            }) {
                HStack {
                    if authViewModel.isLoading {
                        ProgressView()
                            .tint(.black)
                    } else {
                        Text(authViewModel.isSignUpMode ? "Hesap Oluştur" : "Giriş Yap")
                            .font(.appBody())
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.appGold)
                .foregroundColor(.black)
                .cornerRadius(12)
            }
            .disabled(authViewModel.isLoading || authViewModel.email.isEmpty || authViewModel.password.isEmpty)
            .opacity(authViewModel.email.isEmpty || authViewModel.password.isEmpty ? 0.6 : 1)
            
            // Toggle sign up / sign in
            Button(action: {
                authViewModel.isSignUpMode.toggle()
                authViewModel.error = nil
            }) {
                Text(authViewModel.isSignUpMode ? "Zaten hesabınız var mı? Giriş yapın" : "Hesabınız yok mu? Kayıt olun")
                    .font(.appBody(14))
                    .foregroundColor(.appGold)
            }
            
            // Forgot password (only for sign in)
            if !authViewModel.isSignUpMode {
                Button(action: {
                    Task {
                        await authViewModel.sendPasswordReset()
                    }
                }) {
                    Text("Şifremi Unuttum")
                        .font(.appBody(14))
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            // Back button
            Button(action: {
                authViewModel.loginStep = .selectMethod
                authViewModel.error = nil
            }) {
                Text("Geri")
                    .font(.appBody(14))
                    .foregroundColor(.appTextTertiary)
            }
        }
    }
    
    // MARK: - Apple Sign In Section
    private var appleSignInSection: some View {
        VStack(spacing: 16) {
            HStack {
                Rectangle()
                    .fill(Color.appTextTertiary)
                    .frame(height: 1)
                
                Text("veya")
                    .font(.appCaption())
                    .foregroundColor(.appTextTertiary)
                    .padding(.horizontal, 16)
                
                Rectangle()
                    .fill(Color.appTextTertiary)
                    .frame(height: 1)
            }
            
            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { _ in
                // Handled by our async method
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 50)
            .cornerRadius(12)
            .onTapGesture {
                Task {
                    await authViewModel.signInWithApple()
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    LoginSheetView()
        .environmentObject(AuthViewModel())
}

