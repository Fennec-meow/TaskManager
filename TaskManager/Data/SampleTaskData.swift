import UIKit

enum SampleTaskData {
    // MARK:  Sample Tasks

    static func makeTasks() -> [TaskItem] {
        let now = Date()
        let calendar = Calendar.current
        
        return [
            TaskItem(
                title: "Подготовить презентацию",
                description: "Собрать результаты и оформить выводы",
                createdAt: calendar.date(byAdding: .day, value: -2, to: now) ?? now,
                status: .inProgress,
                priority: .high
            ),
            TaskItem(
                title: "Проверить интеграцию API",
                description: "Проверить основные сценарии",
                createdAt: calendar.date(byAdding: .day, value: -1, to: now) ?? now,
                status: .forImplementation,
                priority: .average
            ),
            TaskItem(
                title: "Согласовать тексты рассылки",
                description: "Финальная вычитка перед отправкой",
                createdAt: now,
                status: .completed,
                priority: .low
            ),
            TaskItem(
                title: "Обновить базу знаний",
                description: "Добавить инструкции для команды",
                createdAt: now,
                status: .forImplementation,
                priority: .average
            )
        ]
    }
}
