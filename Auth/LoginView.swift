import SwiftUI

struct LoginView: View {
    @Environment(AuthStore.self) private var auth

    @State private var name: String = ""
    @State private var password: String = ""
    @State private var showPassword: Bool = false
    @State private var errorMessage: String? = nil
    @State private var isBusy: Bool = false

    @FocusState private var focused: Field?
    private enum Field { case name, password }

    var body: some View {
        ZStack {
            Color.brandBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    brandHeader
                    formCard
                    footerNote
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.top, 60)
                .padding(.bottom, Theme.Spacing.xl)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    // MARK: - Brand header
    private var brandHeader: some View {
        VStack(spacing: Theme.Spacing.md) {
            // M chip
            RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                .fill(Color.brandPrimary)
                .frame(width: 56, height: 56)
                .overlay(
                    Text("M")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.brandAccent)
                )
                .shadow(color: Color.brandPrimary.opacity(0.25), radius: 8, x: 0, y: 4)

            Text("E-Office Mandiri Taspen")
                .font(.system(size: Theme.FontSize.largeTitle, weight: .bold))
                .foregroundStyle(Color.brandText)
                .multilineTextAlignment(.center)

            Text("Masuk untuk melanjutkan")
                .font(.system(size: Theme.FontSize.body))
                .foregroundStyle(Color.brandTextMuted)
        }
    }

    // MARK: - Form card
    private var formCard: some View {
        VStack(spacing: Theme.Spacing.md) {
            // Username
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Username")
                    .font(.system(size: Theme.FontSize.small, weight: .semibold))
                    .foregroundStyle(Color.brandTextBody)
                TextField("e.g. admin", text: $name)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .textContentType(.username)
                    .focused($focused, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focused = .password }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.md)
                    .background(Color.brandSurfaceAlt)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                            .stroke(focused == .name ? Color.brandPrimary : Color.brandBorder,
                                    lineWidth: focused == .name ? 1.5 : 1)
                    )
            }

            // Password
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Password")
                    .font(.system(size: Theme.FontSize.small, weight: .semibold))
                    .foregroundStyle(Color.brandTextBody)
                HStack(spacing: 0) {
                    Group {
                        if showPassword {
                            TextField("••••••••", text: $password)
                        } else {
                            SecureField("••••••••", text: $password)
                        }
                    }
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .textContentType(.password)
                    .focused($focused, equals: .password)
                    .submitLabel(.go)
                    .onSubmit { Task { await submit() } }

                    Button(action: { showPassword.toggle() }) {
                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundStyle(Color.brandTextMuted)
                            .padding(.horizontal, Theme.Spacing.sm)
                    }
                    .accessibilityLabel(showPassword ? "Sembunyikan password" : "Tampilkan password")
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.md)
                .background(Color.brandSurfaceAlt)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                        .stroke(focused == .password ? Color.brandPrimary : Color.brandBorder,
                                lineWidth: focused == .password ? 1.5 : 1)
                )
            }

            if let errorMessage {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.brandDanger)
                    Text(errorMessage)
                        .font(.system(size: Theme.FontSize.small))
                        .foregroundStyle(Color.brandDanger)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(Theme.Spacing.md)
                .background(Color.brandDanger50)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Submit
            Button(action: { Task { await submit() } }) {
                HStack(spacing: Theme.Spacing.sm) {
                    if isBusy {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(isBusy ? "Memproses…" : "Masuk")
                        .font(.system(size: Theme.FontSize.title, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
                .background(canSubmit ? Color.brandPrimary : Color.brandPrimary.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
                .shadow(color: Color.brandPrimary.opacity(canSubmit ? 0.25 : 0), radius: 8, x: 0, y: 4)
            }
            .disabled(!canSubmit)
            .animation(.easeInOut(duration: 0.15), value: canSubmit)
            .padding(.top, Theme.Spacing.sm)
        }
        .padding(Theme.Spacing.xl)
        .background(Color.brandSurface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.xl, style: .continuous)
                .stroke(Color.brandBorder, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 18, x: 0, y: 6)
        .animation(.easeInOut(duration: 0.15), value: errorMessage)
    }

    private var footerNote: some View {
        Text("v1.0 · iOS pilot")
            .font(.system(size: Theme.FontSize.caption))
            .foregroundStyle(Color.brandTextFaint)
    }

    // MARK: - State helpers

    private var canSubmit: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !password.isEmpty &&
        !isBusy
    }

    private func submit() async {
        guard canSubmit else { return }
        focused = nil
        errorMessage = nil
        isBusy = true
        defer { isBusy = false }

        do {
            let result = try await auth.signIn(
                name: name.trimmingCharacters(in: .whitespaces),
                password: password
            )
            switch result {
            case .ok:
                // AuthStore flipped to .signedIn — ContentView swaps the root view.
                break
            case .needs2FA:
                // AuthStore flipped to .needsTwoFactor — ContentView will show 2FA screen
                // (placeholder for now; full 2FA screen lands in next iteration).
                break
            case .error(let message):
                errorMessage = message
            }
        } catch let err as APIError {
            errorMessage = err.errorDescription
        } catch {
            errorMessage = "Login gagal: \(error.localizedDescription)"
        }
    }
}

#Preview {
    LoginView()
        .environment(AuthStore())
}
