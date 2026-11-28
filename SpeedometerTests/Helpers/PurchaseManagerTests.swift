@testable import Speedometer
import StoreKit
import XCTest

@MainActor
final class PurchaseManagerTests: XCTestCase {
    private var store: FakeStore!

    private var purchaseManager: PurchaseManager!

    override func setUp() async throws {
        try await super.setUp()

        store = FakeStore()
        purchaseManager = PurchaseManager(storeKit: store.calls)
        purchaseManager.start()
        // Updates sent before the subscription, or a first refresh still pending, would make a test pass without the code it tests.
        try await waitUntil { self.store.isSubscribed && self.store.refreshCount > 0 }
    }

    override func tearDown() async throws {
        store = nil
        purchaseManager = nil

        try await super.tearDown()
    }

    func testPurchaseMakesSupporter() async throws {
        let isPurchased = try await purchaseManager.purchase(Tip.small, in: windowScene())

        XCTAssertTrue(isPurchased)
        XCTAssertTrue(purchaseManager.isSupporter)
    }

    func testFailedPurchaseThrowsAndKeepsNonSupporter() async throws {
        store.purchaseError = StoreKitError.networkError(URLError(.notConnectedToInternet))

        do {
            _ = try await purchaseManager.purchase(Tip.small, in: windowScene())
            XCTFail("A failed purchase has to throw.")
        } catch {
            XCTAssertFalse(purchaseManager.isSupporter)
        }
    }

    func testPendingOrCanceledPurchaseKeepsNonSupporter() async throws {
        store.completesPurchase = false

        let isPurchased = try await purchaseManager.purchase(Tip.small, in: windowScene())

        XCTAssertFalse(isPurchased)
        XCTAssertFalse(purchaseManager.isSupporter)
    }

    func testRestoreMakesSupporterForEarlierTip() async throws {
        store.ownsTip = true

        let isSupporter = try await purchaseManager.restore()

        XCTAssertTrue(isSupporter)
    }

    func testRestoreWithoutTipKeepsNonSupporter() async throws {
        let isSupporter = try await purchaseManager.restore()

        XCTAssertFalse(isSupporter)
    }

    func testStartMakesSupporterForEarlierTip() async throws {
        store.ownsTip = true

        let relaunchedPurchaseManager = PurchaseManager(storeKit: store.calls)
        relaunchedPurchaseManager.start()

        try await waitUntil { relaunchedPurchaseManager.isSupporter }
    }

    func testUpdateAfterRefundEndsSupporter() async throws {
        _ = try await purchaseManager.purchase(Tip.small, in: windowScene())
        XCTAssertTrue(purchaseManager.isSupporter)

        store.ownsTip = false
        store.sendUpdate()

        try await waitUntil { self.purchaseManager.isSupporter == false }
    }

    func testUpdateAfterApprovedAskToBuyMakesSupporter() async throws {
        store.ownsTip = true
        store.sendUpdate()

        try await waitUntil { self.purchaseManager.isSupporter }
    }
}

private extension PurchaseManagerTests {
    func windowScene() throws -> UIWindowScene {
        try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
    }

    /// The supporter status follows transaction updates asynchronously.
    func waitUntil(_ condition: @escaping () -> Bool, file: StaticString = #filePath, line: UInt = #line) async throws {
        for _ in 0 ..< 50 where condition() == false {
            try await Task.sleep(for: .milliseconds(100))
        }

        XCTAssertTrue(condition(), file: file, line: line)
    }
}

@MainActor
private final class FakeStore {
    var completesPurchase = true

    var ownsTip = false

    var purchaseError: Error?

    private(set) var refreshCount = 0

    private var updateContinuations: [AsyncStream<Void>.Continuation] = []

    var isSubscribed: Bool {
        updateContinuations.isEmpty == false
    }

    var calls: PurchaseManager.StoreKitCalls {
        PurchaseManager.StoreKitCalls { [self] in
            refreshCount += 1

            return ownsTip
        } purchase: { [self] _, _ in
            if let purchaseError {
                throw purchaseError
            }

            if completesPurchase {
                ownsTip = true
            }

            return completesPurchase
        } sync: {} updates: { [self] in
            AsyncStream { continuation in
                updateContinuations.append(continuation)
            }
        }
    }

    func sendUpdate() {
        for continuation in updateContinuations {
            continuation.yield()
        }
    }
}
