import UIKit

class LocationViewController: UIViewController {
    private lazy var locationLabel: UILabel = {
        let locationLabel = UILabel()
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.numberOfLines = 2
        locationLabel.font = AppDelegate.shared.theme.locationFont
        locationLabel.textColor = AppDelegate.shared.theme.secondaryContentColor
        locationLabel.textAlignment = .center

        return locationLabel
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.addSubview(locationLabel)
        NSLayoutConstraint.activate([
            locationLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            locationLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            locationLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            locationLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
    }

    func show(_ location: Location?) {
        guard let location else {
            locationLabel.text = nil

            return
        }

        locationLabel.text = "\(location.localizedString.latitude)\n\(location.localizedString.longitude)"
    }

    func show(message: String) {
        locationLabel.text = message
    }
}
