import Foundation
import SwiftData

enum ExerciseType: String, Codable {
    case weighted    // barbell, dumbbell — uses reps + weight
    case bodyweight  // push-ups, pull-ups — uses reps only
    case timed       // plank, wall sit — uses time only
}

@Model
class Exercise {
    var id: UUID
    var name: String
    var type: ExerciseType
    var order: Int
    var workout: Workout?
    @Relationship(deleteRule: .cascade, inverse: \SetEntry.exercise)
    var sets: [SetEntry]
    @Relationship(deleteRule: .cascade, inverse: \Goal.exercise)
    var goal: Goal?

    init(name: String, type: ExerciseType = .weighted, order: Int = 0) {
        self.id = UUID()
        self.name = name
        self.type = type
        self.order = order
        self.sets = []
        self.goal = nil
    }

    var sortedSets: [SetEntry] {
        sets.sorted { $0.setNumber < $1.setNumber }
    }

    var totalVolume: Double {
        sets.reduce(0) { $0 + $1.volume }
    }

    var setCount: Int {
        sets.count
    }
}
