<div align="center">

<img src="assets/images/app_icon.jpeg" width="96" height="96" alt="Kilit Notum Uygulama İkonu" style="border-radius: 22px;" />

# Kilit Notum

**Tek not, her an kilit ekranında.**

Telefonun kilit ve ana ekranında her an göz önünde duran tek bir notu ve yapılacaklar listesini zahmetsizce yazmak, biçimlendirmek ve yönetmek için geliştirilmiş Flutter uygulaması.

[![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.14.2-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![State Management](https://img.shields.io/badge/State-BLoC-blueviolet)](https://bloclibrary.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-2C694E)](#mimari-ve-veri-akışı)
[![Platforms](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-B84A2E)](#native-widget-kurulumu)
[![Son Sürüm](https://img.shields.io/github/v/release/ekrem-bas/Kilit-Notum?label=Son%20S%C3%BCr%C3%BCm&color=973319)](https://github.com/ekrem-bas/Kilit-Notum/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-973319)](LICENSE)

<br />

[![Android APK İndir](https://img.shields.io/badge/Android%20APK-%C4%B0ndir%20%28Son%20S%C3%BCr%C3%BCm%29-2C694E?style=for-the-badge&logo=android&logoColor=white)](https://github.com/ekrem-bas/Kilit-Notum/releases/latest/download/Kilit-Notum.apk)

[İndir](#indirme) • [Özellikler](#özellikler) • [Ekran Görüntüleri](#ekran-görüntüleri) • [Tasarım Sistemi](#tasarım-sistemi) • [Mimari](#mimari-ve-veri-akışı) • [Kurulum](#kurulum-ve-çalıştırma) • [Native Widget Kurulumu](#native-widget-kurulumu)

</div>

---

## Proje Hakkında

**Kilit Notum**, karmaşık klasör ve etiket yığınları yerine tek bir odaklı not alanına odaklanır. **Warm Paper & Terracotta** tasarım sistemiyle sıcak, kağıt hissiyatlı ve dikkat dağıtmayan bir okuma/yazma deneyimi sunar; yoğun gölgeler yerine düz tonal katmanlar ve ince kenarlıklarla sade bir araç estetiği kurar.

Uygulama içi editörde hazırladığınız zengin metinler, satır içi yuvarlak yapılacak kutucukları (`☐` / `☑`) ve yapılandırılmış To-Do listeleri `home_widget` köprüsü aracılığıyla doğrudan Android ana/kilit ekranı widget'larına (ve Xcode üzerinden etkinleştirilebilen iOS WidgetKit extension şablonuna) senkronize edilir.

---

## İndirme

Android cihazınıza doğrudan kurulum için en güncel kararlı sürüm APK dosyasını tek tıkla indirebilirsiniz:

- **[Kilit-Notum.apk — En Güncel Sürümü İndir](https://github.com/ekrem-bas/Kilit-Notum/releases/latest/download/Kilit-Notum.apk)**
- Sürüm notlarını ve önceki sürümleri görmek için: [GitHub Releases](https://github.com/ekrem-bas/Kilit-Notum/releases)

> **Not:** İndirdiğiniz `.apk` dosyasını açarken Android sizden tarayıcı veya dosya yöneticisi için *"Bilinmeyen uygulamalardan yükle"* iznini onaylamanızı isteyebilir.

---

## Özellikler

### Zengin Metin Editörü (`RichNoteTextController`)
- **Harici WYSIWYG paketi olmadan hafif özel kontrolcü**: Karakter bazlı stil span'leri (`SegmentStyle`) JSON olarak yerel depolamada saklanır.
- **Metin biçimlendirme**: Kalın, italik, altı çizili, üstü çizili ve tek dokunuşla biçimi temizleme.
- **Word tarzı seçime özel boyutlandırma**: `12px` – `24px` aralığında `2px` adımlarla hem tüm nota hem de seçili metin aralığına özel yazı boyutu verme.
- **Tema duyarlı renk & vurgu paleti**: 4 mürekkep rengi (Ana Mürekkep, Terracotta, Orman Yeşili, Okyanus Mavisi) ve 3 vurgu rengi (Amber, Nane, Gül). Açık ve koyu temaya göre otomatik kontrast uyarlaması.
- **Akıllı listeler & satır içi checkbox**:
  - Satır başında `- ` yazıldığında otomatik `• ` madde işaretine dönüşüm.
  - Dolu madde veya checkbox satırında `Enter` ile yeni satırda otomatik devam; boş liste satırında `Enter` ile önek kaldırma.
  - Metin satırlarındaki yuvarlak checkbox'lara dokunarak doğrudan tamamlama/geri alma ve araç çubuğunda aktif mod vurgusu.
- **Hizalama & meta araçlar**: Sola/ortaya hizalama, Türkçe tarih göstergesi, opsiyonel hatırlatma saati seçici (`HH:mm`, seçilmezse son kayıt saati gösterilir), tek dokunuşla notu temizleme ve klavye kapatma butonu.
- **Akıllı kaydetme**: Elle **Kaydet** butonu + geri bildirim toast'ı, yazmayı bıraktıktan `1500 ms` sonra sessiz otomatik kaydetme (`EditorConstants.autoSaveDebounce`), boş not kaydetme koruması ve **Kaydedildi** durum göstergesi.

### Widget Özelleştirme ve Canlı Önizleme
- **Canlı Kilit Ekranı Önizleme Kartı**: Ayarlar ekranında gerçek not içeriğiyle anlık güncellenen küçük önizleme ve dokununca açılan tam ekran kilit ekranı simülasyonu (`/lock-preview`).
- **Görünüm ve Şeffaflık**: Şeffaf arka plan açma/kapama ve `%10` – `%90` aralığında arka plan opaklık kaydırıcısı (varsayılan `%40`).
- **İçerik Tercihleri**: Tamamlanan maddeleri widget'ta göster/gizle ve sağ üst köşedeki saat/hatırlatma rozetini göster/gizle seçenekleri.
- **Tema Seçimi**: `Sistem`, `Açık` ve `Koyu` tema desteği (`SettingsBloc` ile anlık geçiş).

### Native Widget Entegrasyonu (`home_widget`)
- **Çift Sağlayıcılı Android Desteği**:
  - `KilitNotWidgetProvider`: Ana ekran ve kilit ekranı (`home_screen|keyguard`) için standart `Kilit Notum` widget'ı.
  - `KilitNotLockWidgetProvider`: Samsung Good Lock **LockStar** ve kilit ekranı kullanımları için not boşken kendini tamamen gizleyen `Kilit Notum (Kilit Ekranı)` widget'ı.
- **Kaydırılabilir ve Etkileşimli Android Widget**: `KilitNotWidgetService` (`RemoteViewsService`) sayesinde uzun notlar dikey kaydırılabilir; satır içi checkbox ve To-Do maddeleri uygulamayı açmadan doğrudan widget üzerinden işaretlenip uygulama açıldığında çift yönlü senkronize edilir.
- **iOS WidgetKit Şablonu**: `ios/KilitNotWidget/KilitNotWidget.swift` içinde iOS 16+ kilit ekranı (`.accessoryRectangular`) ve ana ekran (`.systemSmall`, `.systemMedium`) destekli SwiftUI şablonu.

---

## Ekran Görüntüleri

### Uygulama Ekranları (Açık & Koyu Tema)

| Ekran | Açık Tema (Warm Paper) | Koyu Tema (Dark Paper) |
| :--- | :---: | :---: |
| **Ana Ekran — Boş Hal**<br>*"Kilit ekranın şu an boş"* başlangıcı ve *"To-Do Listesiyle Başla"* kısayolu | <img src="docs/screenshots/editor-empty-light.jpg" width="250" alt="Ana Ekran Boş Hal - Açık Tema" /> | <img src="docs/screenshots/editor-empty-dark.jpg" width="250" alt="Ana Ekran Boş Hal - Koyu Tema" /> |
| **Zengin Metin Editörü**<br>Kalın/italik/altı çizili, renkli & vurgulu metinler, satır içi checkboxlar, seçime özel font boyutu ve biçimlendirme çubuğu | <img src="docs/screenshots/editor-rich-light.jpg" width="250" alt="Zengin Metin Editörü - Açık Tema" /> | <img src="docs/screenshots/editor-rich-dark.jpg" width="250" alt="Zengin Metin Editörü - Koyu Tema" /> |
| **Widget Ayarları**<br>Canlı kilit ekranı önizlemesi, şeffaflık & opaklık kaydırıcısı, içerik tercihleri ve tema seçicisi | <img src="docs/screenshots/settings-light.jpg" width="250" alt="Widget Ayarları - Açık Tema" /> | <img src="docs/screenshots/settings-dark.jpg" width="250" alt="Widget Ayarları - Koyu Tema" /> |
| **Tam Ekran Kilit Önizleme**<br>Duvar kağıdı üzerinde saat başlığı ve şeffaf/opak not kartı simülasyonu | <img src="docs/screenshots/lock-preview-light.jpg" width="250" alt="Kilit Ekranı Önizleme - Açık Tema" /> | <img src="docs/screenshots/lock-preview-dark.jpg" width="250" alt="Kilit Ekranı Önizleme - Koyu Tema" /> |

### Gerçek Android Cihaz Widget Görünümleri

| Android Widget Seçici (`Kilit Notum` & `Kilit Notum (Kilit Ekranı)`) | Gerçek Kilit Ekranı Widget'ı (Android) |
| :---: | :---: |
| <img src="docs/screenshots/android-home-widget.jpg" width="260" alt="Android Widget Seçici Önizlemeleri" /> | <img src="docs/screenshots/android-lock-widget.jpg" width="260" alt="Android Gerçek Kilit Ekranı Widget Görünümü" /> |

---

## Tasarım Sistemi

`Kilit Notum`, tüm renk, tipografi, boşluk, köşe yarıçapı ve hareket değerlerini `lib/core/theme/` altındaki merkezi tokenlardan alır.

### Renk Paleti (`AppColors`)

| Token / Kullanım | Açık Tema (Hex) | Koyu Tema (Hex) |
| :--- | :--- | :--- |
| **Surface (Kağıt Zemin)** | `#FDF9F3` | `#141310` |
| **Primary (Terracotta Vurgu)** | `#973319` | `#FFB4A2` |
| **Mürekkep — Varsayılan** | `#1C1C18` | `#E6E2DC` |
| **Mürekkep — Terracotta** | `#B84A2E` | `#FFB4A2` |
| **Mürekkep — Orman Yeşili** | `#2C694E` | `#95D4B3` |
| **Mürekkep — Okyanus Mavisi** | `#005E6E` | `#7CD3EA` |
| **Vurgu — Amber / Nane / Gül** | `#FDE68A` / `#D1FAE5` / `#FFE4E6` | `#5A4A1C` / `#174534` / `#5C2830` |

### Tipografi (`AppTypography`)
- **Başlık & Display**: `Outfit` (`displayLarge`, `headlineLarge`, `headlineMedium`, `titleMedium`, `displayMobile`)
- **Gövde & Etiketler**: `Work Sans` (`bodyLarge`, `bodyMedium`, `labelLarge`, `labelSmall`)
- **Sayısal Rozetler (`mono-sm`)**: `Fira Code` (saat etiketi ve `12px`–`24px` yazı boyutu rozeti)

---

## Mimari ve Veri Akışı

Proje **Feature-Based Clean Architecture** yaklaşımıyla katmanlara ayrılmıştır (`data` → `domain` → `presentation`), bağımlılıklar `get_it` + `injectable` ile yönetilir ve yönlendirme `go_router` üzerinden yapılır.

```mermaid
flowchart TB
    subgraph Presentation["Presentation Layer (BLoC & UI)"]
        Pages["SplashPage / NoteEditorPage / WidgetSettingsPage / LockScreenPreviewPage"]
        Blocs["NoteBloc & SettingsBloc"]
        Controller["RichNoteTextController"]
    end

    subgraph Domain["Domain Layer"]
        UseCases["GetNote / SaveNote / ClearNote / GetSettings / SaveSettings"]
        Entities["NoteEntity / StyledSegmentEntity / TodoItemEntity / WidgetSettingsEntity"]
    end

    subgraph Data["Data & Sync Layer"]
        Repos["NoteRepositoryImpl & SettingsRepositoryImpl"]
        LocalDS["SharedPreferences (JSON Storage)"]
        SyncService["LockWidgetSyncService -> HomeWidgetSyncService"]
    end

    subgraph Native["Native Widgets"]
        AndroidWidget["Android: KilitNotWidgetProvider, KilitNotLockWidgetProvider & RemoteViewsService"]
        IOSWidget["iOS: KilitNotWidget (WidgetKit SwiftUI)"]
    end

    Pages --> Blocs
    Pages --> Controller
    Blocs --> UseCases
    UseCases --> Entities
    UseCases --> Repos
    Repos --> LocalDS
    Blocs --> SyncService
    SyncService -->|"home_widget JSON payload"| AndroidWidget
    SyncService -->|"App Group UserDefaults"| IOSWidget
    AndroidWidget -->|"Checkbox toggle (widgetDirtyKey)"| SyncService
```

---

## Teknoloji Yığını

| Alan | Paket / Teknoloji | Amaç |
| :--- | :--- | :--- |
| **Framework & UI** | `flutter`, `material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8` | Material 3 arayüz ve bileşen altyapısı |
| **Durum Yönetimi** | `flutter_bloc: ^9.1.3`, `equatable: ^3.0.0` | Reaktif not ve ayar/tema yönetimi |
| **Bağımlılık Enjeksiyonu** | `get_it: ^9.3.0`, `injectable: ^3.0.0`, `injectable_generator: ^3.1.4` | Servis, repository ve BLoC kayıtları |
| **Navigasyon** | `go_router: ^18.2.0` | `/splash`, `/`, `/widget-settings`, `/lock-preview` rotaları |
| **Yerel Depolama & Widget** | `shared_preferences: ^2.5.6`, `home_widget: ^0.10.0` | JSON kalıcılığı ve native widget senkronizasyonu |
| **Tipografi & Tarih** | `google_fonts: ^9.0.0`, `intl: ^0.20.3` | `Outfit`/`Work Sans`/`Fira Code` ve Türkçe tarih biçimlendirme |
| **Test & Kalite** | `bloc_test: ^10.0.2`, `mocktail: ^1.0.5`, `flutter_lints: ^6.0.0` | Birim, BLoC ve widget testleri |
| **Varlık Üretimi** | `flutter_launcher_icons: ^0.14.4`, `build_runner: ^2.16.2` | Android/iOS launcher ikonları ve DI kod üretimi |

---

## Klasör Yapısı

```text
kilit_notum/
├── lib/
│   ├── app.dart                         # Kök uygulama, MultiBlocProvider & tema yönetimi
│   ├── main.dart                        # Uygulama giriş noktası ve DI başlatma
│   ├── core/
│   │   ├── constants/                   # AppStrings, EditorConstants, StorageKeys
│   │   ├── di/                          # get_it + injectable yapılandırması
│   │   ├── router/                      # GoRouter tanımları (AppRoutes, AppRouter)
│   │   ├── services/                    # LockWidgetSyncService & HomeWidgetSyncService
│   │   ├── theme/                       # AppColors, AppTypography, AppSpacing, AppTheme
│   │   ├── utils/                       # TurkishDateFormatter
│   │   └── widgets/                     # Ortak atomik UI bileşenleri
│   └── features/
│       ├── splash/                      # Splash ekranı
│       ├── note/                        # Data, Domain, RichNoteTextController, NoteBloc & Editör UI
│       ├── settings/                    # Data, Domain, SettingsBloc & Widget Ayarları UI
│       └── lock_preview/                # Tam ekran canlı kilit ekranı önizlemesi
├── android/app/src/main/
│   ├── kotlin/com/ekrembas/KilitNotum/  # KilitNotWidgetProvider, LockProvider, Service & Helper
│   └── res/                             # Widget XML layout, preview, drawables & keyguard tanımları
├── ios/KilitNotWidget/                  # KilitNotWidget.swift şablonu ve Xcode kurulum rehberi
├── docs/screenshots/                    # README ekran görüntüleri
├── test/                                # Core, Note, Settings, Splash ve LockPreview testleri
├── PROJECT_ROADMAP.md                   # Faz bazlı geliştirme yol haritası
└── DEVELOPMENT_LOG.md                   # Tamamlanan faz ve iyileştirme kayıtları
```

---

## Kurulum ve Çalıştırma

### Ön Gereksinimler
- Flutter SDK (`Dart ^3.14.2` destekli)
- Android Studio / Android SDK (Android derlemeleri için)
- Xcode (macOS üzerinde iOS derlemesi ve Widget Extension için)

### Adımlar

1. **Depoyu klonlayın ve proje dizinine geçin:**
   ```bash
   git clone https://github.com/ekrem-bas/Kilit-Notum.git
   cd Kilit-Notum
   ```

2. **Paketleri yükleyin:**
   ```bash
   flutter pub get
   ```

3. **Kod üretimini çalıştırın (`injectable`):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Uygulamayı çalıştırın:**
   ```bash
   flutter run
   ```

5. **Statik analiz ve testleri doğrulayın:**
   ```bash
   flutter analyze
   flutter test
   ```

---

## Native Widget Kurulumu

### Android
Android native widget bileşenleri doğrudan projeye entegredir (`com.ekrembas.KilitNotum`):
- **Ana Ekran**: Cihazın widget seçicisinden **Kilit Notum** (`4x2`, dikey yeniden boyutlandırılabilir) widget'ını ekleyin.
- **Kilit Ekranı (Ör. Samsung Good Lock — LockStar)**: Kilit ekranında boşken görünmez kalması için **Kilit Notum (Kilit Ekranı)** (`KilitNotLockWidgetProvider`) widget'ını seçebilirsiniz.
- Not satırlarındaki checkbox'lar doğrudan widget üzerinden işaretlenebilir; değişiklikler uygulamayı bir sonraki açışınızda otomatik olarak içe aktarılır.

### iOS (WidgetKit)
iOS Widget Extension hedefi Apple Developer Signing ve App Group capability gerektirdiği için Xcode üzerinden etkinleştirilir (ayrıntılı rehber: [ios/KilitNotWidget/README.md](ios/KilitNotWidget/README.md)):
1. `ios/Runner.xcworkspace` dosyasını Xcode'da açın.
2. **File → New → Target → Widget Extension** seçin ve ürün adına `KilitNotWidget` yazın.
3. Hem **Runner** hem de **KilitNotWidget** hedeflerinde **Signing & Capabilities → + Capability → App Groups** ekleyip `group.com.ekrembas.KilitNotum` grubunu işaretleyin.
4. Oluşturulan `KilitNotWidget.swift` içeriğini [ios/KilitNotWidget/KilitNotWidget.swift](ios/KilitNotWidget/KilitNotWidget.swift) ile değiştirin.

---

## Lisans

Bu proje [MIT Lisansı](LICENSE) altında lisanslanmıştır.
