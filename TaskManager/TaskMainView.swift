import UIKit

class TaskMainView: UIViewController {
    
    private lazy var ui: UI = {
        let ui = createUI()
        layout(ui)
        return ui
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        ui.titleLabel
    }
}

private extension TaskMainView {
    
    struct UI {
        let titleLabel: UILabel
        let textLabel: UILabel
        let addButton: UIButton
        let taskCard: TaskCardView
    }
    
    func createUI() -> UI {
        view.backgroundColor = UIColor(named: "background") ?? .systemBackground
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Мои задачи"
        titleLabel.font = .systemFont(ofSize: 30, weight: .bold)
        titleLabel.textColor = UIColor(named: "titleLabel") ?? .label
        view.addSubview(titleLabel)
        
        let textLabel = UILabel()
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        textLabel.text = "Задачи, приоритеты и текущий статус."
        textLabel.font = .systemFont(ofSize: 15, weight: .regular)
        textLabel.textColor = UIColor(named: "textLabel") ?? .secondaryLabel
        view.addSubview(textLabel)
        
        let addButton = UIButton(type: .custom)
        addButton.translatesAutoresizingMaskIntoConstraints = false
        
        addButton.setTitle("Добавить задачу", for: .normal)
        addButton.setTitleColor(UIColor(named: "textButton") ?? .white, for: .normal)
        addButton.backgroundColor = UIColor(named: "addButton ") ?? .systemGreen
        addButton.layer.cornerRadius = 20
        addButton.layer.shadowColor = UIColor.black.cgColor
        addButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        addButton.layer.shadowRadius = 6
        addButton.layer.shadowOpacity = 0.3
        view.addSubview(addButton)

        let taskCard = TaskCardView()
        taskCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(taskCard)
        
        return.init(
            titleLabel: titleLabel,
            textLabel: textLabel,
            addButton: addButton,
            taskCard: taskCard
        )
    }
    
    func layout(_ ui: UI) {
        NSLayoutConstraint.activate([
            ui.titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            ui.titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            ui.titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            ui.textLabel.topAnchor.constraint(equalTo: ui.titleLabel.bottomAnchor, constant: 15),
            ui.textLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            ui.textLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            ui.addButton.centerYAnchor.constraint(equalTo: ui.titleLabel.centerYAnchor),
            ui.addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            ui.addButton.widthAnchor.constraint(equalToConstant: 170),
            ui.addButton.heightAnchor.constraint(equalToConstant: 40),

            ui.taskCard.topAnchor.constraint(equalTo: ui.textLabel.bottomAnchor, constant: 22),
            ui.taskCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            ui.taskCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
            
        ])
    }
}

