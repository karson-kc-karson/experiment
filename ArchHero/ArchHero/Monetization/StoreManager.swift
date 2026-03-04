import StoreKit

enum StoreProduct: String, CaseIterable {
    case removeAds = "com.archhero.removeads"
    case coinPack500 = "com.archhero.coins500"
    case coinPack2000 = "com.archhero.coins2000"
    case coinPack5000 = "com.archhero.coins5000"
    case starterPack = "com.archhero.starterpack"

    var displayName: String {
        switch self {
        case .removeAds: return "Remove Ads"
        case .coinPack500: return "500 Coins"
        case .coinPack2000: return "2,000 Coins"
        case .coinPack5000: return "5,000 Coins"
        case .starterPack: return "Starter Pack"
        }
    }

    var coinAmount: Int {
        switch self {
        case .removeAds: return 0
        case .coinPack500: return 500
        case .coinPack2000: return 2000
        case .coinPack5000: return 5000
        case .starterPack: return 1000
        }
    }
}

@MainActor
class StoreManager: NSObject, ObservableObject {

    static let shared = StoreManager()

    @Published var products: [Product] = []
    @Published var purchasedProductIDs: Set<String> = []

    private var productIDs: Set<String> {
        Set(StoreProduct.allCases.map { $0.rawValue })
    }

    private var updates: Task<Void, Never>? = nil

    override init() {
        super.init()
        updates = observeTransactionUpdates()
        loadPurchasedProducts()
    }

    deinit {
        updates?.cancel()
    }

    func loadProducts() async {
        do {
            products = try await Product.products(for: productIDs)
            products.sort { $0.price < $1.price }
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await handlePurchase(transaction)
            await transaction.finish()
            return true
        case .userCancelled:
            return false
        case .pending:
            return false
        @unknown default:
            return false
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    private func handlePurchase(_ transaction: Transaction) async {
        let productID = transaction.productID
        purchasedProductIDs.insert(productID)
        PersistenceManager.shared.recordPurchase(productID)

        if let storeProduct = StoreProduct(rawValue: productID) {
            switch storeProduct {
            case .removeAds:
                PersistenceManager.shared.adsRemoved = true
            case .coinPack500, .coinPack2000, .coinPack5000, .starterPack:
                PersistenceManager.shared.addCoins(storeProduct.coinAmount)
            }
            PersistenceManager.shared.saveData()
        }
    }

    func restorePurchases() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                purchasedProductIDs.insert(transaction.productID)
                PersistenceManager.shared.recordPurchase(transaction.productID)
            }
        }
        PersistenceManager.shared.saveData()
    }

    private func observeTransactionUpdates() -> Task<Void, Never> {
        return Task(priority: .background) { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await self?.handlePurchase(transaction)
                    await transaction.finish()
                }
            }
        }
    }

    private func loadPurchasedProducts() {
        purchasedProductIDs = Set(PersistenceManager.shared.purchasedItems)
        if purchasedProductIDs.contains(StoreProduct.removeAds.rawValue) {
            PersistenceManager.shared.adsRemoved = true
        }
    }

    func isPurchased(_ product: StoreProduct) -> Bool {
        return purchasedProductIDs.contains(product.rawValue)
    }
}

enum StoreError: Error {
    case failedVerification
    case purchaseFailed
}
