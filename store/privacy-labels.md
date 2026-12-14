# App Store gizlilik etiketleri (App Privacy)

App Store Connect → Uygulama → App Privacy bölümüne girilecek cevaplar.
Kaynak: Google Mobile Ads SDK veri açıklaması (developers.google.com/admob/ios/privacy/data-disclosure, Kasım 2026).
Uygulamanın kendi kodu veri toplamaz (hesap, e-posta, analiz yok); toplanan her şey reklam SDK'sından gelir.

## "Do you or your third-party partners collect data from this app?" → **Yes**

| Veri türü (Apple) | Alt tür | Kullanım amacı | Kimliğe bağlı mı? | İzleme için mi? |
|---|---|---|---|---|
| Location | Coarse Location (IP'den tahmini konum) | Third-Party Advertising, Analytics | Evet | Evet |
| Identifiers | Device ID (reklam kimliği, izin verilirse) | Third-Party Advertising, Analytics | Evet | Evet |
| Usage Data | Product Interaction | Third-Party Advertising, Analytics | Evet | Evet |
| Usage Data | Advertising Data | Third-Party Advertising, Analytics | Evet | Evet |
| Diagnostics | Crash Data | Analytics | Hayır | Hayır |
| Diagnostics | Performance Data | Third-Party Advertising, Analytics | Hayır | Hayır |
| Diagnostics | Other Diagnostic Data | Third-Party Advertising, Analytics | Hayır | Hayır |

Toplanmayanlar: Contact Info, Health, Financial Info (satın almayı Apple yönetir), Sensitive Info, Contacts, User Content, Browsing/Search History, Purchases, Precise Location.

## Notlar
- "İzleme için" (Used to Track You) cevabı, ATT izni verildiğinde reklam kimliğinin kullanılmasından gelir. İzin verilmezse SDK kişiselleştirilmemiş reklam gösterir; etiket yine de "Evet" kalır (Apple'ın kuralı: izleme *olabiliyorsa* beyan edilir).
- Uygulamanın gizlilik bildirimi: `Doublo/PrivacyInfo.xcprivacy` (UserDefaults: CA92.1, sistem açılış zamanı: 35F9.1; izleme yok). Google SDK'sı kendi bildirimini getirir.
- AdMob hesabı açılınca AdMob panelinde de "Uygulama gizlilik" ayarları bu tabloyla uyumlu olmalı.
- Yayından önce Google'ın sayfası tekrar kontrol edilmeli; SDK sürümü değişirse liste değişebilir.
- M10 denetimi: tablo Google'ın açıklamasıyla uyumlu. Game Center Apple'ın hizmetidir, beyan gerekmez. İlerleme eşitlemesi CloudKit ile oyuncunun kendi özel iCloud veritabanında; veri geliştiriciye ulaşmaz, bu yüzden tabloya bir şey eklenmez (kullanıcı kararı, M10).
- 14 Aralık 2026: konum, cihaz kimliği, ürün etkileşimi ve reklam verisi "kimliğe bağlı" olarak düzeltildi (derleme 4'teki Google SDK gizlilik bildirimi böyle diyor). App Store Connect'te yayımlandı.
