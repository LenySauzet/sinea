import SwiftUI

struct LicenseSettings: View {
    let license: LicenseCenter
    @State private var key = ""
    @State private var confirmation: DestructiveConfirmation?
    @FocusState private var isKeyFocused: Bool

    var body: some View {
        if let configuration = license.configuration {
            SettingsPane {
                SettingsGroup {
                    status
                } footer: {
                    if isLicensed, license.failure != nil { failure }
                }
                if !isLicensed {
                    SettingsGroup("License key") {
                        SettingsRow {
                            keyField
                        } trailing: {
                            Button(license.operation == .activating ? "Activating…" : "Activate", action: activate)
                                .buttonStyle(.pill(.primary, size: .small, minWidth: 92))
                                .disabled(key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || license.operation != nil)
                        }
                    } footer: {
                        if license.failure == nil {
                            Text("After you buy Sinea, you receive your license key by email.")
                                .textRole(.caption)
                                .foregroundStyle(Palette.Ink.tertiary)
                        } else {
                            failure
                        }
                    }
                }
                if let portal = configuration.portalURL {
                    SettingsGroup {
                        SettingsRow("Manage in Customer Portal", detail: "Your key, its activations and your invoices.") {
                            Link(destination: portal) {
                                Image(systemName: "arrow.up.right")
                            }
                            .buttonStyle(.icon())
                            .richTooltip("Open in browser")
                            .accessibilityLabel("Manage in Customer Portal")
                        }
                    }
                }
            }
            .destructiveConfirmation($confirmation)
        }
    }

    private var isLicensed: Bool {
        if case .licensed = license.state { return true }
        if case .unverified = license.state { return true }
        return false
    }

    private var status: some View {
        SettingsRow {
            HStack(spacing: Space.m) {
                Image(systemName: badge.symbol)
                    .font(.system(size: 14))
                    .foregroundStyle(badge.color)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(badge.color.opacity(0.14)))
                    .accessibilityHidden(true)
                SettingsLabel(title: headline, detail: detail)
            }
        } trailing: {
            statusAction
        }
    }

    @ViewBuilder
    private var statusAction: some View {
        switch license.state {
        case .trial:
            buy(.ghost)
        case .trialExpired:
            buy(.primary)
        case .licensed(let record):
            Button(license.operation == .deactivating ? "Deactivating…" : "Deactivate This Mac") {
                confirmation = DestructiveConfirmation(
                    title: "Deactivate Sinea on \(record.machine)?",
                    message: "This frees one of your key’s activations. Enter the key again to reactivate this Mac.",
                    verb: "Deactivate"
                ) { Task { await license.deactivate() } }
            }
            .buttonStyle(.pill(.ghost, size: .small))
            .disabled(license.operation != nil)
        case .unverified:
            Button(license.operation == .validating ? "Checking…" : "Check Now") { Task { await license.checkNow() } }
                .buttonStyle(.pill(.ghost, size: .small))
                .disabled(license.operation != nil)
        case .unconfigured:
            EmptyView()
        }
    }

    @ViewBuilder
    private func buy(_ kind: PillButtonStyle.Kind) -> some View {
        if let url = license.configuration?.purchaseURL {
            Link("Buy Sinea", destination: url).buttonStyle(.pill(kind, size: .small))
        }
    }

    private var badge: (symbol: String, color: Color) {
        switch license.state {
        case .trial: ("hourglass", Palette.Signal.accentText)
        case .trialExpired: ("hourglass.bottomhalf.filled", Palette.Signal.warning)
        case .licensed: ("checkmark.seal.fill", Palette.Signal.success)
        case .unverified, .unconfigured: ("exclamationmark.triangle.fill", Palette.Signal.warning)
        }
    }

    private var headline: String {
        switch license.state {
        case .trial(_, let daysLeft): "Free trial · \(DisplayFormat.counted(daysLeft, "day", "days")) left"
        case .trialExpired: "Your trial has ended"
        case .licensed(let record): record.email.map { "Licensed to \($0)" } ?? "Licensed"
        case .unverified: "License not verified"
        case .unconfigured: ""
        }
    }

    private var detail: String {
        switch license.state {
        case .trial(let ends, _): "Everything works until \(Self.day(ends)). Buy Sinea to keep writing after that."
        case .trialExpired: "Sinea still works and your data stays on this Mac. Buy a license or enter your key to stop the reminders."
        case .licensed(let record): "Key \(record.displayKey) · active on \(record.machine)"
        case .unverified(let record):
            "Last checked on \(Self.day(record.validatedAt)). Connect to the internet so Sinea can check your license."
        case .unconfigured: ""
        }
    }

    private var failure: some View {
        Text(license.failure ?? "")
            .textRole(.caption)
            .foregroundStyle(Palette.Signal.critical)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var keyField: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
        return TextField(
            "License key", text: $key,
            prompt: Text("Paste your license key").font(.system(size: 12.5)).foregroundStyle(Palette.Ink.tertiary)
        )
        .textFieldStyle(.plain)
        .font(.system(size: 12.5, design: .monospaced))
        .foregroundStyle(Palette.Ink.primary)
        .focused($isKeyFocused)
        .onSubmit(activate)
        .disabled(license.operation != nil)
        .padding(.horizontal, 10)
        .frame(height: 30)
        .background(shape.fill(Palette.Surface.base))
        .overlay(shape.strokeBorder(Palette.Line.separator, lineWidth: 0.5))
        .focusRing(isKeyFocused, in: shape)
        .accessibilityLabel("License key")
    }

    private func activate() {
        let entered = key
        Task {
            await license.activate(entered)
            if license.failure == nil { key = "" }
        }
    }

    private static func day(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "en_GB")))
    }
}
