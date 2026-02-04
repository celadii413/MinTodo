import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Color(hex: "121212")
                .ignoresSafeArea();
            VStack{
                Image(systemName: "checkmark.square.fill")
            .resizable()
                .frame(width:80,height:80)
                .foregroundColor(Color(hex: "8875FF"));
                Text("MinTodo")
                .font(.system(size:40,weight:.bold))
                .foregroundColor(.white)
            }
        }
    }
}

struct OnboardingView: View {
    var onLoginTap: ()->Void; var onRegisterTap: ()->Void;
    @EnvironmentObject var theme: ThemeManager
    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            VStack {
                HStack{Image(systemName:"chevron.left")
                    .foregroundColor(.clear);
                    Spacer()}
                .padding()
                Spacer()
                Image(systemName: "checklist")
                    .resizable()
                    .scaledToFit()
                    .frame(height:150)
                    .foregroundColor(theme.accent)
                    .padding(.bottom,30)
                Text("Quản lý công việc\ncủa bạn")
                    .font(.largeTitle)
                    .bold()
                    .multilineTextAlignment(.center)
                    .foregroundColor(theme.text)
                Text("Sắp xếp công việc hàng ngày hiệu quả")
                    .foregroundColor(theme.secondaryText)
                    .padding()
                Spacer()
                VStack(spacing:20){
                    PrimaryButton(title: "ĐĂNG NHẬP", action: onLoginTap)
                    Button(action: onRegisterTap) {
                        Text("ĐĂNG KÝ")
                            .font(.headline)
                            .foregroundColor(theme.text)
                            .frame(maxWidth:.infinity)
                            .frame(height:48)
                            .overlay(RoundedRectangle(cornerRadius:4)
                            .stroke(theme.accent, lineWidth:2))
                    }
                }.padding(.horizontal).padding(.bottom,50)
            }
        }
    }
}

struct AuthView: View {
    @State var isLoginMode: Bool;
    var onBack: ()->Void;
    @EnvironmentObject var theme: ThemeManager;
    @EnvironmentObject var auth: AuthManager
    @State private var email="";
    @State private var pass="";
    @State private var confirm="";
    @State private var user=""
    @State private var showAlert=false;
    @State private var showForgot=false;
    @State private var forgotEmail="";
    @State private var forgotMsg=""
    
    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            VStack(alignment:.leading, spacing:20) {
                Button(action: onBack){
                    Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(theme.text)
                }
                Text(isLoginMode ? "Đăng nhập" : "Đăng ký")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(theme.text)
                if !isLoginMode {
                    CustomTextField(title: "Username", placeholder: "Tên", text: $user)
                }
                CustomTextField(title: "Email", placeholder: "Email", text: $email)
                CustomTextField(title: "Mật khẩu", placeholder: "Pass", text: $pass, isSecure: true)
                if !isLoginMode {
                    CustomTextField(title: "Nhập lại", placeholder: "Pass", text: $confirm, isSecure: true)
                }
                if isLoginMode {
                    HStack{Spacer(); Button("Quên mật khẩu?"){
                        forgotEmail=email;
                        showForgot=true}
                        .font(.caption)
                        .foregroundColor(theme.text)
                        .underline()}
                }
                Spacer()
                PrimaryButton(title: isLoginMode ? "Đăng nhập" : "Đăng ký", action: handleAuth)
                Button(isLoginMode ? "Chưa có tài khoản?" : "Đã có tài khoản?"){
                    withAnimation{isLoginMode.toggle()
                    }
                }
                .foregroundColor(theme.text)
                .frame(maxWidth:.infinity)
            }.padding()
            
            if auth.isLoading {
                Color.black.opacity(0.5).ignoresSafeArea();
                ProgressView().tint(.white).scaleEffect(1.5)
            }
            
            if showForgot {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .onTapGesture{
                        showForgot=false
                    }
                VStack(spacing:20){
                    Text("Đặt lại mật khẩu")
                        .font(.headline)
                        .foregroundColor(theme.text)
                    CustomTextField(title: "", placeholder: "Email", text: $forgotEmail)
                    if !forgotMsg.isEmpty {
                        Text(forgotMsg).font(.caption)
                        .foregroundColor(.red)
                    }
                    HStack{Button("Huỷ"){
                        showForgot=false;
                        forgotMsg=""
                    }
                        .foregroundColor(.gray);
                        Spacer();
                        Button("Gửi"){
                            auth.resetPassword(email: forgotEmail){
                                e in if let er=e{
                                    forgotMsg=er
                                } else {
                                    forgotMsg="Đã gửi mail!";
                                    DispatchQueue.main.asyncAfter(deadline:.now()+2){
                                        showForgot=false
                                    }
                                }
                            }
                        }
                        .foregroundColor(theme.accent)
                    }
                }
                .padding()
                .background(theme.card)
                .cornerRadius(12)
                .padding(30)
            }
        }.alert("Thông báo", isPresented: $showAlert){
            Button("OK", role:.cancel){}
        } message:{Text(auth.errorMsg)}
    }
    
    func handleAuth() {
        if isLoginMode {
            auth.login(email: email, pass: pass) { success in
                if !success { showAlert = true }
            }
        } else {
            auth.register(email: email, pass: pass, username: user, confirmPass: confirm) { success in
                if !success { showAlert = true }
            }
        }
    }
}
