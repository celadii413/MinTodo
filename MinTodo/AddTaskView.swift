import SwiftUI

struct AddTaskView: View {
    @ObservedObject var manager: DataManager;
    @EnvironmentObject var theme: ThemeManager;
    @Binding var isPresented: Bool
    var taskToEdit: TodoItem? = nil
    
    @State private var title="";
    @State private var note="";
    @State private var date=Date();
    @State private var category: Category?;
    @State private var priority: TaskPriority = .medium;
    @State private var repeatOption: RepeatFrequency = .never;
    @State private var enableEndDate=false;
    @State private var repeatEndDate=Date().addingTimeInterval(86400*7)
    
    @State private var popup: Int? = nil
    @State private var showCreateCat = false
    @State private var catToEdit: Category?
    
    @State private var showActionSheet = false
    @State private var selectedCatForAction: Category?
    
    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            VStack(alignment:.leading, spacing:20) {
                Text(taskToEdit == nil ? "Thêm Task" : "Sửa Task")
                    .font(.title2)
                    .bold()
                    .foregroundColor(theme.text)
                    .padding(.top)
                CustomTextField(
                    title: "Tiêu đề",
                    placeholder: "Nhập tiêu đề của Task",
                    text: $title)
                CustomTextField(
                    title: "Ghi chú",
                    placeholder: "Nhập ghi chú của Task",
                    text: $note)
                Spacer()
                HStack(spacing: 25) {
                    Button(action:{popup=1}){Image(systemName: "calendar").font(.title2).foregroundColor(popup==1 ? theme.accent:.gray)}
                    Button(action:{popup=2}){
                        if let cat=category{Image(systemName: cat.icon).font(.title2).foregroundColor(cat.color)}
                        else{Image(systemName: "tag").font(.title2).foregroundColor(theme.text)}
                    }
                    Button(action:{popup=3}){Image(systemName: priority.icon).font(.title2).foregroundColor(priority.color)}
                    Spacer(); Button(action: save){Image(systemName: "paperplane.fill").font(.title2).foregroundColor(theme.accent)}
                }
            }.padding()
            
            if let p = popup {
                Color.black.opacity(0.6).ignoresSafeArea().onTapGesture { popup=nil }
                VStack {
                    if p == 1 {
                        VStack(spacing: 15) {
                            DatePicker("Thời gian", selection: $date, displayedComponents: [.date, .hourAndMinute])
                                .colorScheme(theme.isDarkMode ? .dark : .light)
                            Divider()
                                .background(Color.gray)
                            HStack{Text("Lặp lại:").foregroundColor(theme.text);
                                Spacer();
                                Picker("", selection: $repeatOption){ForEach(RepeatFrequency.allCases, id:\.self){o in Text(o.rawValue).tag(o)}}.tint(theme.accent)}
                            if repeatOption != .never {
                                Toggle("Chọn ngày kết thúc", isOn: $enableEndDate)
                                    .foregroundColor(theme.text)
                                if enableEndDate { DatePicker("Đến ngày", selection: $repeatEndDate, displayedComponents: .date)
                                    .colorScheme(theme.isDarkMode ? .dark : .light) }
                            }
                        }
                    } else if p == 2 {
                        Text("Chọn Nhóm (Nhấn giữ để Sửa/Xóa)")
                            .foregroundColor(theme.text)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum:60))], spacing: 15) {
                            VStack{Image(systemName: "plus")
                                .padding(10)
                                .background(theme.inputField)
                                .foregroundColor(theme.accent)
                                .cornerRadius(8);
                                Text("Tạo")
                                .font(.caption)
                                .foregroundColor(theme.text)}
                                .onTapGesture { catToEdit = nil; showCreateCat = true }
                            
                            ForEach(manager.categories) { cat in
                                VStack{
                                    Image(systemName: cat.icon)
                                        .padding(10)
                                        .background(cat.color)
                                        .cornerRadius(8)
                                        .overlay(RoundedRectangle(cornerRadius:8)
                                            .stroke(theme.accent, lineWidth: category==cat ? 3:0))
                                    Text(cat.name)
                                        .font(.caption)
                                        .foregroundColor(theme.text)
                                }
                                .onTapGesture { category=cat; popup=nil }
                                .onLongPressGesture {
                                    selectedCatForAction = cat
                                    showActionSheet = true
                                }
                            }
                        }
                    } else {
                        HStack(spacing:20) { ForEach(TaskPriority.allCases, id:\.self){ pri in VStack{ Image(systemName: pri.icon)
                            .font(.title)
                            .foregroundColor(pri.color)
                            .frame(width:60,height:60)
                            .background(theme.inputField)
                            .cornerRadius(8)
                            .overlay(RoundedRectangle(cornerRadius:8)
                                .stroke(theme.accent, lineWidth: priority==pri ? 3:0)); Text(pri.title)
                            .font(.caption)
                            .foregroundColor(theme.text) }
                            .onTapGesture { priority=pri; popup=nil } } }
                    }
                }
                .padding()
                .background(theme.card)
                .cornerRadius(12)
                .padding()
            }
        }
        .sheet(isPresented: $showCreateCat) {
            CreateCatView(manager: manager, categoryToEdit: catToEdit)
        }
        .confirmationDialog("Tùy chọn nhóm", isPresented: $showActionSheet) {
            Button("Sửa nhóm") {
                catToEdit = selectedCatForAction
                showCreateCat = true
            }
            Button("Xóa nhóm", role: .destructive) {
                if let cat = selectedCatForAction {
                    manager.deleteCategory(id: cat.id)
                    if category == cat { category = nil }
                }
            }
            Button("Hủy", role: .cancel) {}
        }
        .onAppear {
            if let t = taskToEdit {
                title=t.title; note=t.note; date=t.date; category=t.category; priority=t.priority; repeatOption=t.repeatOption
                if let end = t.repeatEndDate { enableEndDate=true; repeatEndDate=end }
            }
        }
    }
    
    func save() {
        if !title.isEmpty {
            let end: Date? = (repeatOption != .never && enableEndDate) ? repeatEndDate : nil
            let item = TodoItem(id: taskToEdit?.id ?? UUID().uuidString, title: title, note: note, date: date, isCompleted: taskToEdit?.isCompleted ?? false, category: category, priority: priority, repeatOption: repeatOption, repeatEndDate: end)
            if taskToEdit != nil { manager.updateTask(item) } else { manager.addTask(item) }
            isPresented=false
        }
    }
}

