import CoreLocation
import UIKit

class RootViewController: UIViewController {
    private let locationManager = CLLocationManager()
    private var contentViewController: ContentViewController?
    private var liveUpdatesTask: Task<Void, Never>?
    private var handledAuthorizationStatus: CLAuthorizationStatus?
    private var measurement = SpeedMeasurement()
    private var serviceSession: CLServiceSession?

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

        liveUpdatesTask = observe(CLLocationUpdate.liveUpdates(.automotiveNavigation)) { rootViewController, update in
            rootViewController.handle(update)
        }
    }

    func stopLiveUpdates() {
        liveUpdatesTask?.cancel()
        liveUpdatesTask = nil
        contentViewController = nil
    }

    func handle(_ update: CLLocationUpdate) {
        guard let locationUpdate = LocationUpdate(update), let readout = measurement.readout(for: locationUpdate) else {
            return
        }

        contentViewController?.render(readout)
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

// MARK: - OnboardingViewControllerDelegate

extension RootViewController: OnboardingViewControllerDelegate {
    func didTapAuthorizeButton() {
        startServiceSession()
    }
}
