import SwiftUI
import AVFoundation

struct PomodoroView: View {
    @EnvironmentObject var theme: ThemeManager;
    @Environment(\.scenePhase) var scenePhase
    
    @State var time: CGFloat=25*60;
    @State var total: CGFloat=25*60;
    @State var run=false;
    @State var showPicker=false;
    @State var sMin=25;
    @State var sSec=0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var body: some View {
        ZStack{ theme.background.ignoresSafeArea()
            VStack(spacing:40){
                Text("Pomodoro")
                    .font(.headline)
                    .foregroundColor(theme.text)
                    .padding(.top)
                ZStack{
                    Circle()
                        .stroke(lineWidth: 20)
                        .opacity(0.1)
                        .foregroundColor(theme.text)
                    Circle()
                        .trim(from: 0, to: time/total)
                        .stroke(style: StrokeStyle(lineWidth:20, lineCap:.round))
                        .foregroundColor(theme.accent)
                        .rotationEffect(.degrees(-90))
                    Button(action:{if !run{showPicker=true}}){VStack{Text("\(Int(time)/60):\(String(format:"%02d", Int(time)%60))")
                        .font(.system(size:50, weight:.bold))
                        .foregroundColor(theme.text);
                        if !run{Text("Chạm để chỉnh")
                            .font(.caption)
                            .foregroundColor(theme.secondaryText)}}}
                }.frame(width:250, height:250)
                HStack(spacing:20){
                    Button(run ? "Dừng" : "Bắt đầu"){run.toggle()}
                        .padding()
                        .frame(width:120)
                        .background(theme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    Button("Đặt lại"){run=false; time=total}
                        .padding()
                        .frame(width:120)
                        .background(theme.card)
                        .foregroundColor(theme.text)
                        .cornerRadius(8)
                }
            }
            if showPicker {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .onTapGesture{showPicker=false
                    }
                VStack{
                    Text("Cài đặt")
                        .foregroundColor(theme.text)
                    HStack{ Picker("M", selection:$sMin){
                        ForEach(0..<121){Text("\($0)m").tag($0)
                        }
                    }
                        .pickerStyle(.wheel);
                        Picker("S", selection:$sSec){
                            ForEach(0..<60){
                                Text("\($0)s").tag($0)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                    .frame(height:120)
                    .background(theme.inputField)
                    .cornerRadius(8)
                    Button("Lưu"){let t=CGFloat(sMin*60+sSec);
                        if t>0{
                            total=t; time=t
                        };
                        showPicker=false
                    }
                    .padding()
                    .background(theme.accent)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .padding()
                .background(theme.card)
                .cornerRadius(12)
                .padding()
            }
        }
        .onReceive(timer){_ in
            if run {
                if time>0 {time-=1} else {
                    run=false; AudioServicesPlaySystemSound(1005)
                }
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .background && run {
                NotificationManager.shared.sendFocusWarning()}
        }
    }
}
