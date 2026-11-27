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

AGE RANGE
On iOS 26 and later the app asks for the Declared Age Range once, before ads start. Children and teens get age-appropriate, non-personalized ads and no tracking prompt. The app has no server and no accounts: progress stays on the device and in the player's own iCloud, so there is no server-side data to revoke if a parent withdraws consent.

PARENTAL GATE
Before the in-app purchase, the app shows a parental gate: a multiplication question, for example "14 × 6 = ?". Type the answer (84 in this example) and tap Continue. The gate is on by default. It can be turned off in Settings > Parental gate, which also asks the question first. "Restore Purchases" is not behind the gate.

IN-APP PURCHASE
There are three non-consumable products, all in Settings (bottom bar on the world map) > Purchases, each behind a parental gate:
- "Doublo Pro" (com.burakaydin.doublo.pro): removes the ads between games, gives a daily bonus (+1 Undo, +1 Second Chance), unlocks every special board and opens every world without stars. Achievements still count real progress.
- "Board Pack" (com.burakaydin.doublo.boards): four cosmetic boards, chosen in Settings > Board.
- "Remove Ads" (com.burakaydin.doublo.removeads): removes the ads between games. Hidden after buying Doublo Pro, which includes it.
Optional rewarded ads (for an extra Undo or Second Chance) stay available after any purchase, because the player chooses to watch them.
To test: Settings > tap a product > answer the parental gate > confirm with the sandbox account. To test restoring: Settings > Restore Purchases.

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

## Doublo Pro ve Tahta paketi (In-App Purchases)

- Product ID: `com.burakaydin.doublo.pro` · Type: Non-Consumable · Fiyat: Türkiye 399,99 TL (kullanıcı kararı), diğer bölgeler 9,99 $ basamağı.
  - English: Display Name "Doublo Pro", Description "No ads, daily bonus, all boards and worlds."
  - Türkçe: Görünen ad "Doublo Pro", Açıklama "Reklamsız, günlük bonus, bütün tahtalar ve dünyalar."
- Product ID: `com.burakaydin.doublo.boards` · Type: Non-Consumable · Fiyat: Türkiye 99,99 TL, diğer bölgeler 2,49 $ basamağı.
  - English: Display Name "Board Pack", Description "Four special boards for every world."
  - Türkçe: Görünen ad "Tahta Paketi", Açıklama "Bütün dünyalarda dört özel tahta."
- Her ürün için inceleme ekran görüntüsü: Ayarlar > Satın alma bölümü. Ürünler ilk sürümle birlikte incelemeye gönderilir.

