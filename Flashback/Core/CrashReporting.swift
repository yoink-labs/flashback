import Foundation
import Sentry

/// Sentry crash and error reporting, modeled on Grain's.
///
/// Errors and crashes only: no tracing, profiling, session replay, app-hang
/// reports, screenshots, view hierarchy or PII. The free Sentry plan has a
/// small monthly error quota, so everything else stays off.
///
/// Does nothing unless all of these hold:
/// - the build has an `https://` DSN (`SENTRY_DSN` build setting → `SentryDSN`
///   Info.plist key; empty in git, so CI and local builds stay off),
/// - it is a Release build running on a device (TestFlight), never Debug or
///   the Simulator,
/// - the user left "Send crash reports" on (About → Privacy). Changes apply
///   on the next launch.
enum CrashReporting {
    static let enabledKey = "flashback.crashReportsEnabled"

    #if DEBUG
    static let isDebugBuild = true
    #else
    static let isDebugBuild = false
    #endif

    #if targetEnvironment(simulator)
    static let isSimulator = true
    #else
    static let isSimulator = false
    #endif

    /// The DSN from Info.plist, or nil when it is empty or not `https://`.
    static func dsn(from raw: Any?) -> String? {
        guard let value = (raw as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
              value.hasPrefix("https://") else { return nil }
        return value
    }

    static func userEnabled(_ defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: enabledKey) as? Bool ?? true
    }

    /// The DSN to start with, or nil when the SDK must stay off.
    static func startDSN(
        rawDSN: Any?,
        userEnabled: Bool,
        isDebug: Bool = isDebugBuild,
        isSimulator: Bool = isSimulator
    ) -> String? {
        guard !isDebug, !isSimulator, userEnabled else { return nil }
        return dsn(from: rawDSN)
    }

    /// `CFBundleShortVersionString+CFBundleVersion`, e.g. `0.1.1+8`.
    static func release(_ info: [String: Any]?) -> String {
        let short = info?["CFBundleShortVersionString"] as? String ?? "0"
        let build = info?["CFBundleVersion"] as? String ?? "0"
        return "\(short)+\(build)"
    }

    static var isRunning: Bool { SentrySDK.isEnabled }

    static func start() {
        guard let dsn = startDSN(
            rawDSN: Bundle.main.object(forInfoDictionaryKey: "SentryDSN"),
            userEnabled: userEnabled()
        ) else { return }
        let release = release(Bundle.main.infoDictionary)

        SentrySDK.start { options in
            options.dsn = dsn
            options.environment = "testflight" // not on the App Store yet
            options.releaseName = release
            options.sendDefaultPii = false
            options.maxBreadcrumbs = 20
            // Errors and crashes only.
            options.tracesSampleRate = 0
            options.enableAutoSessionTracking = false
            options.enableAppHangTracking = false
            options.sessionReplay.sessionSampleRate = 0
            options.sessionReplay.onErrorSampleRate = 0
            options.attachScreenshot = false
            options.attachViewHierarchy = false
            // HTTP 5xx responses from our own Worker are not app crashes; they
            // would eat the error quota and carry request URLs.
            options.enableCaptureFailedRequests = false
        }
    }
}
