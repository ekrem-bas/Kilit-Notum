# Kilit Notum iOS WidgetKit Kurulum Rehberi

iOS Widget Extension hedefi Apple Developer Signing ve App Group capability gerektirdiği için Xcode üzerinden 4 adımda etkinleştirilir:

1. `ios/Runner.xcworkspace` dosyasını Xcode'da açın.
2. **File → New → Target → Widget Extension** seçin, ürün adına `KilitNotWidget` yazın ve oluşturun.
3. Hem **Runner** hem de **KilitNotWidget** hedeflerinde **Signing & Capabilities → + Capability → App Groups** ekleyip `group.com.ekrembas.KilitNotum` grubunu işaretleyin.
4. Xcode'un oluşturduğu `KilitNotWidget.swift` dosyasının içeriğini bu klasördeki `KilitNotWidget.swift` ile değiştirin.

Ardından iOS 16+ kilit ekranında (`.accessoryRectangular`) ve ana ekranda (`.systemSmall`, `.systemMedium`) Kilit Notum widget'ı kullanılabilir.
