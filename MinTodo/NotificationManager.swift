import UserNotifications
import UIKit

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Đã cấp quyền thông báo")
            } else {
                print("Chưa cấp quyền thông báo")
            }
        }
    }
    
    func sendFocusWarning() {
        let content = UNMutableNotificationContent()
        content.title = "Cảnh báo tập trung!"
        content.body = "Bạn đang trong phiên Pomodoro. Đừng bỏ cuộc, hãy quay lại làm việc ngay!"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        let request = UNNotificationRequest(identifier: "FocusWarning", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func schedule(task: TodoItem) {
        cancel(task: task)
        guard !task.isCompleted, task.date > Date() else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "MinTodo: Đến giờ làm việc!"
        content.body = task.title
        content.sound = .default
        
        let comp = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: task.date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comp, repeats: false)
        let request = UNNotificationRequest(identifier: task.id, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) {
            error in
            if let e = error { print("Lỗi đặt thông báo: \(e)")
            }
        }
    }
    
    func cancel(task: TodoItem) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [task.id])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .list])
    }
}
	
