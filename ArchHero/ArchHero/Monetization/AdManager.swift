import UIKit

/// Ad Manager placeholder for ad network integration.
/// To integrate ads for monetization:
///
/// 1. **Google AdMob** (Recommended):
///    - Add GoogleMobileAds SDK via SPM or CocoaPods
///    - Add your AdMob App ID to Info.plist under GADApplicationIdentifier
///    - Initialize: GADMobileAds.sharedInstance().start(completionHandler: nil)
///
/// 2. **Unity Ads** (Alternative):
///    - Add UnityAds SDK
///    - Initialize with your Game ID
///
/// Ad Types to implement:
/// - **Banner Ads**: Show at bottom of main menu
/// - **Interstitial Ads**: Show between room transitions (every 3-5 rooms)
/// - **Rewarded Ads**: Show for revives and bonus coins
///
/// Revenue Strategy:
/// - Free players see ads; "Remove Ads" IAP hides banner and interstitial
/// - Rewarded ads always available (opt-in by player for rewards)
/// - Interstitial frequency: 1 per 3 rooms, max 5 per session
///
class AdManager {

    static let shared = AdManager()

    private var interstitialCount: Int = 0
    private let maxInterstitialsPerSession: Int = 5
    private let interstitialFrequency: Int = 3  // Every N rooms
    private var roomsSinceLastAd: Int = 0

    private init() {}

    // MARK: - Initialization

    /// Call this in AppDelegate didFinishLaunchingWithOptions
    func initialize() {
        // In production:
        // GADMobileAds.sharedInstance().start(completionHandler: nil)
        print("[AdManager] Ad SDK initialized")
    }

    // MARK: - Banner Ads

    func showBanner(in viewController: UIViewController) {
        guard !PersistenceManager.shared.adsRemoved else { return }
        // In production:
        // let bannerView = GADBannerView(adSize: GADAdSizeBanner)
        // bannerView.adUnitID = "ca-app-pub-XXXXXXXX/YYYYYYYY"
        // bannerView.rootViewController = viewController
        // bannerView.load(GADRequest())
        // viewController.view.addSubview(bannerView)
        print("[AdManager] Banner ad shown")
    }

    func hideBanner() {
        print("[AdManager] Banner ad hidden")
    }

    // MARK: - Interstitial Ads

    func shouldShowInterstitial() -> Bool {
        guard !PersistenceManager.shared.adsRemoved else { return false }
        guard interstitialCount < maxInterstitialsPerSession else { return false }
        roomsSinceLastAd += 1
        return roomsSinceLastAd >= interstitialFrequency
    }

    func showInterstitial(from viewController: UIViewController, completion: @escaping () -> Void) {
        guard shouldShowInterstitial() else {
            completion()
            return
        }

        interstitialCount += 1
        roomsSinceLastAd = 0

        // In production:
        // Load and present GADInterstitialAd
        // On dismiss, call completion()
        print("[AdManager] Interstitial ad shown (\(interstitialCount)/\(maxInterstitialsPerSession))")
        completion()
    }

    // MARK: - Rewarded Ads

    func loadRewardedAd() {
        // In production:
        // GADRewardedAd.load(withAdUnitID: "ca-app-pub-XXX/YYY", request: GADRequest()) { ad, error in ... }
        print("[AdManager] Rewarded ad loaded")
    }

    func showRewardedAd(from viewController: UIViewController, onReward: @escaping (AdRewardType) -> Void) {
        // In production:
        // Present the loaded rewarded ad
        // On reward callback, call onReward with the reward type

        // For development, simulate immediate reward:
        print("[AdManager] Rewarded ad shown - granting reward")
        onReward(.revive)
    }

    func isRewardedAdReady() -> Bool {
        // In production: return rewardedAd != nil
        return true
    }

    // MARK: - Room Tracking

    func onRoomComplete() {
        roomsSinceLastAd += 1
    }

    func resetSession() {
        interstitialCount = 0
        roomsSinceLastAd = 0
    }
}

enum AdRewardType {
    case revive
    case doubleCoins
    case bonusAbility
}
