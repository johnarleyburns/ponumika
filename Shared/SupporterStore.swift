import StoreKit
import SwiftUI

/// The optional one-time Supporter contribution. It unlocks nothing: the only
/// effect is a badge in More and About. The product id must exist in App Store
/// Connect (non-consumable, $29.99); until it does, `product` stays nil and the
/// screen says the contribution is not available yet.
@MainActor @Observable
final class SupporterStore {
    static let productID = "guru.parso.ponumika.supporter"

    private(set) var isSupporter = false
    private(set) var product: Product?
    private(set) var busy = false
    private(set) var message: String?

    private var updates: Task<Void, Never>?

    init() {
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let t) = result, t.productID == SupporterStore.productID {
                    await t.finish()
                    self?.isSupporter = true
                }
            }
        }
        Task { await refresh() }
    }

    deinit { updates?.cancel() }

    func refresh() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result, t.productID == Self.productID, t.revocationDate == nil {
                isSupporter = true
            }
        }
        if product == nil {
            product = try? await Product.products(for: [Self.productID]).first
        }
    }

    func buy() async {
        guard let product else {
            message = "The contribution is not available yet."
            return
        }
        busy = true
        defer { busy = false }
        do {
            switch try await product.purchase() {
            case .success(let result):
                if case .verified(let t) = result {
                    await t.finish()
                    isSupporter = true
                    message = "Thank you."
                } else {
                    message = "The purchase could not be verified."
                }
            case .pending:
                message = "Waiting for approval."
            default:
                break
            }
        } catch {
            message = "The purchase did not go through."
        }
    }

    func restore() async {
        busy = true
        defer { busy = false }
        do {
            try await AppStore.sync()
            await refresh()
            message = isSupporter ? "Restored. Thank you." : "No earlier contribution found."
        } catch {
            message = "Could not reach the App Store."
        }
    }
}
