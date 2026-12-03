import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: WSHStore

    var body: some View {
        TabView {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Whats WSH").font(.largeTitle.bold())
                        Text("Privacy companion • Native iOS app").foregroundStyle(.secondary)
                        GroupBox("Important limitation") {
                            Text("WSH is a standalone iPhone app. iOS does not allow it to change WhatsApp read receipts, online status, or last seen. These controls are not connected to WhatsApp.")
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        GroupBox("Available features") {
                            Label("Local app preferences", systemImage: "slider.horizontal.3")
                            Label("Face ID / passcode vault unlock", systemImage: "faceid")
                            Label("AES-GCM encrypted private note", systemImage: "lock.shield")
                            Label("Local activity log", systemImage: "clock")
                        }
                    }.padding()
                }
                .safeAreaPadding(.bottom, 96)
                .navigationTitle("Overview")
            }.tabItem { Label("Home", systemImage: "square.grid.2x2") }

            NavigationStack {
                Form {
                    Section("Local app preferences") {
                        Toggle("Hide read-receipt reminders", isOn: Binding(get: { store.hideReadReceipts }, set: { store.hideReadReceipts = $0; store.set($0, key: "hideReadReceipts") }))
                        Toggle("Hide last-seen reminders", isOn: Binding(get: { store.hideLastSeen }, set: { store.hideLastSeen = $0; store.set($0, key: "hideLastSeen") }))
                        Toggle("Hide online reminders", isOn: Binding(get: { store.hideOnline }, set: { store.hideOnline = $0; store.set($0, key: "hideOnline") }))
                        Toggle("Show notification preview in WSH", isOn: Binding(get: { store.notificationPreview }, set: { store.notificationPreview = $0; store.set($0, key: "notificationPreview") }))
                    }
                    Section {
                        Text("These switches affect WSH only. They do not modify WhatsApp.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }.navigationTitle("Privacy")
            }.tabItem { Label("Privacy", systemImage: "hand.raised") }

            NavigationStack {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: store.isVaultUnlocked ? "lock.open.fill" : "lock.fill")
                            .font(.system(size: 36)).foregroundStyle(.mint)
                        Text(store.isVaultUnlocked ? "Vault unlocked" : "Vault locked")
                            .font(.title2.bold())
                    }
                    Text(store.vaultStatus).font(.footnote).foregroundStyle(.secondary)
                    if store.isVaultUnlocked {
                        Text("Private note").font(.headline)
                        TextEditor(text: $store.vaultText)
                            .frame(minHeight: 220)
                            .padding(6)
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                        Button("Save encrypted note") { store.saveVaultNote() }
                            .buttonStyle(.borderedProminent)
                        Button("Lock vault") { store.lockVault() }
                            .buttonStyle(.bordered)
                    } else {
                        Text("Your note is encrypted with AES-GCM. The encryption key is kept in this device's Keychain.")
                            .foregroundStyle(.secondary)
                        Button("Unlock with Face ID / Passcode") {
                            Task { await store.authenticateVault() }
                        }.buttonStyle(.borderedProminent)
                    }
                    Spacer()
                }.padding().navigationTitle("Private Vault")
            }.tabItem { Label("Vault", systemImage: "lock.shield") }

            NavigationStack {
                List {
                    ForEach(Array(store.activity.enumerated()), id: \.offset) { item in
                        Label(item.element, systemImage: "checkmark.circle")
                    }
                }.navigationTitle("Activity")
            }.tabItem { Label("Activity", systemImage: "clock.arrow.circlepath") }
        }
        .tint(.mint)
        .preferredColorScheme(.dark)
    }
}
