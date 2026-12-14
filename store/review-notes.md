# Apple incelemecisi için not (App Review Information → Notes)

App Store Connect → Version → **App Review Information**.
- Sign-in required: **No** (demo hesabı gerekmez).
- Contact: kullanıcının adı, telefonu, e-postası (App Store Connect'e kendisi girer).
- Notes alanına aşağıdaki İngilizce metin yapıştırılır. Hesap ve giriş yok; ilerleme iCloud (CloudKit) ile kendiliğinden eşitlenir.

---

Thank you for reviewing Doublo. This is the complete list of features, including those that appear only later in normal play. No account is needed.

FASTEST WAY TO SEE EVERYTHING
1. Settings (bottom bar) > Purchases > Doublo Pro > solve the parental gate (a multiplication, e.g. 14 × 6 = 84) > confirm with the sandbox account. All 20 worlds and all boards open at once.
2. Settings > Board: choose any board, including the Golden board.
3. Finish one game (fill the board) to see the game-over screen and the tracking prompt.

ATTACHED VIDEO (build 4, iPhone 13)
Recorded with Doublo Pro already purchased in the sandbox, so all worlds and boards are open, and with the parental gate turned off in Settings. On a new install the worlds and boards are locked and the parental gate is on, as described below.

GAME
- 20 worlds with 11 characters each. One star in a world opens the next; Doublo Pro opens all.
- Up to 3 stars per world (60 in total). The last character is crowned and marks the world on the map.
- Undo and Second Chance (once per game) use boosters. When none are left, the buttons offer an optional rewarded ad instead.

BOARDS (Settings > Board; locked ones are shown with a lock)
- World's own board: always available.
- Golden board: collect all 60 stars, or get Doublo Pro. In builds 1 and 2 it was not shown until earned and we had not mentioned it. It is now always listed with its condition.
- Rainbow, Night sky, Candy, Wood: Board Pack or Doublo Pro.

BOTTOM BAR
- Tasks: three daily tasks and a bonus, new at local midnight.
- Gift: daily login gift, 7-day cycle. After tapping Collect, "Double with an ad" offers an optional rewarded ad that doubles that day's gift, once a day.
- Album: characters found so far.
- Profile: optional nickname and avatar (kept on the device and in the player's own iCloud, never shown to others) and achievements.
- Settings: sound, music, haptics, board, language (11), iCloud sync, purchases, parental gate, reset progress, how to play, rate, support, privacy policy.

IN-APP PURCHASES (non-consumable, behind the parental gate; Restore Purchases is not)
- Doublo Pro: no ads between games, all worlds, all boards, daily bonus (+1 Undo, +1 Second Chance).
- Board Pack: four special boards.
- Remove Ads: no ads between games. Not listed once Doublo Pro is owned, which includes it.
Optional rewarded ads stay available after any purchase.
The review screenshot attached to the three purchases was taken in build 1 and still shows "Tell a friend". App Store Connect does not let us replace it during this submission. That button is not in build 4.

ADS, TRACKING, AGE
- Google AdMob, rating "G". Interstitials only after a game ends, not in the first 3 games, at least 3 minutes apart.
- Ads may not be available before release: Google currently returns "no ad to show" for this unpublished app. If no rewarded ad can be loaded, the app says "Please try again a bit later.", no reward is given, and everything else keeps working.
- Tracking prompt: once, after the first finished game, not for minors.
- Google consent form and Settings > Privacy options: only where required (EEA, UK, Switzerland).
- iOS 26+: Declared Age Range is requested once. Minors get non-personalized ads and no tracking prompt.

OTHER
- Game Center (optional): leaderboards and achievements.
- Progress syncs through the player's private iCloud (CloudKit); can be turned off in Settings.
- No server of our own and no remote configuration; the app does not detect App Review, TestFlight or sandbox. Ads come from Google and need a connection; the rest works offline.
- iPhone app; on iPad it runs in compatibility mode with the same features.
- Only Apple's encryption is used.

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


## Resolution Center yanıtı (Guideline 5.6 reddi, 1.0 build 1 → build 2)

Hello,

Thank you for your review. We checked the full Doublo 1.0 build and want to be transparent: the app contains no hidden, dormant or remotely enabled features.

- No remote configuration: all settings ship inside the app bundle. The app has no server and only talks to Apple services (StoreKit, Game Center, CloudKit) and Google AdMob/UMP.
- The app does not detect TestFlight, sandbox or App Review, and behaves the same during review as for customers.
- Developer tools (screenshot sample data, a sound preview screen) exist only in Debug builds and are not in the submitted build.

Some behavior intentionally varies, and all of it is now listed in the Review Notes: worlds unlock with stars or with Doublo Pro; interstitial ads appear only after a game ends and not in the first 3 games; the Google consent form appears only in the EEA/UK; on iOS 26+ minors get non-personalized ads; daily content resets at local midnight. In the new build (1.0 (2)) the App Tracking Transparency prompt appears after the first finished game, so it can be seen quickly during review.

If a specific screen or behavior raised this concern, could you tell us which one? We will explain or change it right away.

Best regards

## Resolution Center yanıtı (Guideline 5.6, ikinci red, 1.0 build 2 → build 4)

Hello,

Thank you for the review. In our previous reply we said the app contains no hidden or dormant features. That was not correct, and we apologize. We have since checked build 2 again for anything a reviewer could not see and found the items below. None of it was meant to mislead you, and build 4 corrects all of it.

1. Golden board. This cosmetic reward, given for collecting all 60 stars, did not appear in Settings > Board until it was earned, and our Review Notes did not mention it. It is now always listed, with a lock and its condition, and Doublo Pro also unlocks it so you can try it right away.
2. "Tell a friend". In build 2 we turned this share button off because the App Store page did not exist yet, but its code was still in the app. It is now removed completely. The review screenshot attached to our in-app purchases is from build 1 and still shows it, because App Store Connect does not let us replace it during this submission.
3. Doubling the daily gift with an optional rewarded ad was in the app but missing from our notes. It is now described. Google may have no ad to show before the app is released; the app then asks the player to try again later.
4. Our previous Review Notes said the app had no feature flags. That was not accurate either: two settings inside the app bundle controlled the share button and Game Center. They were never remote. Both are removed, and Game Center is simply always on.
5. We also corrected our age rating answers (Parental Controls and Age Assurance) and added all three purchases to our privacy policy.

The Review Notes now list every feature and how to reach it in a few minutes, and we attached a short video of build 4. The app has no remote configuration and does not detect App Review.

If your concern was about something else, please tell us which screen or behavior it was and we will address it.

Best regards
