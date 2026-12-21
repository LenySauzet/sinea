import AppKit
import Carbon.HIToolbox
import SwiftUI
import Testing

@testable import Sinea

struct ShortcutTests {
    private let space = UInt16(kVK_Space)
    private let k = UInt16(kVK_ANSI_K)

    @Test func describesItselfWithGlyphsInMacOSOrder() {
        let shortcut = Shortcut(keyCode: k, modifiers: [.command, .shift, .option, .control], character: "k")
        #expect(shortcut.keys == ["⌃", "⌥", "⇧", "⌘", "K"])
        #expect(shortcut.title == "⌃⌥⇧⌘ K")
        #expect(shortcut.spokenTitle == "Control Option Shift Command K")
        #expect(Shortcut.optionSpace.title == "⌥ Space")
        #expect(Shortcut.optionSpace.keyboardShortcut?.key == .space)
        #expect(Shortcut(keyCode: UInt16(kVK_F5), modifiers: []).keyboardShortcut == nil)
    }

    @Test func acceptsCommonGlobalShortcuts() {
        for shortcut in [
            Shortcut.optionSpace, Shortcut(keyCode: space, modifiers: [.control, .option]),
            Shortcut(keyCode: space, modifiers: [.shift, .command]),
            Shortcut(keyCode: k, modifiers: [.control, .option], character: "k"), Shortcut(keyCode: UInt16(kVK_F5), modifiers: []),
        ] {
            #expect(ShortcutConflict.find(for: shortcut, reserved: []) == nil, "\(shortcut.title)")
        }
    }

    @Test func rejectsShortcutsThatWouldTypeOrClash() {
        #expect(ShortcutConflict.find(for: Shortcut(keyCode: k, modifiers: [], character: "k"), reserved: []) == .needsModifier)
        #expect(ShortcutConflict.find(for: Shortcut(keyCode: space, modifiers: [.shift]), reserved: []) == .needsModifier)
        #expect(ShortcutConflict.find(for: Shortcut(keyCode: k, modifiers: [.option], character: "k"), reserved: []) == .typesCharacter)
        #expect(ShortcutConflict.find(for: Shortcut(keyCode: k, modifiers: [.command], character: "k"), reserved: []) == .taken)
        #expect(ShortcutConflict.find(for: Shortcut(keyCode: space, modifiers: [.command]), reserved: []) == .taken)
        #expect(ShortcutConflict.find(for: Shortcut(keyCode: k, modifiers: [.shift, .command], character: "k"), reserved: []) == .taken)
        let spotlightLike = Shortcut(keyCode: space, modifiers: [.control, .option])
        #expect(ShortcutConflict.find(for: spotlightLike, reserved: [Shortcut(keyCode: space, modifiers: [.option, .control])]) == .taken)
    }

    @Test func theConflictMessageNamesTheShortcutAndTheFix() {
        #expect(
            ShortcutConflict.taken.message(for: .optionSpace)
                == "⌥ Space is already used by another app or by macOS. Choose another shortcut.")
    }

    @Test func recordingSavesAFreeShortcutAndStops() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        let recorder = ShortcutRecorderModel(settings: settings, hotKey: HotKey()) { [] }
        recorder.start()
        #expect(recorder.isRecording)
        recorder.press(keyCode: k, modifiers: [.control, .option, .capsLock], characters: "k")
        #expect(!recorder.isRecording)
        #expect(settings.shortcut?.title == "⌃⌥ K")
        #expect(recorder.problem == nil)
    }

    @Test func aConflictKeepsTheCurrentShortcutAndExplainsWhy() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        let taken = Shortcut(keyCode: space, modifiers: [.control])
        let recorder = ShortcutRecorderModel(settings: settings, hotKey: HotKey()) { [taken] }
        recorder.start()
        recorder.press(keyCode: space, modifiers: [.control], characters: " ")
        #expect(settings.shortcut == .optionSpace)
        #expect(recorder.problem == "⌃ Space is already used by another app or by macOS. Choose another shortcut.")
        recorder.start()
        recorder.press(keyCode: space, modifiers: [.option], characters: " ")
        #expect(recorder.problem == nil)
    }

    @Test func escapeCancelsAndDeleteClears() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        let recorder = ShortcutRecorderModel(settings: settings, hotKey: HotKey()) { [] }
        recorder.start()
        recorder.press(keyCode: UInt16(kVK_Escape), modifiers: [], characters: "\u{1b}")
        #expect(!recorder.isRecording)
        #expect(settings.shortcut == .optionSpace)
        recorder.start()
        recorder.press(keyCode: UInt16(kVK_Delete), modifiers: [], characters: "\u{7f}")
        #expect(settings.shortcut == nil)
        #expect(!recorder.isRecording)
    }
}
