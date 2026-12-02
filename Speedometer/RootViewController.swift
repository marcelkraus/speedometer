import CoreLocation
import UIKit

class RootViewController: UIViewController {
    private let locationManager = CLLocationManager()
    private var contentViewController: ContentViewController?
    private var backgroundActivitySession: CLBackgroundActivitySession?
    private var liveUpdatesTask: Task<Void, Never>?
    private var handledAuthorizationStatus: CLAuthorizationStatus?
    private var isInBackground = false
    private var measurement = SpeedMeasurement()
    private var serviceSession: CLServiceSession?
    private var standstill = Standstill()
    private var standstillEndTask: Task<Void, Never>?

    override func viewDidLoad() {
        super.viewDidLoad()

        isInBackground = UIApplication.shared.applicationState == .background
        observe(NotificationCenter.default.notifications(named: UIApplication.didEnterBackgroundNotification)) { rootViewController, _ in
            rootViewController.enterBackground()
        }
        observe(NotificationCenter.default.notifications(named: UIApplication.willEnterForegroundNotification)) { rootViewController, _ in
            rootViewController.enterForeground()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if locationManager.authorizationStatus != .notDetermined {
            startServiceSession()
        }
        selectViewController()
    }
}

// MARK: - Private Methods

private extension RootViewController {
    func selectViewController() {
        let authorizationStatus = locationManager.authorizationStatus
        guard authorizationStatus != handledAuthorizationStatus else {
            return
        }

        handledAuthorizationStatus = authorizationStatus
        stopLiveUpdates()

        transition(to: LoadingViewController()) { _ in
            switch authorizationStatus {
            case .notDetermined:
                let onboardingViewController = OnboardingViewController()
                onboardingViewController.delegate = self

                self.transition(to: onboardingViewController)
            case .restricted:
                self.transition(to: MessageViewController(messageType: .locationAuthorizationStatusRestricted))
            case .authorizedWhenInUse, .authorizedAlways:
                let contentViewController = ContentViewController()

                self.transition(to: contentViewController) { _ in
                    // The permission may have changed again during the transition.
                    guard self.handledAuthorizationStatus == authorizationStatus else {
                        return
                    }

                    self.startLiveUpdates(for: contentViewController)
                }
            default:
                self.transition(to: MessageViewController(messageType: .locationAuthorizationStatusDenied))
            }
        }
    }

    /// Creating the session asks for the permission, so it waits until onboarding is done.
    func startServiceSession() {
        guard serviceSession == nil else {
            return
        }

        let serviceSession = CLServiceSession(authorization: .whenInUse)
        self.serviceSession = serviceSession

        observe(serviceSession.diagnostics) { rootViewController, _ in
            rootViewController.selectViewController()
        }
    }

    func startLiveUpdates(for contentViewController: ContentViewController) {
        stopLiveUpdates()
        self.contentViewController = contentViewController
        measurement = SpeedMeasurement()
        contentViewController.delegate = self
        showTripDistance()

        #if DEBUG
            if let readout = Readout.screenshot {
                contentViewController.render(readout)

                return
            }
        #endif

        // Keeps the trip distance counting while the screen is locked or another app is in front.
        backgroundActivitySession = CLBackgroundActivitySession()
        liveUpdatesTask = observe(CLLocationUpdate.liveUpdates(.automotiveNavigation)) { rootViewController, update in
            rootViewController.handle(update)
        }
    }

    func stopLiveUpdates() {
        pauseLiveUpdates()
        contentViewController = nil
    }

    /// Keeps the content screen, so the live updates can resume when the app returns to the foreground.
    func pauseLiveUpdates() {
        liveUpdatesTask?.cancel()
        liveUpdatesTask = nil
        backgroundActivitySession?.invalidate()
        backgroundActivitySession = nil
        cancelStandstillEnd()
        standstill = Standstill()
    }

    func enterBackground() {
        isInBackground = true
        scheduleStandstillEnd()
    }

    func enterForeground() {
        isInBackground = false
        cancelStandstillEnd()

        if liveUpdatesTask == nil, let contentViewController {
            startLiveUpdates(for: contentViewController)
        }
    }

    func scheduleStandstillEnd() {
        guard isInBackground, standstillEndTask == nil, let end = standstill.end else {
            return
        }

        standstillEndTask = Task { [weak self] in
            try? await Task.sleep(until: end, clock: .continuous)
            guard Task.isCancelled == false else {
                return
            }

            self?.pauseLiveUpdates()
        }
    }

    func handle(_ update: CLLocationUpdate) {
        guard let locationUpdate = LocationUpdate(update), let readout = measurement.readout(for: locationUpdate) else {
            return
        }

        trackStandstill(readout)
        contentViewController?.render(readout)
        showTripDistance()
    }

    func trackStandstill(_ readout: Readout) {
        let now = ContinuousClock.now
        // iOS may suspend the app at a standstill, so the timer may not have run.
        if isInBackground, standstill.hasEnded(at: now) {
            pauseLiveUpdates()

            return
        }

        let end = standstill.end
        standstill.track(readout, at: now)
        if standstill.end != end {
            cancelStandstillEnd()
            scheduleStandstillEnd()
        }
    }

    func cancelStandstillEnd() {
        standstillEndTask?.cancel()
        standstillEndTask = nil
    }

    func showTripDistance() {
        contentViewController?.tripDistance = measurement.tripDistance
    }

    @discardableResult
    func observe<Elements: AsyncSequence>(_ elements: Elements, with handle: @escaping (RootViewController, Elements.Element) -> Void) -> Task<Void, Never> {
        Task { [weak self] in
            do {
                for try await element in elements {
                    guard let self else {
                        return
                    }

                    handle(self, element)
                }
            } catch {}
        }
    }
}

// MARK: - ContentViewControllerDelegate

extension RootViewController: ContentViewControllerDelegate {
    /// Every screen reads the theme when it is built, so a new content screen shows the new one.
    func contentViewControllerDidChangeTheme(_ changedContentViewController: ContentViewController) {
        // The permission may have changed while the settings were open.
        guard changedContentViewController === contentViewController else {
            return
        }

        let contentViewController = ContentViewController()
        contentViewController.delegate = self
        self.contentViewController = contentViewController
        showTripDistance()
        transition(to: contentViewController)
    }

    func contentViewControllerDidResetTripDistance(_: ContentViewController) {
        measurement.resetTripDistance()
        showTripDistance()
    }
}

// MARK: - OnboardingViewControllerDelegate

extension RootViewController: OnboardingViewControllerDelegate {
    func didTapAuthorizeButton() {
        startServiceSession()
    }
}
