import XCTest
@testable import Flashback

/// Sentry must stay off unless a Release device build has a real DSN and the
/// user kept crash reports on: the free plan's error quota and the privacy
/// promise both depend on it.
final class CrashReportingTests: XCTestCase {
    private let dsn = "https://key@o0.ingest.sentry.io/0"

    func testStartsOnlyForReleaseDeviceWithHTTPSDSNAndConsent() {
        XCTAssertEqual(CrashReporting.startDSN(rawDSN: " \(dsn)\n", userEnabled: true, isDebug: false, isSimulator: false), dsn)

        XCTAssertNil(CrashReporting.startDSN(rawDSN: dsn, userEnabled: true, isDebug: true, isSimulator: false))
        XCTAssertNil(CrashReporting.startDSN(rawDSN: dsn, userEnabled: true, isDebug: false, isSimulator: true))
        XCTAssertNil(CrashReporting.startDSN(rawDSN: dsn, userEnabled: false, isDebug: false, isSimulator: false))
        for raw: String? in [nil, "", "  ", "$(SENTRY_DSN)", "http://key@host/0"] {
            XCTAssertNil(CrashReporting.startDSN(rawDSN: raw, userEnabled: true, isDebug: false, isSimulator: false))
        }
    }

    func testThisDebugSimulatorBuildNeverStartsTheSDK() {
        // Defaults are this build's real flags: even a valid DSN is refused.
        XCTAssertNil(CrashReporting.startDSN(rawDSN: dsn, userEnabled: true))
        CrashReporting.start()
        XCTAssertFalse(CrashReporting.isRunning)
    }

    func testReleaseNameIsVersionPlusBuild() {
        XCTAssertEqual(CrashReporting.release(["CFBundleShortVersionString": "0.1.1", "CFBundleVersion": "8"]), "0.1.1+8")
    }
}
