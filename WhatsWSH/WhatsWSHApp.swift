import SwiftUI
@main struct WhatsWSHApp: App {
 @StateObject private var store = WSHStore()
 var body: some Scene { WindowGroup { ContentView().environmentObject(store).preferredColorScheme(.dark) } }
}