import SwiftUI

struct SignUpView: View {
    @EnvironmentObject private var session: SessionManager
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            // Light yellow background full screen
            Color.yellow.opacity(0.15)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Dark green "pickle" title matching LoginView
                Text("pickle")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundColor(Color(.systemGreen).darker)
                    .accessibilityLabel("Pickle")

                Text("Create Account")
                    .font(.largeTitle).bold()

                VStack(spacing: 12) {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                        .textFieldStyle(.roundedBorder)

                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textContentType(.newPassword)
                        .textFieldStyle(.roundedBorder)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.footnote)
                }

                Button {
                    Task { await signUp() }
                } label: {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Create Account")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading || name.isEmpty || email.isEmpty || password.isEmpty)

                Spacer()
            }
            .padding()
        }
    }

    @MainActor
    private func signUp() async {
        errorMessage = nil
        isLoading = true
        do {
            try await session.signUp(email: email, password: password, name: name)
        } catch {
            errorMessage = "Sign up failed. Please try again."
        }
        isLoading = false
    }
}

// Match LoginView's dark green helper locally
private extension Color {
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
