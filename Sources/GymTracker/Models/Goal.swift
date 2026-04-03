import Foundation
import SwiftData

@Model
class Goal {
    var id: UUID
    var text: String
    var createdDate: Date
    var exercise: Exercise?

    init(text: String = "") {
        self.id = UUID()
        self.text = text
        self.createdDate = .now
    }

    var isEmpty: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
