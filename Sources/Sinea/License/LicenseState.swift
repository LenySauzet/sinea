import Foundation

enum LicenseState: Equatable {
    case unconfigured
    case trial(ends: Date, daysLeft: Int)
    case trialExpired(ended: Date)
    case licensed(LicenseRecord)
    case unverified(LicenseRecord)
}
