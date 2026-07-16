import SwiftUI

/// Jarful's identity: warm cream-white backdrop with a honey-amber jar
/// accent and a soft dusty-rose highlight, evoking a jar of kept
/// compliments on a windowsill. Distinct from every sibling app's palette.
enum JFTheme {
    static let backdrop = Color(red: 0.988, green: 0.965, blue: 0.941)  // warm cream
    static let surface = Color.white
    static let surfaceRaised = Color(red: 0.965, green: 0.929, blue: 0.878)
    static let ink = Color(red: 0.267, green: 0.192, blue: 0.145)
    static let inkFaded = Color(red: 0.267, green: 0.192, blue: 0.145).opacity(0.56)
    static let rule = Color.black.opacity(0.08)

    static let honey = Color(red: 0.867, green: 0.588, blue: 0.212)
    static let honeyBright = Color(red: 0.941, green: 0.678, blue: 0.298)
    static let rose = Color(red: 0.835, green: 0.494, blue: 0.482)
    static let roseBright = Color(red: 0.902, green: 0.588, blue: 0.573)
    static let danger = Color(red: 0.780, green: 0.298, blue: 0.271)

    static let titleFont = Font.system(.title2, design: .rounded).weight(.bold)
    static let headlineFont = Font.system(.headline, design: .rounded).weight(.semibold)
    static let displayFont = Font.system(size: 44, weight: .bold, design: .rounded).monospacedDigit()
}

struct DismissKeyboardOnTap: ViewModifier {
    func body(content: Content) -> some View {
        content.simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil, from: nil, for: nil
                )
            }
        )
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        modifier(DismissKeyboardOnTap())
    }
}

import UserNotifications

/// Real local-notification scheduling for the "Daily nudge to draw one"
/// setting — a toggle that changes no actual behavior is a known anti-pattern
/// to avoid, so this schedules/cancels a genuine repeating local notification.
enum ReminderScheduler {
    static let identifier = "jarful.dailyNudge"

    static func setEnabled(_ enabled: Bool) {
        let center = UNUserNotificationCenter.current()
        guard enabled else {
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            return
        }
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = "Jarful"
            content.body = "Your jar has kind words waiting. Draw one out."
            content.sound = .default

            var dateComponents = DateComponents()
            dateComponents.hour = 19
            dateComponents.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            center.add(request)
        }
    }
}

enum Haptics {
    static var enabled: Bool = true

    static func light() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
