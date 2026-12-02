import SwiftUI
struct ContentView: View {
 @EnvironmentObject private var store: WSHStore
 var body: some View {
  TabView {
   NavigationStack { ScrollView { VStack(alignment: .leading, spacing: 18) {
    Text("Whats WSH").font(.largeTitle.bold()); Text("Privacy companion • Native iOS starter").foregroundStyle(.secondary)
    GroupBox("Important limitation") { Text("WSH is a standalone iPhone app. iOS does not allow it to change WhatsApp read receipts, online status, or last seen. These controls are not connected to WhatsApp.").frame(maxWidth: .infinity, alignment: .leading) }
    GroupBox("Current build") { Label("Local preferences", systemImage: "slider.horizontal.3"); Label("Face ID / passcode authentication flow", systemImage: "faceid"); Label("Local activity log", systemImage: "clock") }
   }.padding() }.navigationTitle("Overview") }.tabItem { Label("Home", systemImage: "square.grid.2x2") }
   NavigationStack { Form { Section("Local app preferences") {
    Toggle("Hide read-receipt reminders", isOn: Binding(get: { store.hideReadReceipts }, set: { store.hideReadReceipts = $0; store.set($0, key: "hideReadReceipts") }))
    Toggle("Hide last-seen reminders", isOn: Binding(get: { store.hideLastSeen }, set: { store.hideLastSeen = $0; store.set($0, key: "hideLastSeen") }))
    Toggle("Hide online reminders", isOn: Binding(get: { store.hideOnline }, set: { store.hideOnline = $0; store.set($0, key: "hideOnline") }))
    Toggle("Show notification preview in WSH", isOn: Binding(get: { store.notificationPreview }, set: { store.notificationPreview = $0; store.set($0, key: "notificationPreview") }))
   }; Section { Text("These switches affect WSH only. They do not modify WhatsApp.").font(.footnote).foregroundStyle(.secondary) } }.navigationTitle("Privacy") }.tabItem { Label("Privacy", systemImage: "hand.raised") }
   NavigationStack { VStack(spacing: 18) { Image(systemName: store.isVaultUnlocked ? "lock.open.fill" : "lock.fill").font(.system(size: 48)).foregroundStyle(.mint); Text(store.isVaultUnlocked ? "Vault session unlocked" : "Vault is locked").font(.title2.bold()); Text("Authentication prototype only. Encrypted file storage is not implemented yet.").multilineTextAlignment(.center).foregroundStyle(.secondary); Button(store.isVaultUnlocked ? "Lock vault" : "Unlock with Face ID / Passcode") { if store.isVaultUnlocked { store.isVaultUnlocked = false } else { Task { await store.authenticateVault() } } }.buttonStyle(.borderedProminent) }.padding().navigationTitle("Private Vault") }.tabItem { Label("Vault", systemImage: "lock.shield") }
   NavigationStack { List(store.activity, id: \.self) { Label($0, systemImage: "checkmark.circle") }.navigationTitle("Activity") }.tabItem { Label("Activity", systemImage: "clock.arrow.circlepath") }
  }.tint(.mint).preferredColorScheme(.dark)
 }
}