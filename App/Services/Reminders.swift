import Foundation
import UserNotifications
import FlekaCore

/// One local reminder a day at your chosen time, for the next week. Today's is skipped once you've practised,
/// so it never nags after a lesson. Nothing leaves the phone.
@MainActor
enum Reminders {
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func reschedule(progress: CourseProgress, nextTown: String?) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: (0..<8).map { "fleka.reminder.\($0)" })
        guard Settings.flag(Settings.remindersOn, default: false) else { return }
        let calendar = Calendar.current
        let now = Date()
        let minutes = Settings.reminderTime
        let streak = progress.currentStreak(now: now)
        let practised = progress.practisedToday(now: now)
        for offset in 0..<7 {
            if offset == 0 && practised { continue }
            guard let day = calendar.date(byAdding: .day, value: offset, to: now) else { continue }
            var parts = calendar.dateComponents([.year, .month, .day], from: day)
            parts.hour = minutes / 60
            parts.minute = minutes % 60
            guard let fire = calendar.date(from: parts), fire > now else { continue }
            let content = UNMutableNotificationContent()
            let message = text(variant: offset, streak: offset == (practised ? 1 : 0) ? streak : 0, town: nextTown)
            content.title = message.title
            content.body = message.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            center.add(UNNotificationRequest(identifier: "fleka.reminder.\(offset)", content: content, trigger: trigger))
        }
    }

    private static func text(variant: Int, streak: Int, town: String?) -> (title: String, body: String) {
        if streak >= 2 {
            return ("Vrijeme je za hrvatski!", "Keep your \(streak)-day streak going with one short lesson.")
        }
        switch variant % 3 {
        case 0: return ("Idemo!", town.map { "Your next stop is \($0). Five minutes gets you closer." } ?? "Five minutes of Croatian today?")
        case 1: return ("Fleka is waiting at the harbour", "A quick lesson keeps the grammar fresh.")
        default: return ("Malo hrvatskog?", "One lesson, then you're done for the day.")
        }
    }
}
