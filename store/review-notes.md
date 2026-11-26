# Apple incelemecisi için not (App Review Information → Notes)

App Store Connect → Version → **App Review Information**.
- Sign-in required: **No** (demo hesabı gerekmez).
- Contact: kullanıcının adı, telefonu, e-postası (App Store Connect'e kendisi girer).
- Notes alanına aşağıdaki İngilizce metin yapıştırılır. Hesap ve giriş yok; ilerleme iCloud (CloudKit) ile kendiliğinden eşitlenir.

---

Thank you for reviewing Doublo.

ACCOUNT / SIGN-IN
No account is needed. The whole game is playable without signing in. Game Center sign-in is optional; if the player declines, the game works normally without leaderboards and achievements.
Progress syncs between the player's devices through their own private iCloud database (CloudKit), using the Apple Account already on the device. There is no sign-in screen and no account is created in the app, so there is no account to delete. Syncing can be turned off in Settings > Sync with iCloud.

PARENTAL GATE
Before the in-app purchase, the app shows a parental gate: a multiplication question, for example "14 × 6 = ?". Type the answer (84 in this example) and tap Continue. The gate is on by default. It can be turned off in Settings > Parental gate, which also asks the question first. "Restore Purchases" is not behind the gate.

IN-APP PURCHASE
There is one non-consumable product: "Remove Ads" (com.burakaydin.doublo.removeads). It removes the ads shown between games. Optional rewarded ads (for an extra Undo or Second Chance) stay available after purchase, because the player chooses to watch them.
To test: open Settings (gear icon on the world map) > Remove Ads > answer the parental gate > confirm with the sandbox account. To test restoring: Settings > Restore Purchases.

ADS AND TRACKING
Ads are served by Google AdMob with the content rating set to "G".
- Interstitial ads are shown only after a game ends, never during play. None are shown in the first 3 games after install, and at least 3 minutes pass between two of them.
- The App Tracking Transparency prompt is shown once, after the player finishes 3 games (not at first launch). If tracking is not allowed, only non-personalized ads are shown.
- In the EU and UK, the Google consent form may appear at launch, and Settings shows a "Privacy options" button.
To reach the ATT prompt quickly: play a game until the board is full and the game ends, three times.

OTHER
The app works offline; ads simply do not load without a connection. The app uses no encryption other than Apple's (ITSAppUsesNonExemptEncryption = NO).

---

## Satın alma ürünü (In-App Purchases → Remove Ads)
İnceleme için ürün **ilk sürüme eklenmeli** (Version → In-App Purchases and Subscriptions → +), yoksa incelemeci satın almayı göremez.
- Product ID: `com.burakaydin.doublo.removeads` · Type: Non-Consumable · Fiyat: 4,99 $ (Türkiye 199,99 TL), belge 8.1
- English: Display Name "Remove Ads", Description "Removes ads between games."
- Türkçe: Display Name "Reklamları Kaldır", Description "Oyun aralarındaki reklamları kaldırır."
- Review Screenshot: Ayarlar ekranının "Reklamları kaldır" satırı görünen bir ekran görüntüsü (telefonda alınır).
- Review Notes (ürün için): "Settings > Remove Ads, behind a parental gate (multiplication question)."
