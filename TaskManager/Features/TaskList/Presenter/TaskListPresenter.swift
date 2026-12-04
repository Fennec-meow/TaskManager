import UIKit

@MainActor
protocol TaskListView: AnyObject {
    // MARK: Display

    func displayTaskList(_ state: TaskListViewState)
    func presentCreateTaskForm()
    func dismissCreateTaskForm()
}

@MainActor
final class TaskListPresenter {
    // MARK: Dependencies and State

    private weak var view: (any TaskListView)?
    private let repository: any TaskRepository
    private var tasks: [TaskItem] = []
    private var selectedStatusFilter: TaskStatusFilter = .all
    private var selectedPriorityFilter: TaskPriorityFilter = .any
    private var sortOrder: TaskSortOrder = .newestFirst
    
    // MARK: Initialization

    init(view: any TaskListView, repository: any TaskRepository) {
        self.view = view
        self.repository = repository
    }
    
    // MARK: View Events

    func viewDidLoad() {
        tasks = repository.loadTasks()
        presentTaskList()
    }
    
    func didTapAddTask() {
        view?.presentCreateTaskForm()
    }
    
    func didCancelTaskCreation() {
        view?.dismissCreateTaskForm()
    }
    
    func didSubmitNewTask(_ task: TaskItem) {
        tasks.insert(task, at: 0)
        saveTasksAndPresent()
        view?.dismissCreateTaskForm()
    }
    
    func didSelectStatusFilter(_ filter: TaskStatusFilter) {
        selectedStatusFilter = filter
        presentTaskList()
    }
    
    func didSelectPriorityFilter(_ filter: TaskPriorityFilter) {
        selectedPriorityFilter = filter
        presentTaskList()
    }
    
    func didSelectSortOrder(_ order: TaskSortOrder) {
        sortOrder = order
        presentTaskList()
    }
    
    func didSelectStatus(_ status: TaskStatus, for taskID: UUID) {
        guard let taskIndex = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        tasks[taskIndex].status = status
        saveTasksAndPresent()
    }
    
    func didTapDeleteTask(withID taskID: UUID) {
        tasks.removeAll { $0.id == taskID }
        saveTasksAndPresent()
    }
    
    // MARK: Private Presentation and Persistence

    private func saveTasksAndPresent() {
        repository.saveTasks(tasks)
        presentTaskList()
    }
    
    private func presentTaskList() {
        let visibleTasks = tasks
            .filter { selectedStatusFilter.includes($0.status) }
            .filter { selectedPriorityFilter.priority == nil || $0.priority == selectedPriorityFilter.priority }
            .sorted {
                switch sortOrder {
                case .newestFirst: return $0.createdAt > $1.createdAt
                case .oldestFirst: return $0.createdAt < $1.createdAt
                }
            }
        
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "ru_RU")
        dateFormatter.dateFormat = "d MMM"
        
        let cards = visibleTasks.map { task in
            TaskCardViewModel(
                id: task.id,
                title: task.title,
                description: task.description,
                createdDate: "Создана \(dateFormatter.string(from: task.createdAt))",
                status: task.status,
                priority: task.priority
            )
        }
        
        let state = TaskListViewState(
            cards: cards,
            statusFilter: selectedStatusFilter,
            priorityFilter: selectedPriorityFilter,
            sortOrder: sortOrder,
            statusOptions: TaskStatusFilter.allCases.map {
                TaskFilterOption(
                    title: $0.title,
                    value: $0,
                    isSelected: $0 == selectedStatusFilter
                )
            },
            priorityOptions: TaskPriorityFilter.allCases.map {
                TaskFilterOption(
                    title: $0.title,
                    value: $0,
                    isSelected: $0 == selectedPriorityFilter
                )
            },
            sortOptions: TaskSortOrder.allCases.map {
                TaskFilterOption(
                    title: $0.title,
                    value: $0,
                    isSelected: $0 == sortOrder
                )
            }
        )
        view?.displayTaskList(state)
    }
}
