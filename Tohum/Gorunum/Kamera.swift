import SwiftUI
import UIKit

struct Kamera: UIViewControllerRepresentable {
    var bitti: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController()
        p.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        p.delegate = context.coordinator
        return p
    }

    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Koordinator { Koordinator(bitti: bitti) }

    final class Koordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let bitti: (UIImage?) -> Void
        init(bitti: @escaping (UIImage?) -> Void) { self.bitti = bitti }

        func imagePickerController(_ p: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            bitti(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ p: UIImagePickerController) { bitti(nil) }
    }
}
