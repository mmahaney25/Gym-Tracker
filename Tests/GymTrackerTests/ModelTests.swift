import Testing
import Foundation
import SwiftData
@testable import GymTracker

@Suite("Gym Tracker Model Tests")
struct ModelTests {

    // Helper: create an in-memory ModelContainer
    func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Workout.self, Exercise.self, SetEntry.self, Goal.self,
            configurations: config
        )
    }

    // MARK: - Workout Tests

    @Test("Workout initializes with correct defaults")
    func workoutInit() {
        let workout = Workout()
        #expect(workout.exercises.isEmpty)
        #expect(workout.exerciseCount == 0)
        #expect(workout.totalVolume == 0)
    }

    @Test("Workout stores date")
    func workoutDate() {
        let date = Date(timeIntervalSince1970: 1000000)
        let workout = Workout(date: date)
        #expect(workout.date == date)
    }

    // MARK: - Exercise Tests

    @Test("Exercise initializes with correct defaults")
    func exerciseInit() {
        let exercise = Exercise(name: "Bench Press", type: .weighted, order: 0)
        #expect(exercise.name == "Bench Press")
        #expect(exercise.type == .weighted)
        #expect(exercise.order == 0)
        #expect(exercise.sets.isEmpty)
        #expect(exercise.goal == nil)
        #expect(exercise.setCount == 0)
        #expect(exercise.totalVolume == 0)
    }

    @Test("Exercise types cover all cases")
    func exerciseTypes() {
        let weighted = Exercise(name: "Squat", type: .weighted)
        let bodyweight = Exercise(name: "Push-ups", type: .bodyweight)
        let timed = Exercise(name: "Plank", type: .timed)

        #expect(weighted.type == .weighted)
        #expect(bodyweight.type == .bodyweight)
        #expect(timed.type == .timed)
    }

    // MARK: - SetEntry Tests

    @Test("SetEntry with all fields populated")
    func setEntryFull() {
        let set = SetEntry(setNumber: 1, reps: 10, weight: 135.0, time: nil)
        #expect(set.setNumber == 1)
        #expect(set.reps == 10)
        #expect(set.weight == 135.0)
        #expect(set.time == nil)
        #expect(set.hasReps == true)
        #expect(set.hasWeight == true)
        #expect(set.hasTime == false)
    }

    @Test("SetEntry with nil reps (timed exercise)")
    func setEntryTimedExercise() {
        let set = SetEntry(setNumber: 1, reps: nil, weight: nil, time: 60.0)
        #expect(set.reps == nil)
        #expect(set.weight == nil)
        #expect(set.time == 60.0)
        #expect(set.hasReps == false)
        #expect(set.hasWeight == false)
        #expect(set.hasTime == true)
    }

    @Test("SetEntry with nil weight (bodyweight exercise)")
    func setEntryBodyweight() {
        let set = SetEntry(setNumber: 1, reps: 15, weight: nil, time: nil)
        #expect(set.reps == 15)
        #expect(set.weight == nil)
        #expect(set.hasReps == true)
        #expect(set.hasWeight == false)
    }

    @Test("SetEntry volume calculation")
    func setEntryVolume() {
        let set1 = SetEntry(setNumber: 1, reps: 10, weight: 135.0)
        #expect(set1.volume == 1350.0)

        // Volume is 0 when reps or weight is nil
        let set2 = SetEntry(setNumber: 2, reps: nil, weight: 135.0)
        #expect(set2.volume == 0)

        let set3 = SetEntry(setNumber: 3, reps: 10, weight: nil)
        #expect(set3.volume == 0)
    }

    @Test("SetEntry display strings")
    func setEntryDisplayStrings() {
        let set = SetEntry(setNumber: 1, reps: 10, weight: 135.0, time: 90.0)
        #expect(set.repsDisplay == "10")
        #expect(set.weightDisplay == "135 lbs")
        #expect(set.timeDisplay == "1m 30s")

        let nilSet = SetEntry(setNumber: 2)
        #expect(nilSet.repsDisplay == "N/A")
        #expect(nilSet.weightDisplay == "N/A")
        #expect(nilSet.timeDisplay == "N/A")
    }

    @Test("SetEntry time display for seconds only")
    func setEntryTimeSeconds() {
        let set = SetEntry(setNumber: 1, time: 45.0)
        #expect(set.timeDisplay == "45s")
    }

    // MARK: - Goal Tests

    @Test("Goal initializes with empty text")
    func goalInit() {
        let goal = Goal()
        #expect(goal.text == "")
        #expect(goal.isEmpty == true)
    }

    @Test("Goal with text is not empty")
    func goalWithText() {
        let goal = Goal(text: "Add 5 lbs next time")
        #expect(goal.text == "Add 5 lbs next time")
        #expect(goal.isEmpty == false)
    }

    @Test("Goal isEmpty handles whitespace")
    func goalWhitespace() {
        let goal = Goal(text: "   \n  ")
        #expect(goal.isEmpty == true)
    }

    // MARK: - Relationship Tests

    @Test("Workout contains exercises")
    @MainActor
    func workoutExerciseRelationship() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let workout = Workout()
        let exercise = Exercise(name: "Bench Press", type: .weighted, order: 0)
        workout.exercises.append(exercise)

        context.insert(workout)
        try context.save()

        #expect(workout.exercises.count == 1)
        #expect(workout.exercises.first?.name == "Bench Press")
        #expect(exercise.workout == workout)
    }

    @Test("Exercise contains sets and goal")
    @MainActor
    func exerciseSetGoalRelationship() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let workout = Workout()
        let exercise = Exercise(name: "Squat", type: .weighted, order: 0)
        let set1 = SetEntry(setNumber: 1, reps: 10, weight: 135.0)
        let set2 = SetEntry(setNumber: 2, reps: 8, weight: 145.0)
        let goal = Goal(text: "Hit 155 next time")

        workout.exercises.append(exercise)
        exercise.sets.append(contentsOf: [set1, set2])
        exercise.goal = goal

        context.insert(workout)
        try context.save()

        #expect(exercise.sets.count == 2)
        #expect(exercise.goal?.text == "Hit 155 next time")
        #expect(set1.exercise == exercise)
        #expect(goal.exercise == exercise)
    }

    @Test("Exercise totalVolume sums all sets")
    func exerciseTotalVolume() {
        let exercise = Exercise(name: "Bench", type: .weighted)
        let set1 = SetEntry(setNumber: 1, reps: 10, weight: 100.0)  // 1000
        let set2 = SetEntry(setNumber: 2, reps: 8, weight: 120.0)   // 960
        exercise.sets.append(contentsOf: [set1, set2])

        #expect(exercise.totalVolume == 1960.0)
    }

    @Test("Sorted sets returns sets in order")
    func sortedSets() {
        let exercise = Exercise(name: "Bench", type: .weighted)
        let set3 = SetEntry(setNumber: 3, reps: 6, weight: 155.0)
        let set1 = SetEntry(setNumber: 1, reps: 10, weight: 135.0)
        let set2 = SetEntry(setNumber: 2, reps: 8, weight: 145.0)
        exercise.sets.append(contentsOf: [set3, set1, set2])

        let sorted = exercise.sortedSets
        #expect(sorted[0].setNumber == 1)
        #expect(sorted[1].setNumber == 2)
        #expect(sorted[2].setNumber == 3)
    }

    // MARK: - Cascade Delete Tests

    @Test("Deleting workout cascades to exercises, sets, and goals")
    @MainActor
    func cascadeDelete() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let workout = Workout()
        let exercise = Exercise(name: "Deadlift", type: .weighted, order: 0)
        let set1 = SetEntry(setNumber: 1, reps: 5, weight: 225.0)
        let goal = Goal(text: "Pull 275 next week")

        workout.exercises.append(exercise)
        exercise.sets.append(set1)
        exercise.goal = goal

        context.insert(workout)
        try context.save()

        // Verify everything exists
        let workouts = try context.fetch(FetchDescriptor<Workout>())
        let exercises = try context.fetch(FetchDescriptor<Exercise>())
        let sets = try context.fetch(FetchDescriptor<SetEntry>())
        let goals = try context.fetch(FetchDescriptor<Goal>())
        #expect(workouts.count == 1)
        #expect(exercises.count == 1)
        #expect(sets.count == 1)
        #expect(goals.count == 1)

        // Delete the workout
        context.delete(workout)
        try context.save()

        // Everything should be gone
        let remainingWorkouts = try context.fetch(FetchDescriptor<Workout>())
        let remainingExercises = try context.fetch(FetchDescriptor<Exercise>())
        let remainingSets = try context.fetch(FetchDescriptor<SetEntry>())
        let remainingGoals = try context.fetch(FetchDescriptor<Goal>())
        #expect(remainingWorkouts.count == 0)
        #expect(remainingExercises.count == 0)
        #expect(remainingSets.count == 0)
        #expect(remainingGoals.count == 0)
    }
}
