import ClerkKit
import SwiftUI

@main struct FlashbackApp: App {
    @StateObject private var room = RoomStore()
    @StateObject private var account = AccountStore()
    @Environment(\.scenePhase) private var phase
    // Same shared Yoink Labs publishable key as Split. Sign-in is optional.
    init() {
        // First, so a crash during the rest of launch is still reported.
        // Off in Debug, the Simulator, without a DSN, or when turned off in About.
        CrashReporting.start()
        Clerk.configure(publishableKey: "pk_live_Y2xlcmsueW9pbmtsYWJzLmRldiQ")
        // Finish tips StoreKit delivers outside the tip sheet (Ask to Buy
        // approvals, transactions left unfinished by a previous launch).
        Task { @MainActor in TipJarStore.shared.startObservingTransactions() }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(room)
                .environmentObject(account)
                .tint(Palette.accent)
                .task { await account.restore() }
                .task { room.resume() }
                .onOpenURL { room.open(url: $0) }
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { if let url = $0.webpageURL { room.open(url: url) } }
                .onChange(of: phase) { _, new in
                    if new == .active, room.session != nil, room.connection != .open { room.connect() }
                }
        }
    }
}
