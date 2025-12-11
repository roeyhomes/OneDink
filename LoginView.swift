import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var session: SessionManager
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            // Light yellow background full screen
            Color.yellow.opacity(0.15)
                .ignoresSafeArea()

            VStack(alignment: .center, spacing: 0) {
                // Smaller top spacer to move content higher
                Spacer().frame(height: 8)

                VStack(spacing: 10) {
                    // Dark green "pickle" text above the logo
                    Text("OneDink")
                        .font(.system(size: 40, weight: .black, design: .rounded))
                        .foregroundColor(Color(.systemGreen).darker)
                        .accessibilityLabel("OneDink")

                    // Logo above "Login"
                    Image("Pickle")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 120, maxHeight: 120)
                        .accessibilityHidden(true)

                    // Pull the login label closer to the logo
                    Text("Login")
                        .font(.largeTitle).bold()
                        .padding(.top, -6)
                        .foregroundColor(.black)

                    VStack(spacing: 10) {
                        TextField("Email", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .textFieldStyle(.roundedBorder)

                        SecureField("Password", text: $password)
                            .textContentType(.password)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.top, 0)

                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.footnote)
                            .padding(.top, 2)
                    }

                    Button {
                        Task { await login() }
                    } label: {
                        if isLoading {
                            ProgressView()
                        } else {
                            Text("Sign In")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.black)               // high contrast on light background
                    .foregroundColor(.white)     // button label color
                    .disabled(isLoading || email.isEmpty || password.isEmpty)

                    NavigationLink("Create an Account") {
                        SignUpView()
                    }
                    .padding(.top, 6)
                    .foregroundColor(.black)
                }
                .frame(maxWidth: 420)
                .padding(.horizontal)
                .padding(.top, 4)

                // Add a flexible spacer below to keep content high
                Spacer()
            }
        }
    }

    @MainActor
    private func login() async {
        errorMessage = nil
        isLoading = true
        do {
            try await session.login(email: email, password: password)
        } catch {
            errorMessage = "Login failed. Please try again."
        }
        isLoading = false
    }
}

private extension Color {
    // Simple darker variant helper
    var darker: Color {
        Color(UIColor(self).withAlphaComponent(1.0)).opacity(1.0).blend(with: .black, amount: 0.3)
    }

    func blend(with color: Color, amount: CGFloat) -> Color {
        let from = UIColor(self)
        let to = UIColor(color)
        var fr: CGFloat = 0, fg: CGFloat = 0, fb: CGFloat = 0, fa: CGFloat = 0
        var tr: CGFloat = 0, tg: CGFloat = 0, tb: CGFloat = 0, ta: CGFloat = 0
        from.getRed(&fr, green: &fg, blue: &fb, alpha: &fa)
        to.getRed(&tr, green: &tg, blue: &tb, alpha: &ta)
        let r = fr + (tr - fr) * amount
        let g = fg + (tg - fg) * amount
        let b = fb + (tb - fb) * amount
        let a = fa + (ta - fa) * amount
        return Color(red: Double(r), green: Double(g), blue: Double(b), opacity: Double(a))
    }
}

