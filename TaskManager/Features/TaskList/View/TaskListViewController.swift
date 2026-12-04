import UIKit

@MainActor
final class TaskListViewController: UIViewController {
    // MARK: Presenter and View Elements

    private lazy var presenter = TaskListPresenter(
        view: self,
        repository: PropertyListTaskRepository()
    )
    private lazy var elements: UI = {
        let elements = createUI()
        layout(elements)
        return elements
    }()

    // MARK: Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        _ = elements
        updateThemeButton()
        presenter.viewDidLoad()
    }
}

extension TaskListViewController: TaskListView {
    // MARK: TaskListView

    func displayTaskList(_ state: TaskListViewState) {
        elements.taskScrollView.isHidden = state.isEmpty
        elements.emptyStateLabel.isHidden = !state.isEmpty
        clearTaskCards()
        configureFilters(for: state)
        addTaskCards(from: state.cards)
    }

    func presentCreateTaskForm() {
        elements.formBackdrop.isHidden = false
    }

    func dismissCreateTaskForm() {
        elements.formBackdrop.isHidden = true
    }
}

private extension TaskListViewController {
    // MARK: UI

    struct UI {
        let screenTitleLabel: UILabel
        let subtitleLabel: UILabel
        let themeButton: UIButton
        let createTaskButton: UIButton
        let filterControlStackView: UIStackView
        let statusFilterButton: UIButton
        let priorityFilterButton: UIButton
        let sortOrderButton: UIButton
        let taskScrollView: UIScrollView
        let taskCardStackView: UIStackView
        let emptyStateLabel: UILabel
        let formBackdrop: UIView
        let createTaskForm: CreateTaskFormView
    }

    // MARK: View Construction

    func createUI() -> UI {
        view.backgroundColor = UIColor(named: "screenBackground") ?? .systemBackground

        let screenTitleLabel = UILabel()
        screenTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        screenTitleLabel.text = "Мои задачи"
        screenTitleLabel.font = Fonts.bold30
        screenTitleLabel.textColor = UIColor(named: "textPrimary") ?? .label
        view.addSubview(screenTitleLabel)

        let themeButton = UIButton(type: .system)
        themeButton.translatesAutoresizingMaskIntoConstraints = false
        themeButton.layer.cornerRadius = 17
        themeButton.addAction(UIAction { [weak self] _ in
            self?.toggleTheme()
        }, for: .touchUpInside)
        view.addSubview(themeButton)

        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Задачи, приоритеты и текущий статус."
        subtitleLabel.font = Fonts.regular15
        subtitleLabel.textColor = UIColor(named: "textMuted") ?? .secondaryLabel
        view.addSubview(subtitleLabel)

        let createTaskButton = UIButton(type: .custom)
        createTaskButton.translatesAutoresizingMaskIntoConstraints = false
        createTaskButton.setTitle("Добавить задачу", for: .normal)
        createTaskButton.setTitleColor(UIColor(named: "buttonPrimaryText") ?? .white, for: .normal)
        createTaskButton.backgroundColor = UIColor(named: "buttonPrimaryBackground") ?? .systemGreen
        createTaskButton.layer.cornerRadius = 20
        createTaskButton.layer.shadowColor = UIColor.black.cgColor
        createTaskButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        createTaskButton.layer.shadowRadius = 6
        createTaskButton.layer.shadowOpacity = 0.3
        createTaskButton.addAction(UIAction { [weak self] _ in
            self?.presenter.didTapAddTask()
        }, for: .touchUpInside)
        view.addSubview(createTaskButton)

        let statusFilterButton = makeFilterButton()
        let priorityFilterButton = makeFilterButton()
        let sortOrderButton = makeFilterButton()
        let filterControlStackView = UIStackView(arrangedSubviews: [
            statusFilterButton,
            priorityFilterButton,
            sortOrderButton
        ])
        filterControlStackView.translatesAutoresizingMaskIntoConstraints = false
        filterControlStackView.axis = .horizontal
        filterControlStackView.spacing = 8
        filterControlStackView.distribution = .fillEqually
        view.addSubview(filterControlStackView)

        let taskScrollView = UIScrollView()
        taskScrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(taskScrollView)

        let taskCardStackView = UIStackView()
        taskCardStackView.translatesAutoresizingMaskIntoConstraints = false
        taskCardStackView.axis = .vertical
        taskCardStackView.spacing = 12
        taskScrollView.addSubview(taskCardStackView)

        let emptyStateLabel = UILabel()
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.text = "Задач не найдено"
        emptyStateLabel.font = Fonts.regular14
        emptyStateLabel.textColor = UIColor(named: "textMuted") ?? .secondaryLabel
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.isHidden = true
        view.addSubview(emptyStateLabel)

        let formBackdrop = UIView()
        formBackdrop.translatesAutoresizingMaskIntoConstraints = false
        formBackdrop.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        formBackdrop.isHidden = true
        view.addSubview(formBackdrop)

        let createTaskForm = CreateTaskFormView(
            onCancel: { [weak self] in
                self?.presenter.didCancelTaskCreation()
            },
            onSubmit: { [weak self] task in
                self?.presenter.didSubmitNewTask(task)
            }
        )
        createTaskForm.translatesAutoresizingMaskIntoConstraints = false
        formBackdrop.addSubview(createTaskForm)

        return UI(
            screenTitleLabel: screenTitleLabel,
            subtitleLabel: subtitleLabel,
            themeButton: themeButton,
            createTaskButton: createTaskButton,
            filterControlStackView: filterControlStackView,
            statusFilterButton: statusFilterButton,
            priorityFilterButton: priorityFilterButton,
            sortOrderButton: sortOrderButton,
            taskScrollView: taskScrollView,
            taskCardStackView: taskCardStackView,
            emptyStateLabel: emptyStateLabel,
            formBackdrop: formBackdrop,
            createTaskForm: createTaskForm
        )
    }

