import StoreKit
import UIKit

@MainActor
final class PurchaseManager {
    /// The calls into the App Store; a test cannot create a Product or a Transaction, so it replaces these instead.
    struct StoreKitCalls {
        static let live = StoreKitCalls {
            // Every tip is a non-consumable, so any current entitlement marks a supporter.
            for await verificationResult in Transaction.currentEntitlements {
                if case let .verified(transaction) = verificationResult, transaction.revocationDate == nil {
                    return true
                }
            }

            return false
        } purchase: { tip, scene in
            guard let product = try await Product.products(for: [tip.rawValue]).first else {
                throw StoreKitError.notAvailableInStorefront
            }

            guard case let .success(verificationResult) = try await product.purchase(confirmIn: scene) else {
                return false
            }

            return await finish(verificationResult)
        } sync: {
            try await AppStore.sync()
        } updates: {
            AsyncStream { continuation in
                let task = Task {
                    for await verificationResult in Transaction.updates {
                        guard await finish(verificationResult) else {
                            continue
                        }

                        continuation.yield()
                    }
                }
                continuation.onTermination = { _ in
                    task.cancel()
                }
            }
        }

        var ownsTip: @MainActor () async -> Bool
        var purchase: @MainActor (Tip, UIScene) async throws -> Bool
        /// Syncing asks for the Apple ID, which no test can answer.
        var sync: @MainActor () async throws -> Void
        var updates: @MainActor () -> AsyncStream<Void>

        private static func finish(_ verificationResult: VerificationResult<Transaction>) async -> Bool {
            guard case let .verified(transaction) = verificationResult else {
                return false
            }

            await transaction.finish()

            return true
        }
    }

    private let storeKit: StoreKitCalls

    private(set) var isSupporter = false

    private var transactionUpdatesTask: Task<Void, Never>?

    nonisolated init(storeKit: StoreKitCalls = .live) {
        self.storeKit = storeKit
    }

    isolated deinit {
        transactionUpdatesTask?.cancel()
    }

    func start() {
        guard transactionUpdatesTask == nil else {
            return
        }

        // A tip approved later through Ask to Buy, or a refund, arrives as an update.
        transactionUpdatesTask = Task { [weak self, storeKit] in
            for await _ in storeKit.updates() {
                await self?.refresh()
            }
        }

        Task {
            await refresh()
        }
    }

    func products() async throws -> [Product] {
        try await Product.products(for: Tip.allCases.map(\.rawValue)).sorted { $0.price < $1.price }
    }

    func purchase(_ tip: Tip, in scene: UIScene) async throws -> Bool {
        guard try await storeKit.purchase(tip, scene) else {
            return false
        }

        await refresh()

        return true
    }

    func restore() async throws -> Bool {
        try await storeKit.sync()
        await refresh()

        return isSupporter
    }
}

private extension PurchaseManager {
    func refresh() async {
        isSupporter = await storeKit.ownsTip()
    }
}
