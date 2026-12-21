import SwiftUI

struct PermissionCard: View {
    let capability: Capability
    let symbol: String
    let purpose: String
    let permissions: PermissionCenter
    var isRequired = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var state: PermissionState {
        PermissionState(of: capability, in: permissions)
    }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 0) {
                header
                Divider().overlay(Palette.Line.separator).padding(.vertical, Space.m)
                footer
                    .frame(height: 30)
                    .animation(Motion.adaptive(Motion.grant, reduceMotion: reduceMotion), value: state)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: Space.m) {
            Image(systemName: symbol)
                .font(.system(size: 18))
                .foregroundStyle(Palette.Ink.primary)
                .frame(width: 36, height: 36)
                .background(RoundedRectangle(cornerRadius: Radius.row + 1, style: .continuous).fill(Palette.Surface.raised))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Space.xs) {
                HStack(spacing: Space.s) {
                    Text(capability.title).textRole(.headline).foregroundStyle(Palette.Ink.primary)
                    if isRequired {
                        Text("Required")
                            .textRole(.captionStrong)
                            .foregroundStyle(Palette.Ink.secondary)
                            .padding(.horizontal, 6)
                            .frame(height: 18)
                            .background(Capsule().fill(Palette.Surface.raised))
                    }
                }
                Text(purpose)
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let location = permissions.paneLocation(for: capability) {
                    Text(location).textRole(.caption).foregroundStyle(Palette.Ink.tertiary).padding(.top, Space.xxs)
                }
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        HStack(spacing: Space.s) {
            switch state {
            case .notAllowed:
                StatusLabel("Not allowed yet", status: .warning)
                Spacer()
                Button("Open System Settings") { permissions.resolve(capability) }
                    .buttonStyle(.primaryCapsule)
            case .waiting:
                StatusLabel("Waiting for you to turn on Sinea…", status: .checking)
                Spacer()
                Button("Open Again") { permissions.openSystemSettings(for: capability) }
                    .buttonStyle(.secondaryCapsule)
            case .granted:
                StatusLabel("Allowed", status: .success)
                Spacer()
            case .stillDenied:
                StatusLabel("macOS still says no", status: .warning)
                Spacer()
                Button("Copy App Path") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(Bundle.main.bundlePath, forType: .string)
                }
                .buttonStyle(.secondaryCapsule)
                Button("Open Again") { permissions.openSystemSettings(for: capability) }
                    .buttonStyle(.secondaryCapsule)
            }
        }
        .textRole(.callout)
    }
}
