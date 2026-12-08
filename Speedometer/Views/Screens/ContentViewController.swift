import UIKit

protocol ContentViewControllerDelegate: AnyObject {
    func contentViewControllerDidChangeTheme(_ contentViewController: ContentViewController)
    func contentViewControllerDidResetTripDistance(_ contentViewController: ContentViewController)
}

class ContentViewController: UIViewController {
    private let circularView: CircularView = {
        let circularView = CircularView(indicatorColor: AppDelegate.shared.theme.interactionColor, trackColor: AppDelegate.shared.theme.tertiaryContentColor)
        circularView.translatesAutoresizingMaskIntoConstraints = false

        return circularView
    }()

    var locationViewController: LocationViewController!

    var speedViewController: SpeedViewController!

    weak var delegate: ContentViewControllerDelegate?

    private lazy var speedAnimator = SpeedAnimator { [weak self] metersPerSecond in
        self?.showSpeed(metersPerSecond)
    }

    private var showsSpeed = false

    private lazy var tripDistanceLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = AppDelegate.shared.theme.locationFont
        label.textColor = AppDelegate.shared.theme.secondaryContentColor
        label.textAlignment = .center

        return label
    }()

    private lazy var resetTripDistanceButton: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.image = UIImage(systemName: "arrow.counterclockwise", withConfiguration: UIImage.SymbolConfiguration(font: AppDelegate.shared.theme.locationFont))

        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tintColor = AppDelegate.shared.theme.interactionColor
        button.accessibilityLabel = "ContentViewController.ResetTripDistance.Button".localized
        button.addTarget(self, action: #selector(confirmTripDistanceReset), for: .touchUpInside)

        return button
    }()

    private lazy var swipeInfoLabel: UILabel = {
        let label = UILabel()
        label.text = "↓ " + "SpeedometerViewController.SwipeInfo".localized + " ↓"
        label.font = AppDelegate.shared.theme.swipeInfoFont
        label.textColor = AppDelegate.shared.theme.tertiaryContentColor

        return label
    }()

    private lazy var settingsButtonView: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.image = UIImage(named: "Info")?.preparingThumbnail(of: CGSize(width: 20.0, height: 20.0))?.withRenderingMode(.alwaysTemplate)
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 12.0, leading: 12.0, bottom: 12.0, trailing: 12.0)

        let settingsButtonView = UIButton(configuration: configuration)
        settingsButtonView.translatesAutoresizingMaskIntoConstraints = false
        settingsButtonView.tintColor = AppDelegate.shared.theme.interactionColor
        settingsButtonView.addTarget(self, action: #selector(showSettings), for: .touchUpInside)

        return settingsButtonView
    }()

    init() {
        super.init(nibName: nil, bundle: nil)

        setupSwipeInfoLabel()
        setupSettingsButtonView()
        setupCircularView()
        setupSpeedView()
        setupLocationView()
        setupGestureRecognizer()
        showTripDistance()
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var unit: Unit = .selected {
        didSet {
            speedViewController.unit = unit
            showTripDistance()

            if showsSpeed {
                showSpeed(speedAnimator.metersPerSecond)
            }
        }
    }

    var tripDistance: Double = 0.0 {
        didSet {
            showTripDistance()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        StoreReviewHelper.askForReview(in: view.window?.windowScene)
    }

    func render(_ readout: Readout) {
        speedViewController.unit = unit

        switch readout {
        case .noSignal:
            renderUnavailable(message: "ContentViewController.NoSignal".localized)
        case .preciseLocationOff:
            renderUnavailable(message: "ContentViewController.PreciseLocationOff".localized)
        case let .speed(metersPerSecond, location):
            showsSpeed = true
            locationViewController.show(location)
            speedAnimator.animate(to: metersPerSecond)
        }
    }
}

// MARK: - Private Methods

private extension ContentViewController {
    func showTripDistance() {
        tripDistanceLabel.text = String(format: "ContentViewController.TripDistance".localized, unit.localizedTripDistance(for: tripDistance))
        resetTripDistanceButton.isEnabled = tripDistance > 0.0
    }

    func showSpeed(_ metersPerSecond: Double) {
        circularView.indicatorFillment = unit.calculateFillment(for: metersPerSecond)
        speedViewController.speed = unit.calculateSpeed(for: metersPerSecond)
    }

    func renderUnavailable(message: String) {
        showsSpeed = false
        speedAnimator.jump(to: 0.0)
        speedViewController.speed = nil
        locationViewController.show(message: message)
    }
}

// MARK: - Obj-C Selectors

@objc private extension ContentViewController {
    func showSettings() {
        let settingsViewController = SettingsViewController()
        settingsViewController.modalPresentationStyle = .fullScreen
        settingsViewController.delegate = self

        present(settingsViewController, animated: true, completion: nil)
    }

    func confirmTripDistanceReset() {
        let alertController = UIAlertController(title: "ContentViewController.ResetTripDistance.Title".localized, message: nil, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "ContentViewController.ResetTripDistance.Cancel".localized, style: .cancel))
        alertController.addAction(UIAlertAction(title: "ContentViewController.ResetTripDistance.Confirm".localized, style: .destructive) { _ in
            let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
            impactGenerator.prepare()

            self.delegate?.contentViewControllerDidResetTripDistance(self)

            impactGenerator.impactOccurred()
        })

        present(alertController, animated: true, completion: nil)
    }

    func selectNextUnit() {
        let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
        impactGenerator.prepare()

        unit = unit.next

        impactGenerator.impactOccurred()
    }
}

