import SwiftUI

@main
struct SeedDMSMobileApp: App {
    @State private var auth = AuthStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(auth)
                .onAppear { auth.bootstrap() }
        }
    }
}
