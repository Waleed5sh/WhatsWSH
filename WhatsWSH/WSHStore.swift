import Foundation
import LocalAuthentication
import SwiftUI
@MainActor final class WSHStore: ObservableObject {
 @Published var hideReadReceipts = UserDefaults.standard.bool(forKey: "hideReadReceipts")
 @Published var hideLastSeen = UserDefaults.standard.bool(forKey: "hideLastSeen")
 @Published var hideOnline = UserDefaults.standard.bool(forKey: "hideOnline")
 @Published var notificationPreview = UserDefaults.standard.object(forKey: "notificationPreview") as? Bool ?? true
 @Published var isVaultUnlocked = false
 @Published var activity = ["WSH initialized"]
 func set(_ value: Bool, key: String) { UserDefaults.standard.set(value, forKey: key); activity.insert("\(key): \(value ? "ON" : "OFF")", at: 0); if activity.count > 50 { activity.removeLast() } }
 func authenticateVault() async {
  let context = LAContext(); var error: NSError?
  guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else { activity.insert("Device authentication unavailable", at: 0); return }
  do { let ok = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock your WSH private vault"); isVaultUnlocked = ok; activity.insert(ok ? "Vault unlocked" : "Vault locked", at: 0) }
  catch { activity.insert("Vault authentication failed", at: 0) }
 }
}