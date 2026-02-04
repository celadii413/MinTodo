import SwiftUI

struct ProfileView: View {
    @ObservedObject var manager: DataManager
    @EnvironmentObject var theme: ThemeManager
    @EnvironmentObject var auth: AuthManager

    @State private var showImagePicker = false
    @State private var showName = false
    @State private var newName = ""
    @State private var showPass = false

    @State private var showCleanAlert = false
    
    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    VStack {
                        Button(action: { showImagePicker = true }) {
                            if let img = auth.userAvatar {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 80, height: 80)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(theme.accent)
                            }
                        }
                        
                        Text(auth.currentUser?.displayName ?? "User")
                            .font(.title2).bold()
                            .foregroundColor(theme.text)
                            .padding(.top, 5)
                        
                        Button("Đổi tên") { showName = true }
                            .font(.caption)
                            .foregroundColor(theme.accent)
                    }

                    VStack {
                        Text("Tiến độ tuần này")
                            .font(.headline)
                            .foregroundColor(theme.text)
                        
                        if manager.tasksThisWeek.isEmpty {
                            Text("Chưa có công việc tuần này")
                                .font(.caption)
                                .foregroundColor(theme.secondaryText)
                                .padding()
                        } else {
                            ZStack {
                                Circle()
                                    .stroke(Color.orange, lineWidth: 20)
                                
                                Circle()
                                    .trim(from: 0, to: CGFloat(manager.completionRate))
                                    .stroke(Color.green, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                
                                VStack {
                                    Text("\(Int(manager.completionRate * 100))%")
                                        .font(.title).bold()
                                        .foregroundColor(theme.text)
                                    Text("Hoàn thành")
                                        .font(.caption)
                                        .foregroundColor(theme.secondaryText)
                                }
                            }
                            .frame(height: 150)
                            .padding()
                            
                            HStack(spacing: 20) {
                                Label("Xong: \(manager.tasksDoneCount)", systemImage: "circle.fill")
                                    .foregroundColor(.green)
                                Label("Chưa: \(manager.tasksLeftCount)", systemImage: "circle.fill")
                                    .foregroundColor(.orange)
                            }
                            .font(.caption)
                        }
                    }
                    .padding()
                    .background(theme.card)
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Cài đặt").foregroundColor(.gray).font(.caption)

                        Button(action: { showName = true }) {
                            HStack {
                                Image(systemName: "pencil")
                                Text("Đổi tên")
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                        }
                        .padding()
                        .background(theme.card)
                        .cornerRadius(8)
                        .foregroundColor(theme.text)

                        Button(action: { showPass = true }) {
                            HStack {
                                Image(systemName: "lock")
                                Text("Đổi mật khẩu")
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                        }
                        .padding()
                        .background(theme.card)
                        .cornerRadius(8)
                        .foregroundColor(theme.text)

                        Toggle("Chế độ tối", isOn: $theme.isDarkMode)
                            .padding()
                            .background(theme.card)
                            .cornerRadius(8)
                            .foregroundColor(theme.text)

                        Button(action: { showCleanAlert = true }) {
                            HStack {
                                Image(systemName: "trash")
                                Text("Xóa toàn bộ Task")
                                Spacer()
                            }
                        }
                        .foregroundColor(.red)
                        .padding()
                        .background(theme.card)
                        .cornerRadius(8)

                        Button(action: { auth.signOut() }) {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Đăng xuất")
                                Spacer()
                            }
                        }
                        .foregroundColor(.red)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(theme.card)
                        .cornerRadius(8)
                    }
                    .padding()
                }
            }

            if showName {
                Color.black.opacity(0.6).ignoresSafeArea()
                VStack(spacing: 20) {
                    Text("Đổi tên hiển thị")
                        .font(.headline)
                        .foregroundColor(theme.text)
                    CustomTextField(title: "Tên mới", placeholder: "Nhập tên...", text: $newName)
                    HStack {
                        Button("Huỷ") { showName = false }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundColor(theme.secondaryText)
                        
                        Button("Lưu") {
                            if newName.count > 3 {
                                auth.updateDisplayName(name: newName) { _ in showName = false }
                            } else {
                                print("Nhập từ 3 ký tự trở lên")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(theme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
                .padding()
                .background(theme.card)
                .cornerRadius(12)
                .padding()
            }

            if showPass {
                ChangePassView(isPresented: $showPass)
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $auth.userAvatar, sourceType: .photoLibrary)
        }
        .alert("Xóa hết Task?", isPresented: $showCleanAlert) {
            Button("Xóa hết", role: .destructive) {
                for t in manager.tasks { manager.deleteTask(id: t.id) }
            }
            Button("Hủy", role: .cancel) {}
        } message: {
            Text("Hành động này sẽ xóa sạch dữ liệu công việc để reset lại biểu đồ.")
        }
    }
}

struct ChangePassView: View {
    @Binding var isPresented: Bool
    @State var p1 = ""
    @State var p2 = ""
    @EnvironmentObject var auth: AuthManager
    @EnvironmentObject var theme: ThemeManager
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            
            VStack(spacing: 15) {
                Text("Đổi mật khẩu").font(.headline).foregroundColor(theme.text)
                
                SecureField("Mật khẩu mới", text: $p1)
                    .padding()
                    .background(theme.inputField)
                    .foregroundColor(theme.text)
                    .cornerRadius(8)
                
                SecureField("Nhập lại", text: $p2)
                    .padding()
                    .background(theme.inputField)
                    .foregroundColor(theme.text)
                    .cornerRadius(8)
                
                HStack {
                    Button("Huỷ") { isPresented = false }
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                    
                    Button("Lưu") {
                        if p1 == p2 && p1.count >= 6 {
                            auth.updatePassword(newPass: p1) { _ in
                                isPresented = false
                            }
                        }
                    }
                    .foregroundColor(theme.accent)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding()
            .background(theme.card)
            .cornerRadius(12)
            .padding()
        }
    }
}

struct StatBox: View {
    let title: String
    let count: String
    @EnvironmentObject var theme: ThemeManager
    
    var body: some View {
        VStack(spacing: 5) {
            Text(count)
                .font(.title2).bold()
                .foregroundColor(theme.text)
            
            Text(title)
                .font(.caption)
                .foregroundColor(theme.secondaryText)
        }
        .frame(width: 150, height: 70)
        .background(theme.card)
        .cornerRadius(8)
    }
}
