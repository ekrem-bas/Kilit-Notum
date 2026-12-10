/// Uygulama genelinde kullanılan tüm sabit Türkçe arayüz metinleri ve asset yolları.
abstract final class AppStrings {
  // Assetler
  static const String appIconAsset = 'assets/images/app_icon.jpeg';

  // Marka ve Splash
  static const String appName = 'Kilit Notum';
  static const String splashTagline = 'Tek not, her an kilit ekranında.';
  static const String splashReadyBadge = "Kilit ekranı widget'ı hazır";

  // Not Editörü / AppBar
  static const String save = 'Kaydet';
  static const String saved = 'Kaydedildi';
  static const String statusEmpty = 'Henüz not eklenmedi';
  static const String statusLive = 'Kilit ekranında yayında';
  static const String statusJustUpdated = 'Az önce güncellendi';
  static const String saveToastMessage = "Kilit ekranı widget'ına kaydedildi";
  static const String titleHint = 'Başlık ekle...';
  static const String bodyHint =
      'Kilit ekranında görmek istediğin notu buraya yazmaya başla.';
  static const String emptyStateTitle = 'Kilit ekranın şu an boş';
  static const String emptyStateDescription =
      'Tek bir not yaz veya yapılacaklar listesi oluştur; kaydettiğinde doğrudan kilit ekranında görünsün.';
  static const String startWithTodo = 'To-Do Listesiyle Başla';
  static const String newTodoPlaceholder = 'Yeni yapılacak madde';
  static const String addReminderTime = 'Saat ekle';
  static const String clearNote = 'Notu temizle';
  static const String todoListSemantics = 'Yapılacaklar Listesi';

  // Araç Çubuğu ve İkon İpuçları
  static const String decreaseFont = 'Metni küçült';
  static const String increaseFont = 'Metni büyüt';
  static const String bold = 'Kalın';
  static const String italic = 'İtalik';
  static const String underline = 'Altı çizili';
  static const String strikethrough = 'Üstü çizili';
  static const String addTodo = 'To-do kutusu ekle';
  static const String bulletList = 'Madde işareti';
  static const String alignLeft = 'Sola hizala';
  static const String alignCenter = 'Ortala';
  static const String clearFormat = 'Biçimi temizle';
  static const String lockPreviewTooltip = 'Kilit ekranı önizlemesi';
  static const String widgetSettingsTooltip = 'Widget ayarları';
  static const String backTooltip = 'Geri dön';
  static const String dismissKeyboard = 'Klavyeyi kapat';

  // Widget Ayarları
  static const String widgetSettingsTitle = 'Widget Ayarları';
  static const String apply = 'Uygula';
  static const String livePreviewLabel = 'Canlı Kilit Ekranı Önizlemesi';
  static const String appearanceSectionTitle = 'Görünüm ve Şeffaflık';
  static const String transparentBackgroundTitle = 'Şeffaf Arka Plan';
  static const String transparentBackgroundSubtitle =
      'Widget kilit ekranı duvar kağıdıyla bütünleşir';
  static const String backgroundOpacityLabel = 'Arka Plan Opaklığı';
  static const String frostedGlassTitle = 'Buzlu Cam Efekti';
  static const String frostedGlassSubtitle =
      'Arka planı hafifçe bulanıklaştırır';
  static const String frostedGlassDisabledTooltip =
      'Buzlu cam efekti yalnızca şeffaf arka plan etkinleştirildiğinde kullanılabilir';
  static const String contentPreferencesTitle = 'İçerik Tercihleri';
  static const String showCompletedTodosTitle = 'Tamamlanan Maddeleri Göster';
  static const String showCompletedTodosSubtitle =
      "İşaretlenen to-do satırlarını widget'ta tut";
  static const String showTimeBadgeTitle = 'Saat / Hatırlatma Etiketi';
  static const String showTimeBadgeSubtitle =
      'Sağ üst köşede saat bilgisini göster';
  static const String themeSectionTitle = 'Uygulama Teması';
  static const String themeSystem = 'Sistem';
  static const String themeLight = 'Açık';
  static const String themeDark = 'Koyu';

  // Kilit Ekranı Önizleme
  static const String transparentOn = 'Şeffaf Arka Plan: Açık';
  static const String transparentOff = 'Şeffaf Arka Plan: Kapalı';
  static const String lockPreviewTitle = 'Kilit Ekranı Önizleme';
}
