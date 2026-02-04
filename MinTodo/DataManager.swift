import Foundation
import FirebaseFirestore
import SwiftUI

class DataManager: ObservableObject {
    @Published var tasks: [TodoItem] = []
    @Published var categories: [Category] = []
    private var userId: String
    private let db = Firestore.firestore()
    
    private var listener: ListenerRegistration?

    var tasksThisWeek: [TodoItem] {
        let calendar = Calendar.current
        let today = Date()
        guard let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start else { return [] }
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek)!
        return tasks.filter { $0.date >= startOfWeek && $0.date < endOfWeek }
    }
    
    var tasksDoneCount: Int { tasksThisWeek.filter { $0.isCompleted }.count }
    var tasksLeftCount: Int { tasksThisWeek.filter { !$0.isCompleted }.count }
    var completionRate: Double { let t = tasksThisWeek.count; return t == 0 ? 0 : Double(tasksDoneCount)/Double(t) }

    func taskPriorityColor(on date: Date) -> Color? {
        let tasksOnDate = tasks.filter { task in
            let isSameDay = Calendar.current.isDate(task.date, inSameDayAs: date)

            var isRepeating = false
            if task.repeatOption != .never && Calendar.current.startOfDay(for: date) >= Calendar.current.startOfDay(for: task.date) {
                if let end = task.repeatEndDate, Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: end) {
                    isRepeating = false
                } else {
                    if task.repeatOption == .daily { isRepeating = true }
                    else if task.repeatOption == .weekly {
                        isRepeating = Calendar.current.component(.weekday, from: task.date) == Calendar.current.component(.weekday, from: date)
                    }
                }
            }
            return (isSameDay || isRepeating) && !task.isCompleted
        }
        
        if tasksOnDate.isEmpty { return nil }

        let maxPriorityValue = tasksOnDate.map { $0.priority.rawValue }.max() ?? 1
        return TaskPriority(rawValue: maxPriorityValue)?.color
    }
    
    init(userId: String) {
        self.userId = userId
        self.categories = Category.defaults
        fetchTasks(); fetchCategories()
    }
    deinit { listener?.remove() }
    
    func fetchTasks() {
        listener = db.collection("users").document(userId).collection("tasks").addSnapshotListener { qs, _ in
            self.tasks = qs?.documents.compactMap { try? $0.data(as: TodoItem.self) } ?? []
            self.tasks.sort { $0.date < $1.date }
        }
    }
    
    func fetchCategories() {
        db.collection("users").document(userId).collection("categories").getDocuments { qs, _ in
            let custom = qs?.documents.compactMap { try? $0.data(as: Category.self) } ?? []
            let all = Category.defaults + custom
            self.categories = all.reduce(into: [Category]()) { (res, cat) in
                if !res.contains(where: { $0.id == cat.id }) { res.append(cat) }
            }
        }
    }
    
    func addTask(_ task: TodoItem) {
        var t = task; t.userId = userId
        NotificationManager.shared.schedule(task: t)
        try? db.collection("users").document(userId).collection("tasks").document(t.id).setData(from: t)
    }
    
    func updateTask(_ task: TodoItem) {
        NotificationManager.shared.schedule(task: task)
        try? db.collection("users").document(userId).collection("tasks").document(task.id).setData(from: task)
    }
    
    func toggleComplete(_ task: TodoItem) {
        let newVal = !task.isCompleted
        if newVal { NotificationManager.shared.cancel(task: task) }
        else { NotificationManager.shared.schedule(task: task) }
        db.collection("users").document(userId).collection("tasks").document(task.id).updateData(["isCompleted": newVal])
        
        if newVal && task.repeatOption != .never {
            var nextDate = Date()
            if task.repeatOption == .daily { nextDate = Calendar.current.date(byAdding: .day, value: 1, to: task.date) ?? Date() }
            else if task.repeatOption == .weekly { nextDate = Calendar.current.date(byAdding: .day, value: 7, to: task.date) ?? Date() }
            
            if task.repeatEndDate == nil || nextDate <= task.repeatEndDate! {
                let alreadyExists = tasks.contains { $0.title == task.title && Calendar.current.isDate($0.date, inSameDayAs: nextDate) }
                if !alreadyExists {
                    let new = TodoItem(title: task.title, note: task.note, date: nextDate, category: task.category, priority: task.priority, repeatOption: task.repeatOption, repeatEndDate: task.repeatEndDate, userId: userId)
                    addTask(new)
                }
            }
        } else {
            if task.repeatOption != .never {
                var nextDate = Date()
                if task.repeatOption == .daily { nextDate = Calendar.current.date(byAdding: .day, value: 1, to: task.date) ?? Date() }
                else if task.repeatOption == .weekly { nextDate = Calendar.current.date(byAdding: .day, value: 7, to: task.date) ?? Date() }
                if let futureTask = tasks.first(where: { $0.title == task.title && Calendar.current.isDate($0.date, inSameDayAs: nextDate) && !$0.isCompleted }) {
                    deleteTask(id: futureTask.id)
                }
            }
        }
    }
    
    func deleteTask(id: String) {
        if let t = tasks.first(where: {$0.id == id}) { NotificationManager.shared.cancel(task: t) }
        db.collection("users").document(userId).collection("tasks").document(id).delete()
    }
    
    func deleteCategory(id: String) {
        if let idx = categories.firstIndex(where: {$0.id == id}) { categories.remove(at: idx) }
        db.collection("users").document(userId).collection("categories").document(id).delete()
    }
    
    func addCategory(_ cat: Category) {
        try? db.collection("users").document(userId).collection("categories").document(cat.id).setData(from: cat)
        if !categories.contains(where: { $0.id == cat.id }) { categories.append(cat) }
    }
    
    func updateCategory(_ cat: Category) {
        if let idx = categories.firstIndex(where: { $0.id == cat.id }) { categories[idx] = cat }
        try? db.collection("users").document(userId).collection("categories").document(cat.id).setData(from: cat)
    }
}
