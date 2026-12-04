import UIKit

final class TaskCardView: UIView {
    // MARK: Data and Callbacks

    private let viewData: TaskCardViewModel
    private let onDelete: (UUID) -> Void
    private let onStatusSelect: (TaskStatus, UUID) -> Void
    
    // MARK: Initialization

    init(
        viewData: TaskCardViewModel,
        onDelete: @escaping (UUID) -> Void,
        onStatusSelect: @escaping (TaskStatus, UUID) -> Void
    ) {
        self.viewData = viewData
        self.onDelete = onDelete
        self.onStatusSelect = onStatusSelect
        super.init(frame: .zero)
        let elements = createUI()
        layout(elements)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private extension TaskCardView {
    // MARK: UI

    struct UI {
        let statusButton: UIButton
        let priorityLabel: UILabel
        let titleLabel: UILabel
        let detailsLabel: UILabel
        let footerDivider: UIView
        let createdDateLabel: UILabel
        let deleteButton: UIButton
    }
    
    // MARK: View Construction

    func createUI() -> UI {
        backgroundColor = UIColor(named: "surface") ?? .secondarySystemBackground
        layer.cornerRadius = 10
        layer.borderWidth = 1
        layer.borderColor = UIColor.separator.cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 6
        layer.shadowOpacity = 0.04
        
        let statusButton = UIButton(type: .system)
        statusButton.translatesAutoresizingMaskIntoConstraints = false
        configureStatusButton(statusButton)
        addSubview(statusButton)
        
        let priorityLabel = UILabel()
        priorityLabel.translatesAutoresizingMaskIntoConstraints = false
        priorityLabel.text = "● \(viewData.priority.title)"
        priorityLabel.font = Fonts.semibold11
        priorityLabel.textColor = UIColor(named: viewData.priority.colorName) ?? .systemRed
        addSubview(priorityLabel)
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = viewData.title
        titleLabel.font = Fonts.semibold14
        titleLabel.textColor = UIColor(named: "textPrimary") ?? .label
        titleLabel.numberOfLines = 0
        addSubview(titleLabel)
        
        let detailsLabel = UILabel()
        detailsLabel.translatesAutoresizingMaskIntoConstraints = false
        detailsLabel.text = viewData.description.isEmpty ? "Без описания" : viewData.description
        detailsLabel.font = Fonts.regular12
        detailsLabel.textColor = UIColor(named: "textMuted") ?? .secondaryLabel
        detailsLabel.numberOfLines = 0
        addSubview(detailsLabel)
        
        let footerDivider = UIView()
        footerDivider.translatesAutoresizingMaskIntoConstraints = false
        footerDivider.backgroundColor = .separator
        addSubview(footerDivider)
        
        let createdDateLabel = UILabel()
        createdDateLabel.translatesAutoresizingMaskIntoConstraints = false
        createdDateLabel.text = viewData.createdDate
        createdDateLabel.font = Fonts.regular11
        createdDateLabel.textColor = UIColor(named: "textMuted") ?? .secondaryLabel
        addSubview(createdDateLabel)
        
        let deleteButton = UIButton(type: .system)
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.setTitle("×", for: .normal)
        deleteButton.setTitleColor(UIColor(named: "textMuted") ?? .secondaryLabel, for: .normal)
        deleteButton.titleLabel?.font = Fonts.regular20
        deleteButton.accessibilityLabel = "Удалить задачу"
        deleteButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.onDelete(self.viewData.id)
        }, for: .touchUpInside)
        addSubview(deleteButton)
        
        return UI(
            statusButton: statusButton,
            priorityLabel: priorityLabel,
            titleLabel: titleLabel,
            detailsLabel: detailsLabel,
            footerDivider: footerDivider,
            createdDateLabel: createdDateLabel,
            deleteButton: deleteButton
        )
    }
    
    // MARK: Status Control

    func configureStatusButton(_ button: UIButton) {
        let statusColor = UIColor(named: viewData.status.colorName) ?? .systemBlue
        var configuration = UIButton.Configuration.filled()
        configuration.title = viewData.status.title
        
        let arrowStyle = UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        configuration.image = UIImage(systemName: "chevron.down", withConfiguration: arrowStyle)
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 6
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 9, bottom: 4, trailing: 9)
        configuration.cornerStyle = .capsule
        configuration.baseForegroundColor = statusColor
        configuration.background.backgroundColor = statusColor.withAlphaComponent(0.12)
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var updatedAttributes = attributes
            updatedAttributes.font = Fonts.semibold11
            return updatedAttributes
        }
        button.configuration = configuration
        button.showsMenuAsPrimaryAction = true
        button.menu = UIMenu(children: TaskStatus.allCases.map { status in
            UIAction(title: status.title, state: status == viewData.status ? .on : .off) { [weak self] _ in
                guard let self else { return }
                self.onStatusSelect(status, self.viewData.id)
            }
        })
    }
    
    // MARK: Layout

    func layout(_ ui: UI) {
        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 142),
            
            ui.statusButton.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            ui.statusButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 17),
            ui.statusButton.heightAnchor.constraint(equalToConstant: 28),
            ui.statusButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 72),
            
            ui.priorityLabel.centerYAnchor.constraint(equalTo: ui.statusButton.centerYAnchor),
            ui.priorityLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -17),
            
            ui.titleLabel.topAnchor.constraint(equalTo: ui.statusButton.bottomAnchor, constant: 12),
            ui.titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 17),
            ui.titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -17),
            
            ui.detailsLabel.topAnchor.constraint(equalTo: ui.titleLabel.bottomAnchor, constant: 7),
            ui.detailsLabel.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.detailsLabel.trailingAnchor.constraint(equalTo: ui.titleLabel.trailingAnchor),
            
            ui.footerDivider.topAnchor.constraint(equalTo: ui.detailsLabel.bottomAnchor, constant: 14),
            ui.footerDivider.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 17),
            ui.footerDivider.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -17),
            ui.footerDivider.heightAnchor.constraint(equalToConstant: 1),
            
            ui.createdDateLabel.topAnchor.constraint(equalTo: ui.footerDivider.bottomAnchor, constant: 8),
            ui.createdDateLabel.leadingAnchor.constraint(equalTo: ui.titleLabel.leadingAnchor),
            ui.createdDateLabel.trailingAnchor.constraint(lessThanOrEqualTo: ui.deleteButton.leadingAnchor, constant: -8),
            ui.createdDateLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            
            ui.deleteButton.centerYAnchor.constraint(equalTo: ui.createdDateLabel.centerYAnchor),
            ui.deleteButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -17),
            ui.deleteButton.widthAnchor.constraint(equalToConstant: 28),
            ui.deleteButton.heightAnchor.constraint(equalToConstant: 28)
        ])
    }
}
