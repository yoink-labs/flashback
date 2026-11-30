import SwiftUI

/// A small About sheet reached from the info button on Home: what Flashback
/// is, the "Tip the devs" row, and the Privacy section (crash reports).
struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var tipping = false
    @AppStorage(CrashReporting.enabledKey) private var sendCrashReports = true
    var openTipJarOnAppear = false

    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "Version \(short) (\(build))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text("About")
                        .font(.flTitle)
                        .foregroundStyle(Palette.text)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button("Done") { dismiss() }
                        .buttonStyle(.text)
                }
                Text("Flashback is a party game: whose camera roll is it? It's free with nothing locked, needs no account, and keeps nothing.")
                    .font(.flBody)
                    .foregroundStyle(Palette.text2)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 0) {
                    TipTheDevsRow { tipping = true }
                }
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.media, style: .continuous))

                privacySection

                Text("Made by Yoink Labs · \(version)")
                    .font(.flCaption)
                    .foregroundStyle(Palette.text3)
            }
            .padding(20)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.bg.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .fontDesign(.rounded)
        .sheet(isPresented: $tipping) {
            TipJarView(store: .shared)
        }
        .onAppear { if openTipJarOnAppear { tipping = true } }
        .accessibilityIdentifier("about")
    }

    private var privacySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Privacy")
                .font(.flCaption)
                .foregroundStyle(Palette.text3)
                .accessibilityAddTraits(.isHeader)
            SettingsToggleRow(
                title: "Send crash reports",
                isOn: $sendCrashReports,
                caption: "If this is on, Flashback sends crash and error reports to Sentry so we can fix problems. They contain technical details only (device model, iOS version, what the app was doing): no photos, names or personal information. Changes take effect the next time you open Flashback.",
                identifier: "send-crash-reports"
            ) { EmptyView() }
            .padding(.horizontal, 16)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.media, style: .continuous))
        }
    }
}