    // MARK: Layout

    func layout(_ ui: UI) {
        let preferredFormWidth = ui.createTaskForm.widthAnchor.constraint(
            equalTo: ui.formBackdrop.widthAnchor,
            constant: -32
        )
        preferredFormWidth.priority = .defaultHigh

        NSLayoutConstraint.activate([
            ui.themeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            ui.themeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            ui.themeButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 146),
            ui.themeButton.heightAnchor.constraint(equalToConstant: 34),

            ui.screenTitleLabel.topAnchor.constraint(equalTo: ui.themeButton.bottomAnchor, constant: 12),
            ui.screenTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            ui.screenTitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            ui.subtitleLabel.topAnchor.constraint(equalTo: ui.screenTitleLabel.bottomAnchor, constant: 15),
            ui.subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            ui.subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            ui.createTaskButton.centerYAnchor.constraint(equalTo: ui.screenTitleLabel.centerYAnchor),
            ui.createTaskButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            ui.createTaskButton.widthAnchor.constraint(equalToConstant: 170),
            ui.createTaskButton.heightAnchor.constraint(equalToConstant: 40),

            ui.filterControlStackView.topAnchor.constraint(equalTo: ui.subtitleLabel.bottomAnchor, constant: 16),
            ui.filterControlStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            ui.filterControlStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            ui.filterControlStackView.heightAnchor.constraint(equalToConstant: 36),

            ui.taskScrollView.topAnchor.constraint(equalTo: ui.filterControlStackView.bottomAnchor, constant: 14),
            ui.taskScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            ui.taskScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            ui.taskScrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),

            ui.emptyStateLabel.centerXAnchor.constraint(equalTo: ui.taskScrollView.centerXAnchor),
            ui.emptyStateLabel.centerYAnchor.constraint(equalTo: ui.taskScrollView.centerYAnchor),

            ui.taskCardStackView.topAnchor.constraint(equalTo: ui.taskScrollView.contentLayoutGuide.topAnchor),
            ui.taskCardStackView.leadingAnchor.constraint(equalTo: ui.taskScrollView.contentLayoutGuide.leadingAnchor),
            ui.taskCardStackView.trailingAnchor.constraint(equalTo: ui.taskScrollView.contentLayoutGuide.trailingAnchor),
            ui.taskCardStackView.bottomAnchor.constraint(equalTo: ui.taskScrollView.contentLayoutGuide.bottomAnchor),
            ui.taskCardStackView.widthAnchor.constraint(equalTo: ui.taskScrollView.frameLayoutGuide.widthAnchor),

            ui.formBackdrop.topAnchor.constraint(equalTo: view.topAnchor),
            ui.formBackdrop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ui.formBackdrop.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            ui.formBackdrop.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            ui.createTaskForm.centerXAnchor.constraint(equalTo: ui.formBackdrop.centerXAnchor),
            ui.createTaskForm.centerYAnchor.constraint(equalTo: ui.formBackdrop.centerYAnchor),
            preferredFormWidth,
            ui.createTaskForm.widthAnchor.constraint(lessThanOrEqualToConstant: 420),
            ui.createTaskForm.topAnchor.constraint(greaterThanOrEqualTo: ui.formBackdrop.topAnchor, constant: 16),
            ui.createTaskForm.bottomAnchor.constraint(lessThanOrEqualTo: ui.formBackdrop.bottomAnchor, constant: -16)
        ])
    }

    // MARK: Filters

    func makeFilterButton() -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.layer.cornerRadius = 7
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.separator.cgColor
        button.backgroundColor = UIColor(named: "surface") ?? .secondarySystemBackground
        button.showsMenuAsPrimaryAction = true
        return button
    }

    func configureFilters(for state: TaskListViewState) {
        configureStatusFilter(state)
        configurePriorityFilter(state)
        configureSortOrder(state)
    }

    func configureStatusFilter(_ state: TaskListViewState) {
        styleFilterButton(elements.statusFilterButton, title: state.statusFilter.title)
        elements.statusFilterButton.menu = UIMenu(children: state.statusOptions.map { option in
            UIAction(title: option.title, state: option.isSelected ? .on : .off) { [weak self] _ in
                self?.presenter.didSelectStatusFilter(option.value)
            }
        })
    }

    func configurePriorityFilter(_ state: TaskListViewState) {
        styleFilterButton(elements.priorityFilterButton, title: state.priorityFilter.title)
        elements.priorityFilterButton.menu = UIMenu(children: state.priorityOptions.map { option in
            UIAction(title: option.title, state: option.isSelected ? .on : .off) { [weak self] _ in
                self?.presenter.didSelectPriorityFilter(option.value)
            }
        })
    }

    func configureSortOrder(_ state: TaskListViewState) {
        styleFilterButton(elements.sortOrderButton, title: state.sortOrder.title)
        elements.sortOrderButton.menu = UIMenu(children: state.sortOptions.map { option in
            UIAction(title: option.title, state: option.isSelected ? .on : .off) { [weak self] _ in
                self?.presenter.didSelectSortOrder(option.value)
            }
        })
    }

    func styleFilterButton(_ button: UIButton, title: String) {
        var configuration = UIButton.Configuration.plain()
        configuration.title = title
        let arrowStyle = UIImage.SymbolConfiguration(pointSize: 10, weight: .regular)
        configuration.image = UIImage(systemName: "chevron.down", withConfiguration: arrowStyle)
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 4
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 6, bottom: 5, trailing: 6)
        configuration.baseForegroundColor = UIColor(named: "textSecondary") ?? .secondaryLabel
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var updatedAttributes = attributes
            updatedAttributes.font = Fonts.regular11
            return updatedAttributes
        }
        button.configuration = configuration
    }

    // MARK: Theme

    func toggleTheme() {
        let currentTheme = AppThemePreferences.currentTheme(for: traitCollection.userInterfaceStyle)
        let newTheme = currentTheme.opposite
        AppThemePreferences.save(newTheme)
        view.window?.overrideUserInterfaceStyle = newTheme.interfaceStyle
        updateThemeButton(for: newTheme)
    }

    func updateThemeButton() {
        updateThemeButton(for: AppThemePreferences.currentTheme(for: traitCollection.userInterfaceStyle))
    }

    func updateThemeButton(for theme: AppTheme) {
        var configuration = UIButton.Configuration.plain()
        configuration.title = theme.title
        configuration.image = UIImage(systemName: theme.symbolName)
        configuration.imagePlacement = .leading
        configuration.imagePadding = 6
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 10, bottom: 5, trailing: 10)
        configuration.background.backgroundColor = UIColor(named: "surface") ?? .secondarySystemBackground
        configuration.baseForegroundColor = UIColor(named: "textSecondary") ?? .secondaryLabel
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var updatedAttributes = attributes
            updatedAttributes.font = Fonts.medium12
            return updatedAttributes
        }
        elements.themeButton.configuration = configuration
        elements.themeButton.accessibilityLabel = "Текущая тема: \(theme.title). Нажмите, чтобы переключить тему."
    }

    // MARK: Task Cards

    func clearTaskCards() {
        elements.taskCardStackView.arrangedSubviews.forEach { cardView in
            elements.taskCardStackView.removeArrangedSubview(cardView)
            cardView.removeFromSuperview()
        }
    }

    func addTaskCards(from viewData: [TaskCardViewModel]) {
        viewData.forEach { cardData in
            let cardView = TaskCardView(
                viewData: cardData,
                onDelete: { [weak self] taskID in
                    self?.presenter.didTapDeleteTask(withID: taskID)
                },
                onStatusSelect: { [weak self] status, taskID in
                    self?.presenter.didSelectStatus(status, for: taskID)
                }
            )
            cardView.translatesAutoresizingMaskIntoConstraints = false
            elements.taskCardStackView.addArrangedSubview(cardView)
        }
    }
}
