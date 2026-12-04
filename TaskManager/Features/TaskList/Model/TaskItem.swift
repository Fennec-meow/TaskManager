import UIKit

enum TaskStatus: String, CaseIterable, Codable {
    // MARK: Cases

    case inProgress
    case completed
    case forImplementation
    
    // MARK: Presentation

    var title: String {
        switch self {
        case .inProgress: return "В работе"
        case .completed: return "Завершена"
        case .forImplementation: return "К выполнению"
        }
    }
    
    var colorName: String {
        switch self {
        case .inProgress: return "statusInProgress"
        case .completed: return "statusCompleted"
        case .forImplementation: return "statusPending"
        }
    }
}

enum TaskPriority: String, CaseIterable, Codable {
    // MARK: Cases

    case high
    case average
    case low
    
    // MARK: Presentation

    var title: String {
        switch self {
        case .high: return "Высокий"
        case .average: return "Средний"
        case .low: return "Низкий"
        }
    }
    
    var colorName: String {
        switch self {
        case .high: return "priorityHigh"
        case .average: return "priorityMedium"
        case .low: return "priorityLow"
        }
    }
}

struct TaskItem: Identifiable, Codable {
    // MARK: Properties

    let id: UUID
    var title: String
    var description: String
    var createdAt: Date
    var status: TaskStatus
    var priority: TaskPriority
    
    // MARK: Initialization

    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        createdAt: Date = .now,
        status: TaskStatus = .forImplementation,
        priority: TaskPriority = .average
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.createdAt = createdAt
        self.status = status
        self.priority = priority
    }
}
