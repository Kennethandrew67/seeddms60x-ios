# E-Office Mandiri Taspen — iOS (SwiftUI)

Native iOS port of the Expo/React Native E-Office app. Targets **iOS 17+** and uses SwiftUI, async/await, and the @Observable macro.

This is the **pilot vertical slice**: foundation (theme + networking + auth) + the **Login screen** end-to-end. Once you confirm it builds and the login flow works, the remaining screens (Inbox / Letter Detail / 2FA / Tabs) will be ported the same way.

## How to bring this into Xcode

1. **Create a new project** in Xcode:
   - File → New → Project → iOS → App
   - Product Name: `SeedDMSMobile` (or whatever you prefer; the files don't reference a specific module name).
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Minimum Deployment: **iOS 17.0**
   - Storage: None / Core Data later if needed
2. **Replace** the default `ContentView.swift` and `<Name>App.swift` with the files in this folder.
3. **Drag the rest of the folders** (`Theme/`, `Storage/`, `Networking/`, `Models/`, `Auth/`) into the Xcode project navigator. Make sure "Copy items if needed" is checked and the app target is selected.
4. **Info.plist** — add an `NSAppTransportSecurity` exception if your backend uses a self-signed cert (the production backend at `eo.mantap.val.id` should already have a valid Let's Encrypt cert, so this is usually not needed).
5. **Build + run** on a simulator or device.

The backend URL is hardcoded to `https://eo.mantap.val.id` (matches the Expo `apiBase`). To override per build, you can move it to `Info.plist` later via `Bundle.main.infoDictionary`.

## File map

```
SeedDMSMobile/
├── SeedDMSMobileApp.swift   # @main entry point
├── ContentView.swift         # Auth gate: shows LoginView when signed-out, placeholder Inbox when signed-in
├── Theme/
│   └── Theme.swift           # Mandiri Taspen brand tokens (mirrors RN lib/theme.ts)
├── Storage/
│   └── Keychain.swift        # Keychain wrapper (replaces expo-secure-store)
├── Networking/
│   ├── APIClient.swift       # URLSession wrapper with cookie injection (replaces axios)
│   └── APIError.swift        # Typed errors
├── Models/
│   └── User.swift            # StoredUser model
└── Auth/
    ├── AuthStore.swift       # @Observable global auth state (load/save/clear session)
    └── LoginView.swift       # The pilot screen
```

## What the pilot covers

- ✅ Mandiri brand palette as SwiftUI `Color` extensions.
- ✅ Keychain storage for the `mydms_session` cookie + the cached `StoredUser`.
- ✅ Async `login(name:password:)` that calls `POST /op/op.Login.php?format=json` and decodes the three result shapes (`ok` / `needs2fa` / `error`).
- ✅ AuthStore that hydrates the session at app launch and exposes `signIn` / `signOut`.
- ✅ Login screen with brand chip, username + password fields, show-password toggle, inline error box, and loading button — visually matches the Expo version.

## What's NOT in the pilot (next steps)

- 2FA screen (TwoFactorChallenge)
- Inbox screen + pull-to-refresh
- Letter Detail screen + WebView preview
- ActionSheet (Approve/Reject/Dispose/Forward/Complete)
- Signature pad (will use `PKCanvasView` from PencilKit — much better than the RN WebView canvas)
- Riwayat / Buat tabs

Once you confirm the pilot builds and logs in successfully, send a "next" and I'll ship the rest in the same style.
