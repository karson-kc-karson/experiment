# Arch Hero - App Store Submission Guide

## Pre-Submission Checklist

### 1. Apple Developer Account
- [ ] Enroll in Apple Developer Program ($99/year) at developer.apple.com
- [ ] Create App ID in Certificates, Identifiers & Profiles
- [ ] Bundle ID: `com.archhero.game` (change to your own)

### 2. App Store Connect Setup
- [ ] Create new app in App Store Connect
- [ ] Set pricing (Free with IAP)
- [ ] Configure In-App Purchases:
  - `com.archhero.removeads` - Non-Consumable - $2.99
  - `com.archhero.coins500` - Consumable - $0.99
  - `com.archhero.coins2000` - Consumable - $2.99
  - `com.archhero.coins5000` - Consumable - $4.99
  - `com.archhero.starterpack` - Non-Consumable - $1.99

### 3. Ad Network Integration
- [ ] Create Google AdMob account at admob.google.com
- [ ] Add AdMob App ID to Info.plist
- [ ] Add GoogleMobileAds SDK via Swift Package Manager
- [ ] Create ad units: Banner, Interstitial, Rewarded
- [ ] Replace placeholder ad unit IDs in AdManager.swift

### 4. App Icons
- [ ] Create 1024x1024 app icon
- [ ] Add to Assets.xcassets/AppIcon.appiconset
- [ ] Xcode auto-generates all required sizes

### 5. Screenshots (Required)
- [ ] 6.7" (iPhone 15 Pro Max): 1290 x 2796px
- [ ] 6.5" (iPhone 14 Plus): 1284 x 2778px
- [ ] 5.5" (iPhone 8 Plus): 1242 x 2208px
- [ ] 12.9" iPad Pro: 2048 x 2732px
- Capture: Gameplay, upgrade screen, boss fight, main menu

### 6. App Store Metadata

**App Name:** Arch Hero - Dungeon Archer

**Subtitle:** Roguelike Action Shooter

**Description:**
Become the ultimate archer and survive endless dungeon rooms! Arch Hero is an action-packed roguelike where you battle waves of enemies, defeat powerful bosses, and collect game-changing abilities.

FEATURES:
• Auto-attack system - stand still to fire, move to dodge
• 17+ unique abilities to discover and combine
• 6 enemy types with distinct AI behaviors
• Epic boss battles every 10 rooms
• 20 chapters of increasing difficulty
• Roguelike progression - every run is different
• Beautiful procedural sprite graphics

ABILITIES:
Multi Shot, Pierce, Homing Arrows, Bouncy Wall, Diagonal Arrows, Critical Hit, Life Steal, Shield, and many more!

Download now and see how far you can survive!

**Keywords:** archer, roguelike, dungeon, action, shooter, rpg, hero, survival, arrows, adventure

**Category:** Games > Action

**Age Rating:** 9+ (Infrequent/Mild Cartoon or Fantasy Violence)

### 7. Privacy
- [ ] Privacy Policy URL (required)
- [ ] App Privacy details in App Store Connect
- [ ] Data collection: Device ID (for ads), no personal data

### 8. Build & Archive
```bash
# In Xcode:
# 1. Select "Any iOS Device" as build target
# 2. Product > Archive
# 3. Distribute App > App Store Connect
# 4. Upload
```

### 9. Review Guidelines Compliance
- [x] No crashes (test thoroughly)
- [x] IAP clearly described
- [x] No misleading content
- [x] Age-appropriate content
- [x] Privacy policy provided
- [x] No private API usage
- [x] Supports required device sizes

## Revenue Projections

### Ad Revenue (Conservative)
- Banner ads: ~$1-3 CPM
- Interstitial ads: ~$5-15 CPM
- Rewarded ads: ~$10-30 CPM
- Estimated: $5-20/day per 1000 DAU

### IAP Revenue
- Remove Ads conversion: ~2-5% of players
- Coin pack conversion: ~1-3% of players
- Average revenue per paying user: $3-5

## Post-Launch
- [ ] Monitor crash reports in Xcode Organizer
- [ ] Respond to App Store reviews
- [ ] Plan content updates (new chapters, abilities, enemies)
- [ ] A/B test ad frequency and IAP pricing
- [ ] Add Game Center leaderboards
- [ ] Add haptic feedback (UIImpactFeedbackGenerator)
