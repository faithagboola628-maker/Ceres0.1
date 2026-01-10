//
//  AddImageModel.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 12/19/25.
//

import SwiftUI
import UIKit
import FirebaseCore
import FirebaseStorage
import FirebaseAuth

struct UIKitImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onImagePicked: (UIImage) -> Void
    @Environment(\.presentationMode) var presentationMode

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: UIKitImagePicker

        init(_ parent: UIKitImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
                parent.onImagePicked(uiImage) // upload immediately
            }
            parent.presentationMode.wrappedValue.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

func resizeImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage? {
    let size = image.size
    let aspectRatio = size.width / size.height
    
    var newSize: CGSize
    if aspectRatio > 1 {
        // Landscape
        newSize = CGSize(width: maxDimension, height: maxDimension / aspectRatio)
    } else {
        // Portrait
        newSize = CGSize(width: maxDimension * aspectRatio, height: maxDimension)
    }
    
    UIGraphicsBeginImageContextWithOptions(newSize, false, 0.8)
    image.draw(in: CGRect(origin: .zero, size: newSize))
    let newImage = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()
    
    return newImage
}

func uploadImageToFirebase(image: UIImage, completion: @escaping (URL?) -> Void) {
    // Resize image before uploading (max 1024 pixels on longest side)
    guard let resizedImage = resizeImage(image, maxDimension: 1024) else {
        completion(nil)
        return
    }
    
    let storage = Storage.storage()
    let storageRef = storage.reference()
    let imageName = UUID().uuidString + ".jpg"
    let imageRef = storageRef.child("images/\(imageName)")

    guard let imageData = resizedImage.jpegData(compressionQuality: 0.8) else {
        completion(nil)
        return
    }

    imageRef.putData(imageData, metadata: nil) { _, error in
        if let error = error {
            print("Upload failed: \(error.localizedDescription)")
            completion(nil)
            return
        }

        imageRef.downloadURL { url, _ in
            completion(url)
        }
    }
}



struct AddImageModel: View {
    @State private var showPicker = false
    @State private var selectedImage: UIImage?
    @State private var imageUrl: URL?

    var body: some View {
        VStack(spacing: 20) {
            if let selectedImage {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
            }

            Button("Pick & Upload Image") {
                showPicker = true
            }

            if let imageUrl {
                Text("Uploaded URL: \(imageUrl.absoluteString)")
                    .font(.footnote)
                    .foregroundColor(.blue)
                    .padding()
            }
        }
        .sheet(isPresented: $showPicker) {
            UIKitImagePicker(image: $selectedImage) { image in
                uploadImageToFirebase(image: image) { url in
                    if let url {
                        imageUrl = url
                        print("Uploaded URL: \(url)")
                    }
                }
            }
        }
        .padding()
    }
}


#Preview {
    AddImageModel()
}
