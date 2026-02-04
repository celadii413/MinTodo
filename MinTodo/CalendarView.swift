import SwiftUI

struct CalendarView: View {
    @ObservedObject var manager: DataManager;
    @EnvironmentObject var theme: ThemeManager
    @State var date = Date();
    @State var mode = 0
    @State private var taskToEdit: TodoItem?
    
    var tasks: [TodoItem] {
        manager.tasks.filter { task in
            let isSameDay = Calendar.current.isDate(task.date, inSameDayAs: date)
            var isRepeating = false
            if task.repeatOption != .never && Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: task.date) {
                if let endDate = task.repeatEndDate, Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: endDate) {
                    isRepeating = false
                } else {
                    if task.repeatOption == .daily { isRepeating = true }
                    else if task.repeatOption == .weekly {
                        let weekdayTask = Calendar.current.component(.weekday, from: task.date)
                        let weekdayCal = Calendar.current.component(.weekday, from: date)
                        isRepeating = (weekdayTask == weekdayCal)
                    }
                }
            }
            if isRepeating {
                let hasRealTask = manager.tasks.contains { $0.title == task.title && Calendar.current.isDate($0.date, inSameDayAs: date) }
                if hasRealTask { return false }
            }
            let show = isSameDay || isRepeating
            if mode == 0 { return show && !task.isCompleted }
            else { return show && task.isCompleted && isSameDay }
        }
    }
    
    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            VStack {
                Text("Lịch")
                    .font(.headline)
                    .foregroundColor(theme.text)
                    .padding()
                VStack {
                    HStack {
                        Text(date.formatted(.dateTime.month(.wide).year())).font(.title3).bold().foregroundColor(.white)
                        Spacer()
                        HStack(spacing: 20) {
                            Button(action: { date = Calendar.current.date(byAdding: .month, value: -1, to: date)! }) { Image(systemName: "chevron.left").foregroundColor(.blue) }
                            Button(action: { date = Calendar.current.date(byAdding: .month, value: 1, to: date)! }) { Image(systemName: "chevron.right").foregroundColor(.blue) }
                        }
                    }.padding(.horizontal)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 15) {
                        ForEach(["CN","T2","T3","T4","T5","T6","T7"], id: \.self) { d in Text(d).font(.caption).foregroundColor(.gray) }
                        
                        let days = daysInMonth(date)
                        ForEach(days, id: \.self) { d in
                            if let dayDate = d {
                                VStack(spacing: 4) {
                                    Text("\(Calendar.current.component(.day, from: dayDate))")
                                        .font(.body)
                                        .foregroundColor(.white)
                                        .frame(width: 30, height: 30)
                                        .background(Calendar.current.isDate(dayDate, inSameDayAs: date) ? theme.accent : Color.clear)
                                        .clipShape(Circle())
                                    
                                    if let priorityColor = manager.taskPriorityColor(on: dayDate) {
                                        Circle().fill(priorityColor).frame(width: 5, height: 5)
                                    } else {
                                        Circle().fill(Color.clear).frame(width: 5, height: 5)
                                    }
                                }
                                .onTapGesture { date = dayDate }
                            } else { Text("") }
                        }
                    }
                }
                .padding().background(Color(hex: "363636")).cornerRadius(12).padding(.horizontal)
                
                HStack(spacing: 15) {
                    Button(action: { mode = 0 }) {
                        Text("Chưa xong")
                        .frame(maxWidth:.infinity)
                        .padding(10)
                        .background(mode == 0 ? theme.accent : Color(hex: "363636"))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    Button(action: { mode = 1 }) {
                        Text("Đã xong")
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(mode == 1 ? theme.accent : Color(hex: "363636"))
                        .foregroundColor(.white)
                        .cornerRadius(8) }
                }
                .padding()
                
                if tasks.isEmpty {
                    Spacer();
                    Text("Không có công việc")
                    .foregroundColor(theme.secondaryText); Spacer()
                }
                else {
                    ScrollView { LazyVStack(spacing: 12) {
                        ForEach(tasks) { t in
                            TaskCard(task: t) { withAnimation { manager.toggleComplete(t) } }
                                .onTapGesture { taskToEdit = t }
                                .contextMenu { Button(role: .destructive) { manager.deleteTask(id: t.id) } label: { Label("Xóa", systemImage: "trash") } }
                        }
                    }}.padding(.horizontal).padding(.bottom, 80)
                }
            }
        }
        .sheet(item: $taskToEdit) { task in
            AddTaskView(manager: manager, isPresented: Binding(get: { taskToEdit != nil }, set: { if !$0 { taskToEdit = nil } }), taskToEdit: task)
        }
    }
    
    func daysInMonth(_ date: Date) -> [Date?] {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: date)
        let startOfMonth = calendar.date(from: components)!
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        var days: [Date?] = Array(repeating: nil, count: firstWeekday - 1)
        for day in 1...range.count {
            if let d = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) { days.append(d) }
        }
        return days
    }
}
