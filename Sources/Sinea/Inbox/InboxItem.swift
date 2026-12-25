import SineaCore
import SwiftUI

struct InboxItem: Identifiable, Equatable {
    enum Kind: Equatable {
        case update(AvailableUpdate)
        case milestone(Milestone)
        case learnedWords(Int)
        case permission(Capability)
        case trialEnding(daysLeft: Int)
        case trialEnded
        case licenseUnverified
    }

    let kind: Kind
    let date: Date
    let isRead: Bool

    var id: String {
        Self.id(of: kind)
    }

    static func id(of kind: Kind) -> String {
        switch kind {
        case .update(let update): "update-\(update.version)"
        case .milestone(let milestone): "milestone-\(milestone.day)-\(milestone.key)"
        case .learnedWords(let words): "words-\(words)"
        case .permission(let capability): "permission-\(capability.rawValue)"
        case .trialEnding: "trial-ending"
        case .trialEnded: "trial-ended"
        case .licenseUnverified: "license-unverified"
        }
    }

    var title: String {
        switch kind {
        case .update(let update): "Sinea \(update.version) is ready"
        case .milestone(let milestone): AccentedText.plain(milestone.headline)
        case .learnedWords(let words): "\(DisplayFormat.count(words)) words learned"
        case .permission(let capability): capability.problem
        case .trialEnding(let days): days <= 1 ? "Your trial ends tomorrow" : "Your trial ends in \(days) days"
        case .trialEnded: "Your trial has ended"
        case .licenseUnverified: "License not verified"
        }
    }

    var message: String {
        switch kind {
        case .update(let update):
            update.highlights.isEmpty ? "A new version is ready to install." : update.highlights.joined(separator: " · ")
        case .milestone(let milestone):
            milestone.message
        case .learnedWords:
            "Sinea picked them up from your writing and now suggests them as you trace."
        case .permission(.pasting):
            "Sinea needs Accessibility access to type what you write into other apps."
        case .permission(.trackpadContacts):
            "This version of macOS doesn’t share trackpad contacts with Sinea. The keyboard shortcut still works."
        case .permission(.wholeSentenceModel):
            "The sentence model isn’t installed in this build, so Sinea writes word by word."
        case .permission:
            "Open Settings to see what’s missing."
        case .trialEnding:
            "Writing keeps working after it ends. Buy a license whenever you’re ready."
        case .trialEnded:
            "Writing still works. Buy a license or enter a key to stop the daily reminder."
        case .licenseUnverified:
            "Sinea couldn’t reach the license server for two weeks. Connect to the internet and check again."
        }
    }

    var actionTitle: String {
        switch kind {
        case .update: "Install Update"
        case .milestone: "See Insights"
        case .learnedWords: "Open Dictionary"
        case .permission(.trackpadContacts): "Learn More"
        case .permission: "Fix in Settings"
        case .trialEnding, .trialEnded: "View License"
        case .licenseUnverified: "Check License"
        }
    }

    var symbol: String {
        switch kind {
        case .update: "arrow.down"
        case .milestone: "sparkles"
        case .learnedWords: Symbol.dictionary
        case .permission: "exclamationmark.triangle"
        case .trialEnding, .trialEnded, .licenseUnverified: Symbol.license
        }
    }

    var tint: Color {
        switch kind {
        case .update, .milestone: Palette.Signal.accentText
        case .learnedWords: Palette.Signal.success
        case .permission, .licenseUnverified: Palette.Signal.warning
        case .trialEnding, .trialEnded: Palette.Ink.secondary
        }
    }
}
