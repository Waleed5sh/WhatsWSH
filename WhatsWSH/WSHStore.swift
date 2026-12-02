import CryptoKit
import Foundation
import LocalAuthentication
import Security
import SwiftUI

@MainActor
final class WSHStore: ObservableObject {
    @Published var hideReadReceipts = UserDefaults.standard.bool(forKey: "hideReadReceipts")
    @Published var hideLastSeen = UserDefaults.standard.bool(forKey: "hideLastSeen")
    @Published var hideOnline = UserDefaults.standard.bool(forKey: "hideOnline")
    @Published var notificationPreview = UserDefaults.standard.object(forKey: "notificationPreview") as? Bool ?? true
    @Published var isVaultUnlocked = false
    @Published var vaultText = ""
    @Published var vaultStatus = "Your note is stored encrypted on this iPhone."
    @Published var activity = ["WSH initialized"]

    func set(_ value: Bool, key: String) {
        UserDefaults.standard.set(value, forKey: key)
        record("\(key): \(value ? "ON" : "OFF")")
    }

    func authenticateVault() async {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            vaultStatus = "Device authentication is unavailable."
            record("Device authentication unavailable")
            return
        }
        do {
            let ok = try await context.evaluatePolicy(.deviceOwnerAuthentication,
                localizedReason: "Unlock your WSH encrypted private note")
            guard ok else { return }
            do {
                vaultText = try loadEncryptedNote()
                isVaultUnlocked = true
                vaultStatus = "Unlocked. Changes are encrypted when you save."
                record("Encrypted vault unlocked")
            } catch {
                vaultStatus = "Could not open encrypted vault: \(error.localizedDescription)"
                record("Vault decryption failed")
            }
        } catch {
            vaultStatus = "Authentication failed or was cancelled."
            record("Vault authentication failed")
        }
    }

    func saveVaultNote() {
        guard isVaultUnlocked else {
            vaultStatus = "Unlock the vault before saving."
            return
        }
        do {
            try storeEncryptedNote(vaultText)
            vaultStatus = "Saved securely on this iPhone."
            record("Encrypted private note saved")
        } catch {
            vaultStatus = "Save failed: \(error.localizedDescription)"
            record("Encrypted vault save failed")
        }
    }

    func lockVault() {
        vaultText = ""
        isVaultUnlocked = false
        vaultStatus = "Vault locked."
        record("Vault locked")
    }

    private func record(_ message: String) {
        activity.insert(message, at: 0)
        if activity.count > 50 { activity.removeLast() }
    }

    private func vaultFileURL() throws -> URL {
        let directory = try FileManager.default.url(for: .applicationSupportDirectory,
            in: .userDomainMask, appropriateFor: nil, create: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appendingPathComponent("private-note.aesgcm")
    }

    private func encryptionKey() throws -> SymmetricKey {
        let account = "com.whatswsh.vault.encryption-key"
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.whatswsh.vault",
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecSuccess, let data = result as? Data {
            return SymmetricKey(data: data)
        }
        guard status == errSecItemNotFound else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }

        let keyData = Data((0..<32).map { _ in UInt8.random(in: 0...255) })
        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.whatswsh.vault",
            kSecAttrAccount as String: account,
            kSecValueData as String: keyData,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
        guard addStatus == errSecSuccess || addStatus == errSecDuplicateItem else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(addStatus))
        }
        if addStatus == errSecDuplicateItem { return try encryptionKey() }
        return SymmetricKey(data: keyData)
    }

    private func loadEncryptedNote() throws -> String {
        let url = try vaultFileURL()
        guard FileManager.default.fileExists(atPath: url.path) else { return "" }
        let encryptedData = try Data(contentsOf: url)
        let sealedBox = try AES.GCM.SealedBox(combined: encryptedData)
        let clearData = try AES.GCM.open(sealedBox, using: encryptionKey())
        return String(data: clearData, encoding: .utf8) ?? ""
    }

    private func storeEncryptedNote(_ note: String) throws {
        let clearData = Data(note.utf8)
        let sealedBox = try AES.GCM.seal(clearData, using: encryptionKey())
        guard let encryptedData = sealedBox.combined else {
            throw NSError(domain: "WhatsWSH.Vault", code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Could not encode encrypted data."])
        }
        try encryptedData.write(to: vaultFileURL(), options: [.atomic, .completeFileProtection])
    }
}
