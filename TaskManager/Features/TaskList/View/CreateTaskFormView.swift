import UIKit

final class CreateTaskFormView: UIView {
    // MARK: Form State and Callbacks

    private var selectedPriority: TaskPriority = .average
    private let onCancel: () -> Void
    private let onSubmit: (TaskItem) -> Void
    
    // MARK: Initialization

    init(
        onCancel: @escaping () -> Void = {},
        onSubmit: @escaping (TaskItem) -> Void = { _ in }
    ) {
        self.onCancel = onCancel
        self.onSubmit = onSubmit
        super.init(frame: .zero)
        let elements = createUI()
        layout(elements)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private extension CreateTaskFormView {
    // MARK: UI

    struct UI {
        let titleLabel: UILabel
        let subtitleLabel: UILabel
        let nameLabel: UILabel
        let nameTextField: UITextField
        let descriptionLabel: UILabel
        let descriptionTextField: UITextField
        let priorityLabel: UILabel
        let priorityButton: UIButton
        let cancelButton: UIButton
        let submitButton: UIButton
    }
    
    // MARK: View Construction

    func createUI() -> UI {
        backgroundColor = UIColor(named: "surface") ?? .secondarySystemBackground
        layer.cornerRadius = 12
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Новая задача"
        titleLabel.font = Fonts.bold24
        titleLabel.textColor = UIColor(named: "textPrimary") ?? .label
        addSubview(titleLabel)
        
        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Заполните основные данные задачи."
        subtitleLabel.font = Fonts.regular14
        subtitleLabel.textColor = UIColor(named: "textMuted") ?? .secondaryLabel
        addSubview(subtitleLabel)
        
        let nameLabel = makeFieldLabel("Название")
        addSubview(nameLabel)
        
        let nameTextField = makeTextField(placeholder: "Название задачи")
        addSubview(nameTextField)
        
        let descriptionLabel = makeFieldLabel("Описание")
        addSubview(descriptionLabel)
        
        let descriptionTextField = makeTextField(placeholder: "Описание задачи")
        addSubview(descriptionTextField)
        
        let priorityLabel = makeFieldLabel("Приоритет")
        addSubview(priorityLabel)
        
        let priorityButton = UIButton(type: .system)
        priorityButton.translatesAutoresizingMaskIntoConstraints = false
        configurePriorityButton(priorityButton)
        addSubview(priorityButton)
        
        let cancelButton = makeActionButton(title: "Отмена", primary: false)
        cancelButton.addAction(UIAction { [weak self, weak nameTextField, weak descriptionTextField, weak priorityButton] _ in
            guard let self, let nameTextField, let descriptionTextField, let priorityButton else { return }
            self.clearForm(nameTextField, descriptionTextField, priorityButton)
            self.onCancel()
        }, for: .touchUpInside)
        addSubview(cancelButton)
        
        let submitButton = makeActionButton(title: "Добавить", primary: true)
        submitButton.addAction(UIAction { [
            weak self,
            weak nameTextField,
            weak descriptionTextField,
            weak priorityButton
        ] _ in
            guard let self,
                  let nameTextField,
                  let descriptionTextField,
                  let priorityButton else {
                return
            }
            
            guard let title = nameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !title.isEmpty else {
                nameTextField.becomeFirstResponder()
                return
            }
            
            let newTask = TaskItem(
                title: title,
                description: descriptionTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                priority: self.selectedPriority
            )
            self.clearForm(nameTextField, descriptionTextField, priorityButton)
            self.onSubmit(newTask)
        }, for: .touchUpInside)
        addSubview(submitButton)
        
        return UI(
            titleLabel: titleLabel,
            subtitleLabel: subtitleLabel,
            nameLabel: nameLabel,
            nameTextField: nameTextField,
            descriptionLabel: descriptionLabel,
            descriptionTextField: descriptionTextField,
            priorityLabel: priorityLabel,
            priorityButton: priorityButton,
            cancelButton: cancelButton,
            submitButton: submitButton
        )
    }
    
    // MARK: Form Controls

    func makeFieldLabel(_ title: String) -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = title
        label.font = Fonts.semibold13
        label.textColor = UIColor(named: "textSecondary") ?? .secondaryLabel
        return label
    }
    
    func makeTextField(placeholder: String) -> UITextField {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = placeholder
        textField.font = Fonts.regular15
        textField.textColor = UIColor(named: "textMuted") ?? .label
        textField.backgroundColor = UIColor(named: "screenBackground") ?? .systemBackground
        textField.layer.cornerRadius = 8
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.separator.cgColor
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1))
        textField.leftViewMode = .always
        textField.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return textField
    }
    
    func makeActionButton(title: String, primary: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = Fonts.semibold14
        button.layer.cornerRadius = 9
        button.backgroundColor = primary
        ? UIColor(named: "buttonPrimaryBackground") ?? .systemGreen
        : UIColor(named: "screenBackground") ?? .secondarySystemBackground
        button.setTitleColor(
            primary ? UIColor(named: "buttonPrimaryText") ?? .white : UIColor(named: "textSecondary") ?? .secondaryLabel,
            for: .normal
        )
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return button
    }
    
    // MARK: Priority Selection

    func configurePriorityButton(_ button: UIButton) {
        let priorityColor = UIColor(named: selectedPriority.colorName) ?? .systemBlue
        var configuration = UIButton.Configuration.filled()
        configuration.title = selectedPriority.title
        let arrowStyle = UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        configuration.image = UIImage(systemName: "chevron.down", withConfiguration: arrowStyle)
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 6
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10)
        configuration.cornerStyle = .capsule
        configuration.baseForegroundColor = priorityColor
        configuration.background.backgroundColor = priorityColor.withAlphaComponent(0.12)
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var updatedAttributes = attributes
            updatedAttributes.font = Fonts.semibold13
            return updatedAttributes
        }
        button.configuration = configuration
        button.showsMenuAsPrimaryAction = true
        button.menu = UIMenu(children: TaskPriority.allCases.map { priority in
            UIAction(title: priority.title, state: priority == selectedPriority ? .on : .off) { [weak self, weak button] _ in
                guard let self, let button else { return }
                self.selectedPriority = priority
                self.configurePriorityButton(button)
            }
        })
    }
    
    // MARK: Form Actions

    func clearForm(_ nameTextField: UITextField, _ descriptionTextField: UITextField, _ priorityButton: UIButton) {
        selectedPriority = .average
        nameTextField.text = ""
        descriptionTextField.text = ""
        configurePriorityButton(priorityButton)
    }
    
    // MARK: Layout

    func layout(_ ui: UI) {
        NSLayoutConstraint.activate([
            ui.titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 20),
            ui.titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            ui.titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            
            ui.subtitleLabel.topAnchor.constraint(equalTo: ui.titleLabel.bottomAnchor, constant: 6),
            ui.subtitleLabel.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.subtitleLabel.trailingAnchor.constraint(equalTo: ui.titleLabel.trailingAnchor),
            
            ui.nameLabel.topAnchor.constraint(equalTo: ui.subtitleLabel.bottomAnchor, constant: 22),
            ui.nameLabel.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.nameLabel.trailingAnchor.constraint(equalTo: ui.titleLabel.trailingAnchor),
            ui.nameTextField.topAnchor.constraint(equalTo: ui.nameLabel.bottomAnchor, constant: 7),
            ui.nameTextField.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.nameTextField.trailingAnchor.constraint(equalTo: ui.titleLabel.trailingAnchor),
            
            ui.descriptionLabel.topAnchor.constraint(equalTo: ui.nameTextField.bottomAnchor, constant: 16),
            ui.descriptionLabel.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.descriptionLabel.trailingAnchor.constraint(equalTo: ui.titleLabel.trailingAnchor),
            ui.descriptionTextField.topAnchor.constraint(equalTo: ui.descriptionLabel.bottomAnchor, constant: 7),
            ui.descriptionTextField.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.descriptionTextField.trailingAnchor.constraint(equalTo: ui.titleLabel.trailingAnchor),
            
            ui.priorityLabel.topAnchor.constraint(equalTo: ui.descriptionTextField.bottomAnchor, constant: 16),
            ui.priorityLabel.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.priorityLabel.trailingAnchor.constraint(equalTo: ui.titleLabel.trailingAnchor),
            ui.priorityButton.topAnchor.constraint(equalTo: ui.priorityLabel.bottomAnchor, constant: 7),
            ui.priorityButton.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.priorityButton.heightAnchor.constraint(equalToConstant: 34),
            
            ui.cancelButton.topAnchor.constraint(equalTo: ui.priorityButton.bottomAnchor, constant: 24),
            ui.cancelButton.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.cancelButton.trailingAnchor.constraint(equalTo: ui.submitButton.leadingAnchor, constant: -10),
            ui.submitButton.topAnchor.constraint(equalTo: ui.cancelButton.topAnchor),
            ui.submitButton.trailingAnchor.constraint(equalTo: ui.titleLabel.trailingAnchor),
            ui.submitButton.widthAnchor.constraint(equalTo: ui.cancelButton.widthAnchor),
            ui.submitButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -20),
            ui.cancelButton.bottomAnchor.constraint(equalTo: ui.submitButton.bottomAnchor)
        ])
    }
}
