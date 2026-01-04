import SwiftUI
import PhotosUI
import FirebaseStorage

// MARK: - Image Upload Service
@MainActor
class ImageUploadService: ObservableObject {
    static let shared = ImageUploadService()
    
    @Published var isUploading = false
    @Published var uploadProgress: Double = 0
    @Published var error: String?
    
    private let storage = Storage.storage()
    
    private init() {}
    
    // MARK: - Upload Image
    func uploadImage(
        _ imageData: Data,
        path: String,
        contentType: String = "image/jpeg"
    ) async throws -> String {
        isUploading = true
        uploadProgress = 0
        error = nil
        
        let storageRef = storage.reference().child(path)
        let metadata = StorageMetadata()
        metadata.contentType = contentType
        
        do {
            // Upload with progress monitoring
            let _ = try await storageRef.putDataAsync(imageData, metadata: metadata) { progress in
                if let progress = progress {
                    Task { @MainActor in
                        self.uploadProgress = Double(progress.completedUnitCount) / Double(progress.totalUnitCount)
                    }
                }
            }
            
            // Get download URL
            let downloadURL = try await storageRef.downloadURL()
            
            isUploading = false
            uploadProgress = 1.0
            
            return downloadURL.absoluteString
        } catch {
            isUploading = false
            self.error = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Upload Stylist Profile Photo
    func uploadStylistPhoto(stylistId: String, imageData: Data) async throws -> String {
        let path = SalonConfig.stylistPhotoPath(stylistId)
        return try await uploadImage(imageData, path: path)
    }
    
    // MARK: - Upload Stylist Work Photo
    func uploadStylistWork(stylistId: String, imageData: Data) async throws -> String {
        let photoId = UUID().uuidString
        let path = SalonConfig.stylistWorkPath(stylistId, photoId)
        return try await uploadImage(imageData, path: path)
    }
    
    // MARK: - Upload Gallery Photo
    func uploadGalleryPhoto(imageData: Data) async throws -> String {
        let photoId = UUID().uuidString
        let path = SalonConfig.galleryPath(photoId)
        return try await uploadImage(imageData, path: path)
    }
    
    // MARK: - Upload Salon Logo
    func uploadLogo(imageData: Data) async throws -> String {
        return try await uploadImage(imageData, path: SalonConfig.logoPath)
    }
    
    // MARK: - Upload Banner
    func uploadBanner(imageData: Data) async throws -> String {
        return try await uploadImage(imageData, path: SalonConfig.bannerPath)
    }
    
    // MARK: - Delete Image
    func deleteImage(url: String) async throws {
        let storageRef = storage.reference(forURL: url)
        try await storageRef.delete()
    }
    
    // MARK: - Compress Image
    static func compressImage(_ image: UIImage, maxSizeKB: Int = 500) -> Data? {
        var compression: CGFloat = 1.0
        var data = image.jpegData(compressionQuality: compression)
        
        while let imageData = data, imageData.count > maxSizeKB * 1024, compression > 0.1 {
            compression -= 0.1
            data = image.jpegData(compressionQuality: compression)
        }
        
        return data
    }
    
    // MARK: - Resize Image
    static func resizeImage(_ image: UIImage, maxDimension: CGFloat = 1200) -> UIImage {
        let size = image.size
        
        guard size.width > maxDimension || size.height > maxDimension else {
            return image
        }
        
        let ratio = min(maxDimension / size.width, maxDimension / size.height)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return resizedImage ?? image
    }
}

// MARK: - Image Picker Helper
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) var dismiss
    var sourceType: UIImagePickerController.SourceType = .photoLibrary
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = sourceType
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

