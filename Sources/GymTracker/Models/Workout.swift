import Foundation
import SwiftData

@Model
class Workout {
    var id: UUID
    var date: Date
    @Relationship(deleteRule: .cascade, inverse: \Exercise.workout)
    var exercises: [Exercise]

    init(date: Date = .now) {
        self.id = UUID()
        self.date = date
        self.exercises = []
    }

    var sortedExercises: [Exercise] {
        exercises.sorted { $0.order < $1.order }
    }

    var totalVolume: Double {
        exercises.reduce(0) { $0 + $1.totalVolume }
    }

    var exerciseCount: Int {
        exercises.count
    }
}
