# AFTERLIGHT monetization integration plan

## Product decisions
- Optional rewarded ads only: the player explicitly chooses to watch an ad for a clearly disclosed cosmetic or convenience reward.
- No ads during the first-run tutorial, active exploration, or immediately after a purchase.
- Avoid disruptive interstitials in this short exploration prototype.
- AFTERLIGHT Premium is a one-time, non-consumable Google Play in-app product that removes ads.
- Core exploration and tutorial remain playable without paying. No paid gameplay advantage.

## Required production configuration
1. Create the Android app in Google Play Console and configure the non-consumable product ID `afterlight_premium`.
2. Create an AdMob app and rewarded-ad unit. Use Google's official test ad unit IDs during development; never ship test IDs as production IDs.
3. Add a maintained Godot 4 Android plugin for Google Mobile Ads and Google Play Billing, pin its version, and configure its Android export dependencies.
4. Verify purchase tokens with Google Play (preferably through a small backend) before granting Premium. Persist and restore entitlements; never trust a local boolean as proof of payment.
5. Add consent/privacy handling and age-appropriate ad settings before enabling ads. Do not profile minors or use personalized advertising for child-directed experiences.
6. Test purchase, cancellation, pending payment, restore, offline startup, ad-unavailable, and no-fill paths on internal Play testing.

## Integration boundary
This repository currently has no AdMob app ID, ad-unit ID, Play product configuration, billing plugin, or purchase-verification backend. The game must not display fake ads or claim a purchase succeeded until those are configured and verified. Keep the provider behind a small adapter so the game can run normally when ads or billing are unavailable.

## Planned user-facing flow
- Settings → AFTERLIGHT Premium: concise benefits, one-time price supplied by Google Play at runtime, purchase and restore actions.
- Rewarded ad: explicit opt-in button, reward description shown before playback, grant reward only after the SDK confirms completion.
- Premium entitlement: hide all ad placements and rewarded-ad prompts; restore from Google Play on reinstall/new device.
