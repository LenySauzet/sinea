import SwiftUI

struct SummonStep: View {
    let model: OnboardingModel
    @Bindable var settings: SettingsStore
    let permissions: PermissionCenter
    let isKeyboardOpen: () -> Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasTriedShortcut = false
    @State private var recorder: ShortcutRecorderModel

    init(
        model: OnboardingModel, settings: SettingsStore, hotKey: HotKey, permissions: PermissionCenter, isKeyboardOpen: @escaping () -> Bool
    ) {
        self.model = model
        self.settings = settings
        self.permissions = permissions
        self.isKeyboardOpen = isKeyboardOpen
        _recorder = State(initialValue: ShortcutRecorderModel(settings: settings, hotKey: hotKey))
    }

    var body: some View {
        VStack(spacing: 0) {
            SettingRow(title: "Shortcut", detail: shortcutDetail, detailIsWarning: recorder.problem != nil) {
                HStack(spacing: Space.s) {
                    if hasTriedShortcut {
                        Image(systemName: Symbol.granted)
                            .foregroundStyle(Palette.Signal.success)
                            .symbolEffect(.bounce, options: .nonRepeating, value: reduceMotion ? false : hasTriedShortcut)
                            .accessibilityLabel("Works")
                    }
                    ShortcutField(model: recorder, settings: settings)
                }
            }
            divider
            SettingRow(title: "Swipe down with three fingers") {
                Toggle("Swipe down with three fingers", isOn: $settings.opensWithSwipe).labelsHidden()
            }
            divider
            SettingRow(title: "Show the pill at the bottom of the screen") {
                HStack(spacing: Space.m) {
                    PillPreview(isShown: settings.showsPill)
                    Toggle("Show the pill at the bottom of the screen", isOn: $settings.showsPill).labelsHidden()
                }
            }
            divider
            SettingRow(title: "Open Sinea at login", detail: permissions.loginItemError, detailIsWarning: true) {
                Toggle("Open Sinea at login", isOn: Binding(get: { permissions.launchesAtLogin }, set: permissions.setLaunchesAtLogin))
                    .labelsHidden()
            }
            divider
            SettingRow(title: "Show in the menu bar", detail: "If you hide it, open Sinea from Spotlight.") {
                Toggle("Show in the menu bar", isOn: $settings.showsMenuBarItem).labelsHidden()
            }
        }
        .toggleStyle(.switch)
        .controlSize(.small)
        .padding(.vertical, Space.xs)
        .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.Surface.card))
        .overlay(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).strokeBorder(Palette.Line.hairline, lineWidth: 1))
        .onAppear {
            if model.offersLoginItem(), !permissions.launchesAtLogin { permissions.setLaunchesAtLogin(true) }
        }
        .onChange(of: isKeyboardOpen()) { _, isOpen in
            if isOpen { hasTriedShortcut = true }
        }
        .onChange(of: settings.shortcut) { hasTriedShortcut = false }
    }

    private var shortcutDetail: String? {
        if let problem = recorder.problem { return problem }
        if settings.shortcut == nil {
            return settings.opensWithSwipe ? "Optional, the swipe already opens Sinea" : "Click to set one, so Sinea opens from any app"
        }
        return hasTriedShortcut ? nil : "Press it now to try"
    }

    private var divider: some View {
        Divider().overlay(Palette.Line.separator).padding(.leading, Space.l)
    }
}
