import SwiftUI

struct HomeView: View {
    @ObservedObject var manager: DataManager
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var nav: NavigationManager
    @EnvironmentObject var auth: AuthManager
    
    @State private var search = ""
    @State private var taskToEdit: TodoItem?

    var filtered: [TodoItem] {
        if !search.isEmpty {
            return manager.tasks.filter { $0.title.localizedCaseInsensitiveContains(search) }
        } else {
            return manager.tasks.filter { task in
                guard !task.isCompleted else { return false }
                
                let today = Date()

                if Calendar.current.isDateInToday(task.date) { return true }

                if task.repeatOption == .daily && task.date < today { return true }

                if task.repeatOption == .weekly && task.date < today {
                    let taskWeekday = Calendar.current.component(.weekday, from: task.date)
                    let todayWeekday = Calendar.current.component(.weekday, from: today)
                    return taskWeekday == todayWeekday
                }
                return false
            }
        }
    }
    
    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            VStack(spacing: 20) {
                HStack {
                    Spacer();
                    Text("Trang chủ")
                        .font(.headline)
                        .foregroundColor(theme.text);
                    Spacer()
                    Button(action: {nav.selectedTab = 4}) {
                        if let img = auth.userAvatar { Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                            .frame(width:42, height:42)
                            .clipShape(Circle())
                        } else {
                            Image(systemName: "person.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(theme.accent)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)

                HStack{Image(systemName: "magnifyingglass"); TextField("Tìm...", text: $search)
                    .foregroundColor(theme.text)}
                    .padding(12)
                    .background(theme.inputField)
                    .cornerRadius(8)
                    .padding(.horizontal)

                if filtered.isEmpty {
                    Spacer()
                    Image(systemName: "checklist")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(theme.secondaryText)
                    Text("Hôm nay rảnh rỗi!")
                        .foregroundColor(theme.secondaryText)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filtered) { task in
                                TaskCard(task: task, onToggle: { withAnimation{manager.toggleComplete(task)} })
                                    .onTapGesture { taskToEdit = task }
                                    .contextMenu { Button(role:.destructive){manager.deleteTask(id: task.id)} label:{Label("Xóa", systemImage: "trash")} }
                            }
                        }.padding().padding(.bottom, 80)
                    }
                }
            }
        }
        .sheet(item: $taskToEdit) { task in
            AddTaskView(manager: manager, isPresented: Binding(get:{taskToEdit != nil}, set:{if !$0{taskToEdit=nil}}), taskToEdit: task)
        }
    }
}
