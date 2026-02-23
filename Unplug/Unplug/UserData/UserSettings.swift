import Foundation
import SwiftData

@Model
final class UserSettings {
    var leftHanded: Bool = false
    var defaultSpeed: Int = 3
    var timerEnabled: Bool = false
    var timerDuration: Int = 4

    init(leftHanded: Bool = false, defaultSpeed: Int = 3, timerEnabled: Bool = false, timerDuration: Int = 4) {
        self.leftHanded = leftHanded
        self.defaultSpeed = defaultSpeed
        self.timerEnabled = timerEnabled
        self.timerDuration = timerDuration
    }
}
