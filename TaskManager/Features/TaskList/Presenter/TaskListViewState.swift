import UIKit

enum TaskStatusFilter: CaseIterable, Equatable {
    // MARK: Cases

    case all
    case inProgress
    case completed
    case forImplementation
    
    // MARK: Matching and Presentation

    var title: String {
        switch self {
        case .all: return "Все задачи"
        case .inProgress: return "В работе"
        case .completed: return "Завершена"
        case .forImplementation: return "К выполнению"
        }
    }
    
    func includes(_ status: TaskStatus) -> Bool {
        switch self {
        case .all: return true
        case .inProgress: return status == .inProgress
        case .completed: return status == .completed
        case .forImplementation: return status == .forImplementation
        }
    }
}

enum TaskPriorityFilter: CaseIterable, Equatable {
    // MARK: Cases

    case any
    case high
    case average
    case low
    
    // MARK: Presentation

    var title: String {
        switch self {
        case .any: return "Любой приоритет"
        case .high: return TaskPriority.high.title
        case .average: return TaskPriority.average.title
        case .low: return TaskPriority.low.title
        }
    }
    
    var priority: TaskPriority? {
        switch self {
        case .any: return nil
        case .high: return .high
        case .average: return .average
        case .low: return .low
        }
    }
}

enum TaskSortOrder: CaseIterable, Equatable {
    // MARK: Cases

    case newestFirst
    case oldestFirst
    
    var title: String {
        switch self {
        case .newestFirst: return "Новые сначала"
        case .oldestFirst: return "Старые сначала"
        }
    }
}

struct TaskFilterOption<Value: Equatable> {
    // MARK: Properties

    let title: String
    let value: Value
    let isSelected: Bool
}

struct TaskCardViewModel {
    // MARK: Properties

    let id: UUID
    let title: String
    let description: String
    let createdDate: String
    let status: TaskStatus
    let priority: TaskPriority
}

struct TaskListViewState {
    // MARK: Properties

    let cards: [TaskCardViewModel]
    let statusFilter: TaskStatusFilter
    let priorityFilter: TaskPriorityFilter
    let sortOrder: TaskSortOrder
    let statusOptions: [TaskFilterOption<TaskStatusFilter>]
    let priorityOptions: [TaskFilterOption<TaskPriorityFilter>]
    let sortOptions: [TaskFilterOption<TaskSortOrder>]
    
    var isEmpty: Bool { cards.isEmpty }
}
