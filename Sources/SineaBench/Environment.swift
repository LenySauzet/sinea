import Foundation

enum Environment {
    static func value(_ name: String) -> String? {
        ProcessInfo.processInfo.environment[name]
    }

    static func value<Value: LosslessStringConvertible>(_ name: String) -> Value? {
        value(name).flatMap(Value.init)
    }

    static func isSet(_ name: String) -> Bool {
        value(name) != nil
    }
}
