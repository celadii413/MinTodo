import SwiftUI
import UIKit

struct PrimaryButton: View {
    let title: String; let action: ()->Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color(hex: "8875FF"))
                .cornerRadius(4)
        }
    }
}

struct CustomTextField: View {
    let title: String, placeholder: String;
    @Binding var text: String;
    var isSecure: Bool = false
    @EnvironmentObject var theme: ThemeManager
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).foregroundColor(theme.text)
            if isSecure {
                SecureField(placeholder, text: $text)
                .padding()
                .background(theme.inputField)
                .cornerRadius(4)
                .foregroundColor(theme.text)
            }
            else { TextField(placeholder, text: $text)
                .padding()
                .background(theme.inputField)
                .cornerRadius(4)
                .foregroundColor(theme.text)
            }
        }
    }
}

struct TaskCard: View {
    let task: TodoItem; var onToggle: ()->Void;
    @EnvironmentObject var theme: ThemeManager
    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .resizable()
                    .frame(width:24, height:24)
                    .foregroundColor(task.isCompleted ? theme.accent : .gray)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(theme.text)
                    .strikethrough(task.isCompleted)
                HStack {
                    Text(task.date
                        .formatted(date: .numeric, time: .shortened))
                        .font(.caption)
                        .foregroundColor(theme.secondaryText)
                    if let cat = task.category {
                        HStack(spacing:4){ Image(systemName: cat.icon); Text(cat.name) }
                            .font(.caption2)
                            .padding(4)
                            .background(cat.color.opacity(0.2))
                            .foregroundColor(cat.color)
                            .cornerRadius(4)
                    }
                    HStack(spacing:2){
                        Image(systemName: task.priority.icon);
                        Text(task.priority.title) }
                        .font(.caption2)
                        .padding(4)
                        .foregroundColor(task.priority.color)
                        .overlay(RoundedRectangle(cornerRadius:4)
                        .stroke(task.priority.color))
                }
            }
            Spacer()
        }
        .padding()
        .background(theme.card)
        .cornerRadius(8)
        .contentShape(Rectangle())
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?;
    var sourceType: UIImagePickerController.SourceType
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController();
        p.sourceType = sourceType;
        p.delegate = context.coordinator;
        return p
    }
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let p: ImagePicker; init(_ p: ImagePicker) { self.p = p }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let img = info[.originalImage] as? UIImage { p.image = img }
            picker.dismiss(animated: true)
        }
    }
}
