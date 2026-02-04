import SwiftUI
import FirebaseCore

struct MainView: View {
    @StateObject var manager: DataManager;
    @EnvironmentObject var theme: ThemeManager;
    @EnvironmentObject var nav: NavigationManager
    @State var showAdd=false; init(uid: String){
        _manager=StateObject(wrappedValue: DataManager(userId: uid))
    }
    var body: some View {
        ZStack(alignment: .bottom){
            TabView(selection: $nav.selectedTab){
                HomeView(manager: manager).tag(0)
                CalendarView(manager: manager).tag(1)
                Color.clear.tag(2)
                PomodoroView().tag(3)
                ProfileView(manager: manager).tag(4)
            }
            HStack{
                Button(action:{nav.selectedTab=0})
                {Image(systemName: "house.fill")}
                    .foregroundColor(nav.selectedTab==0 ? theme.accent:.gray)
                    .frame(maxWidth:.infinity)
                Button(action:{nav.selectedTab=1})
                {Image(systemName: "calendar")}
                    .foregroundColor(nav.selectedTab==1 ? theme.accent:.gray)
                    .frame(maxWidth:.infinity)
                Button(action:{showAdd=true})
                {Image(systemName: "plus")
                    .font(.largeTitle)
                    .foregroundColor(.white)
                    .frame(width:60,height:60)
                    .background(theme.accent)
                    .clipShape(Circle())
                    .offset(y:-20)}
                Button(action:{nav.selectedTab=3})
                {Image(systemName: "clock")}
                    .foregroundColor(nav.selectedTab==3 ? theme.accent:.gray)
                    .frame(maxWidth:.infinity)
                Button(action:{nav.selectedTab=4})
                {Image(systemName: "person")}
                    .foregroundColor(nav.selectedTab==4 ? theme.accent:.gray)
                    .frame(maxWidth:.infinity)
            }
            .frame(height:60)
            .background(theme.card)
        }
        .sheet(isPresented: $showAdd){AddTaskView(manager: manager, isPresented: $showAdd)}
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool { FirebaseApp.configure(); return true }
}

@main
struct MinTodoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject var theme = ThemeManager();
    @StateObject var auth = AuthManager.shared;
    @StateObject var nav = NavigationManager()
    @State var state = 0;
    @State var isLoginInAuth = true
    var body: some Scene {
        WindowGroup {
            Group {
                if state == 0 { SplashView()
                    .onAppear{DispatchQueue.main.asyncAfter(deadline: .now()+2)
                        {state = auth.currentUser != nil ? 3 : 1}} }
                else if state == 1 {
                    OnboardingView(
                    onLoginTap: {isLoginInAuth=true; state=2},
                    onRegisterTap: {isLoginInAuth=false; state=2})
                }
                else if state == 2 {
                    AuthView(isLoginMode: isLoginInAuth, onBack: {state=1})
                }
                else {
                    if let u = auth.currentUser {
                        MainView(uid: u.uid)
                    }
                    else {
                        SplashView().onAppear{state=1} }
                }
            }
            .environmentObject(theme)
            .environmentObject(auth)
            .environmentObject(nav)
            .preferredColorScheme(theme.isDarkMode ? .dark : .light)
            .onAppear {
                NotificationManager.shared.requestPermission()
            }
            .onChange(of: auth.currentUser) {
                u in state = u != nil ? 3 : 1
            }
        }
    }
}
