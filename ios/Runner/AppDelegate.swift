import Flutter
import UIKit
import PhotosUI

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var photoPickerDelegate: ProfilePhotoPickerDelegate?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "wayfa/profile_photo", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { [weak self, weak controller] call, result in
        guard call.method == "pickImage" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard let controller else {
          result(FlutterError(code: "no_view", message: "Photo picker is unavailable", details: nil))
          return
        }
        let delegate = ProfilePhotoPickerDelegate(result: result)
        self?.photoPickerDelegate = delegate
        if #available(iOS 14, *) {
          var configuration = PHPickerConfiguration()
          configuration.filter = .images
          configuration.selectionLimit = 1
          let picker = PHPickerViewController(configuration: configuration)
          picker.delegate = delegate
          controller.present(picker, animated: true)
        } else {
          let picker = UIImagePickerController()
          picker.sourceType = .photoLibrary
          picker.delegate = delegate
          controller.present(picker, animated: true)
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

private final class ProfilePhotoPickerDelegate: NSObject, PHPickerViewControllerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
  private let result: FlutterResult

  init(result: @escaping FlutterResult) {
    self.result = result
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let provider = results.first?.itemProvider,
          provider.canLoadObject(ofClass: UIImage.self) else {
      result(nil)
      return
    }
    provider.loadObject(ofClass: UIImage.self) { [weak self, result] object, error in
      guard error == nil, let image = object as? UIImage else {
        result(FlutterError(code: "photo_read_failed", message: "Could not read the selected photo", details: error?.localizedDescription))
        return
      }
      DispatchQueue.main.async {
        guard let self else {
          result(nil)
          return
        }
        result(self.compressedData(for: image))
      }
    }
  }

  func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
    picker.dismiss(animated: true)
    result(nil)
  }

  func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
    picker.dismiss(animated: true)
    guard let image = info[.originalImage] as? UIImage else {
      result(nil)
      return
    }
    result(compressedData(for: image))
  }

  private func compressedData(for image: UIImage) -> Data? {
    let maxSide: CGFloat = 640
    let scale = min(1, maxSide / max(image.size.width, image.size.height))
    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
    let renderer = UIGraphicsImageRenderer(size: size)
    let resized = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    return resized.jpegData(compressionQuality: 0.78)
  }
}
