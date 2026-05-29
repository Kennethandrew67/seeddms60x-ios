import SwiftUI

struct ContentView: View {
    @Environment(AuthStore.self) private var auth

    var body: some View {
        switch auth.phase {
        case .loading:
            ZStack {
                Color.brandBackground.ignoresSafeArea()
                ProgressView().tint(.brandPrimary)
            }

        case .signedOut:
            LoginView()

        case .needsTwoFactor:
            // Placeholder — full 2FA screen lands in the next iteration.
            VStack(spacing: Theme.Spacing.lg) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(Color.brandPrimary)
                Text("2FA challenge belum diimplementasi di pilot")
                    .font(.system(size: Theme.FontSize.body))
                    .foregroundStyle(Color.brandTextBody)
                Button("Kembali") { auth.signOut() }
                    .buttonStyle(.borderedProminent)
                    .tint(.brandPrimary)
            }
            .padding(Theme.Spacing.xl)

        case .signedIn(let user):
            // Placeholder Inbox so the pilot is end-to-end runnable.
            NavigationStack {
                VStack(spacing: Theme.Spacing.lg) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Color.brandSuccess)
                    Text("Berhasil masuk")
                        .font(.system(size: Theme.FontSize.largeTitle, weight: .bold))
                        .foregroundStyle(Color.brandText)
                    Text(user.fullName)
                        .font(.system(size: Theme.FontSize.body))
                        .foregroundStyle(Color.brandTextBody)
                    Text("@\(user.login)")
                        .font(.system(size: Theme.FontSize.small))
                        .foregroundStyle(Color.brandTextMuted)
                }
                .padding(Theme.Spacing.xl)
                .navigationTitle("Dashboard")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Keluar") { auth.signOut() }
                            .tint(.brandDanger)
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView().environment(AuthStore())
}
