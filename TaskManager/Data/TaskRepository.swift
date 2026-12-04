import Foundation

protocol TaskRepository {
    // MARK: - Persistence

    func loadTasks() -> [TaskItem]
    func saveTasks(_ tasks: [TaskItem])
}

final class PropertyListTaskRepository: TaskRepository {
    // MARK: - Properties

    private let defaults: UserDefaults
    private let fileManager: FileManager
    private let storageURL: URL
    private let defaultsStorageKey = "savedTasks"

    // MARK: - Initialization

    init(
        defaults: UserDefaults = .standard,
        fileManager: FileManager = .default,
        storageURL: URL? = nil
    ) {
        self.defaults = defaults
        self.fileManager = fileManager
        let applicationSupportDirectory = fileManager.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        )[0]
        self.storageURL = storageURL ?? applicationSupportDirectory
            .appendingPathComponent("TaskManager", isDirectory: true)
            .appendingPathComponent("tasks.plist")
    }

    // MARK: - TaskRepository

    func loadTasks() -> [TaskItem] {
        if fileManager.fileExists(atPath: storageURL.path) {
            do {
                let data = try Data(contentsOf: storageURL)
                return try PropertyListDecoder().decode([TaskItem].self, from: data)
            } catch {
                print("Could not load tasks from plist: \(error)")
                return []
            }
        }

        if let savedData = defaults.data(forKey: defaultsStorageKey) {
            do {
                let tasks = try PropertyListDecoder().decode([TaskItem].self, from: savedData)
                if writeTasksToFile(tasks) {
                    defaults.removeObject(forKey: defaultsStorageKey)
                }
                return tasks
            } catch {
                print("Could not migrate saved tasks to plist: \(error)")
                return []
            }
        }

        let sampleTasks = SampleTaskData.makeTasks()
        saveTasks(sampleTasks)
        return sampleTasks
    }

    func saveTasks(_ tasks: [TaskItem]) {
        _ = writeTasksToFile(tasks)
    }

    // MARK: - Private Persistence

    @discardableResult
    private func writeTasksToFile(_ tasks: [TaskItem]) -> Bool {
        do {
            let encoder = PropertyListEncoder()
            encoder.outputFormat = .binary
            let data = try encoder.encode(tasks)
            let directoryURL = storageURL.deletingLastPathComponent()
            try fileManager.createDirectory(
                at: directoryURL,
                withIntermediateDirectories: true
            )
            try data.write(to: storageURL, options: .atomic)
            return true
        } catch {
            print("Could not save tasks to plist: \(error)")
            return false
        }
    }
}