struct CreateCatView: View {
    @ObservedObject var manager: DataManager;
    @Environment(\.dismiss) var dismiss;
    @EnvironmentObject var theme: ThemeManager
    var categoryToEdit: Category? = nil
    
    @State var name="";
    @State var selectedColor=Color.blue;
    @State var ico="tag"
    let icons=["tag","cart","briefcase","heart","house","star","gamecontroller","book"]
    let colors:[Color]=[.red,.blue,.green,.orange,.purple,.pink,.teal,.yellow]
    
    var body: some View {
        ZStack{
            theme.background.ignoresSafeArea();
            VStack(spacing:20){
            Text(categoryToEdit == nil ? "Tạo Nhóm" : "Sửa Nhóm")
                    .font(.headline)
                    .foregroundColor(theme.text)
                    .padding()
            CustomTextField(title: "Tên", placeholder: "...", text: $name)
            ScrollView(.horizontal){
                HStack{
                    ForEach(colors, id:\.self){c in Circle()
                            .fill(c)
                            .frame(width:35)
                            .overlay(Circle()
                                .stroke(theme.text, lineWidth: selectedColor==c ? 3:0))
                            .onTapGesture{selectedColor=c}
                    }
                }
            }
            LazyVGrid(columns:[GridItem(.adaptive(minimum:45))]){
                ForEach(icons, id:\.self){i in Image(systemName: i)
                .padding(10)
                .background(ico==i ? theme.accent:theme.inputField)
                .cornerRadius(8)
                .onTapGesture{ico=i}
                }
            }
            
            PrimaryButton(title: categoryToEdit == nil ? "Tạo" : "Lưu") {
                let hex = colorToHex(selectedColor)
                if let oldCat = categoryToEdit {
                    let updated = Category(id: oldCat.id, name: name, icon: ico, colorHex: hex)
                    manager.updateCategory(updated)
                } else {
                    manager.addCategory(Category(name: name, icon: ico, colorHex: hex))
                }
                dismiss()
            }
        }.padding()}
        .onAppear {
            if let c = categoryToEdit {
                name = c.name; ico = c.icon; selectedColor = c.color
            }
        }
    }
}