// MARK: - UI Setup

private extension ContentViewController {
    func setupCircularView() {
        view.addSubview(circularView)

        NSLayoutConstraint.activate([
            circularView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20.0),
            circularView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20.0),
            circularView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            circularView.heightAnchor.constraint(equalTo: circularView.widthAnchor, multiplier: 1.0),
        ])
    }

    func setupGestureRecognizer() {
        let gestureRecognizer = UISwipeGestureRecognizer(target: self, action: #selector(selectNextUnit))
        gestureRecognizer.direction = .down
        view.addGestureRecognizer(gestureRecognizer)
    }

    func setupLocationView() {
        locationViewController = LocationViewController()
        addChild(locationViewController)

        let tripDistanceStackView = UIStackView(arrangedSubviews: [tripDistanceLabel, resetTripDistanceButton])
        tripDistanceStackView.alignment = .center

        let stackView = UIStackView(arrangedSubviews: [locationViewController.view, tripDistanceStackView])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .center
        view.addSubview(stackView)

        let freeSpaceLayoutGuide = UILayoutGuide()
        view.addLayoutGuide(freeSpaceLayoutGuide)

        NSLayoutConstraint.activate([
            freeSpaceLayoutGuide.topAnchor.constraint(equalTo: circularView.bottomAnchor),
            freeSpaceLayoutGuide.bottomAnchor.constraint(equalTo: settingsButtonView.topAnchor),
            resetTripDistanceButton.heightAnchor.constraint(equalToConstant: 44.0),
            resetTripDistanceButton.widthAnchor.constraint(equalToConstant: 44.0),
            stackView.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: freeSpaceLayoutGuide.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20.0),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: freeSpaceLayoutGuide.bottomAnchor),
            stackView.topAnchor.constraint(greaterThanOrEqualTo: freeSpaceLayoutGuide.topAnchor),
        ])
        locationViewController.didMove(toParent: self)
    }

    func setupSettingsButtonView() {
        view.addSubview(settingsButtonView)
        NSLayoutConstraint.activate([
            settingsButtonView.heightAnchor.constraint(equalToConstant: 44.0),
            settingsButtonView.widthAnchor.constraint(equalToConstant: 44.0),
            settingsButtonView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8.0),
            settingsButtonView.bottomAnchor.constraint(equalTo: swipeInfoLabel.bottomAnchor, constant: 12.0),
        ])
    }

    func setupSpeedView() {
        speedViewController = SpeedViewController()
        addChild(speedViewController)

        let speedView = speedViewController.view!
        view.addSubview(speedView)

        speedView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            speedView.trailingAnchor.constraint(equalTo: circularView.trailingAnchor),
            speedView.bottomAnchor.constraint(equalTo: circularView.bottomAnchor),
        ])
        speedViewController.didMove(toParent: self)
    }

    func setupSwipeInfoLabel() {
        view.addSubview(swipeInfoLabel)
        swipeInfoLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            swipeInfoLabel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            swipeInfoLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20.0),
        ])
    }
}

extension ContentViewController: SettingsViewControllerDelegate {
    func settingsViewControllerDidSelectTheme(_ settingsViewController: SettingsViewController) {
        settingsViewController.dismiss(animated: true) {
            self.delegate?.contentViewControllerDidChangeTheme(self)
        }
    }

    func settingsViewControllerDidTapCloseButton(_ settingsViewController: SettingsViewController) {
        settingsViewController.dismiss(animated: true, completion: nil)
    }
}
