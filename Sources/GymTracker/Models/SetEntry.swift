import Foundation
import SwiftData

@Model
class SetEntry {
    var id: UUID
    var setNumber: Int
    var reps: Int?
    var weight: Double?
    var time: TimeInterval?
    var exercise: Exercise?

    init(setNumber: Int, reps: Int? = nil, weight: Double? = nil, time: TimeInterval? = nil) {
        self.id = UUID()
        self.setNumber = setNumber
        self.reps = reps
        self.weight = weight
        self.time = time
    }

    // Total volume for this set (reps × weight)
    var volume: Double {
        guard let r = reps, let w = weight else { return 0 }
        return Double(r) * w
    }

    var hasReps: Bool { reps != nil }
    var hasWeight: Bool { weight != nil }
    var hasTime: Bool { time != nil }

    var repsDisplay: String {
        guard let r = reps else { return "N/A" }
        return "\(r)"
    }

    var weightDisplay: String {
        guard let w = weight else { return "N/A" }
        return "\(Int(w)) lbs"
    }

    var timeDisplay: String {
        guard let t = time else { return "N/A" }
        let minutes = Int(t) / 60
        let seconds = Int(t) % 60
        return minutes > 0 ? "\(minutes)m \(seconds)s" : "\(seconds)s"
    }
}
