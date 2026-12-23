import SwiftUI
import SwiftData

@main struct KakeiboApp: App {
    @AppStorage("appTheme") private var theme: AppTheme = .system
    @AppStorage("receiptLanguage") private var receiptLanguage: ReceiptLanguage = .fromDevice
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(theme.colorScheme)
        }
        .modelContainer(for: Transaction.self)
    }
}
