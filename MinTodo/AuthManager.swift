import Foundation
import FirebaseAuth
import SwiftUI

class AuthManager: ObservableObject {
    static let shared = AuthManager()
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMsg = ""
    @Published var userAvatar: UIImage? = nil
    
    init() { self.currentUser = Auth.auth().currentUser }
    
    // MARK: - Hàm bổ trợ dịch lỗi sang tiếng Việt
    private func translateError(_ error: Error) -> String {
        let nsError = error as NSError
        switch nsError.code {
        case AuthErrorCode.invalidCredential.rawValue:
            return "Email hoặc mật khẩu không chính xác."
        case AuthErrorCode.emailAlreadyInUse.rawValue:
            return "Email này đã được sử dụng bởi một tài khoản khác."
        case AuthErrorCode.invalidEmail.rawValue:
            return "Định dạng email không hợp lệ."
        case AuthErrorCode.wrongPassword.rawValue:
            return "Mật khẩu không chính xác, vui lòng kiểm tra lại."
        case AuthErrorCode.userNotFound.rawValue:
            return "Tài khoản này không tồn tại trên hệ thống."
        case AuthErrorCode.weakPassword.rawValue:
            return "Mật khẩu quá yếu, cần tối thiểu 6 ký tự."
        case AuthErrorCode.networkError.rawValue:
            return "Lỗi kết nối mạng, vui lòng kiểm tra internet."
        case AuthErrorCode.tooManyRequests.rawValue:
            return "Bạn đã thử quá nhiều lần. Vui lòng đợi một lát."
        case AuthErrorCode.requiresRecentLogin.rawValue:
            return "Vui lòng đăng nhập lại trước khi thực hiện thao tác này."
        default:
            return "Đã xảy ra lỗi: \(error.localizedDescription)"
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format:"SELF MATCHES %@", emailRegEx).evaluate(with: email)
    }
    
    // MARK: - Đăng nhập
    func login(email: String, pass: String, completion: @escaping (Bool) -> Void) {
        if email.isEmpty { self.errorMsg = "Vui lòng nhập Email"; completion(false); return }
        if pass.isEmpty { self.errorMsg = "Vui lòng nhập Mật khẩu"; completion(false); return }
        if !isValidEmail(email) { self.errorMsg = "Định dạng Email không đúng"; completion(false); return }
        
        DispatchQueue.main.async { self.isLoading = true; self.errorMsg = "" }
        
        Auth.auth().signIn(withEmail: email, password: pass) { res, err in
            DispatchQueue.main.async {
                self.isLoading = false
                if let e = err {
                    self.errorMsg = self.translateError(e)
                    completion(false)
                } else {
                    self.currentUser = res?.user
                    completion(true)
                }
            }
        }
    }
    
    // MARK: - Đăng ký (Đã thêm confirmPass)
    func register(email: String, pass: String, username: String, confirmPass: String, completion: @escaping (Bool) -> Void) {
        if username.isEmpty { self.errorMsg = "Tên người dùng không được để trống"; completion(false); return }
        if email.isEmpty { self.errorMsg = "Vui lòng nhập Email"; completion(false); return }
        if !isValidEmail(email) { self.errorMsg = "Định dạng Email không đúng"; completion(false); return }
        if pass.isEmpty { self.errorMsg = "Vui lòng nhập Mật khẩu"; completion(false); return }
        if pass.count < 6 { self.errorMsg = "Mật khẩu phải từ 6 ký tự trở lên"; completion(false); return }
        if pass != confirmPass { self.errorMsg = "Mật khẩu xác nhận không khớp"; completion(false); return }
        
        DispatchQueue.main.async { self.isLoading = true; self.errorMsg = "" }
        
        Auth.auth().createUser(withEmail: email, password: pass) { res, err in
            if let e = err {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMsg = self.translateError(e) 
                    completion(false)
                }
            } else {
                let req = res?.user.createProfileChangeRequest()
                req?.displayName = username
                req?.commitChanges { _ in
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.currentUser = Auth.auth().currentUser
                        completion(true)
                    }
                }
            }
        }
    }
    
    // MARK: - Quên mật khẩu
    func resetPassword(email: String, completion: @escaping (String?) -> Void) {
        if email.isEmpty { completion("Vui lòng nhập email."); return }
        if !isValidEmail(email) { completion("Email không hợp lệ."); return }
        
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            DispatchQueue.main.async {
                if let e = error {
                    completion(self.translateError(e))
                } else {
                    completion(nil)
                }
            }
        }
    }
    
    func signOut() { try? Auth.auth().signOut(); self.currentUser = nil; self.userAvatar = nil }
    
    func updateDisplayName(name: String, completion: @escaping (Bool) -> Void) {
        let req = currentUser?.createProfileChangeRequest(); req?.displayName = name
        req?.commitChanges { _ in DispatchQueue.main.async { self.currentUser = Auth.auth().currentUser; completion(true) } }
    }
    
    func updatePassword(newPass: String, completion: @escaping (String?) -> Void) {
        currentUser?.updatePassword(to: newPass) { error in
            if let e = error {
                completion(self.translateError(e))
            } else {
                completion(nil)
            }
        }
    }
}
