import Foundation
import UserNotifications

enum ReminderService {
    static func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func scheduleSubscriptionReminder(for item: SubscriptionItem) {
        let center = UNUserNotificationCenter.current()
        let dayBefore = item.billingDay > 1 ? item.billingDay - 1 : 28

        let content = UNMutableNotificationContent()
        content.title = "Pengingat Tagihan Frax: \(item.name)"
        content.body = "Besok (tgl \(item.billingDay)) jatuh tempo \(formatIDR(item.amount)). Pastikan saldo mencukupi."
        content.sound = .default

        var comps = DateComponents()
        comps.day = dayBefore
        comps.hour = 9
        comps.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: "frax_sub_\(item.id.uuidString)", content: content, trigger: trigger)
        center.add(req)
    }

    static func removeReminder(for itemId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["frax_sub_\(itemId.uuidString)"])
    }
}
