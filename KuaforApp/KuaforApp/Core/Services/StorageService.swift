import Foundation
import FirebaseStorage
import UIKit

// MARK: - Storage Service
@MainActor
class StorageService {
    static let shared = StorageService()
    
    private let storage = Storage.storage()
    
    private init() {}
    
    // MARK: - Upload Image
    func uploadImage(_ image: UIImage, path: String, quality: CGFloat = 0.8) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: quality) else {
            throw StorageError.invalidImage
        }
        
        let storageRef = storage.reference().child(path)
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        
        _ = try await storageRef.putDataAsync(imageData, metadata: metadata)
        let downloadURL = try await storageRef.downloadURL()
        
        return downloadURL.absoluteString
    }
    
    func uploadProfileImage(_ image: UIImage, userId: String) async throws -> String {
        let path = "profiles/\(userId)/profile.jpg"
        return try await uploadImage(image, path: path, quality: 0.7)
    }
    
    func uploadContentImage(_ image: UIImage, contentId: String) async throws -> String {
        let timestamp = Int(Date().timeIntervalSince1970)
        let path = "content/\(contentId)/\(timestamp).jpg"
        return try await uploadImage(image, path: path)
    }
    
    func uploadGalleryImage(_ image: UIImage, styleId: String) async throws -> String {
        let path = "gallery/\(styleId).jpg"
        return try await uploadImage(image, path: path)
    }
    
    // MARK: - Delete Image
    func deleteImage(at url: String) async throws {
        let storageRef = storage.reference(forURL: url)
        try await storageRef.delete()
    }
    
    // MARK: - Download URL
    func getDownloadURL(path: String) async throws -> URL {
        let storageRef = storage.reference().child(path)
        return try await storageRef.downloadURL()
    }
}

// MARK: - Storage Error
enum StorageError: LocalizedError {
    case invalidImage
    case uploadFailed
    case downloadFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Geçersiz resim formatı"
        case .uploadFailed:
            return "Resim yüklenemedi"
        case .downloadFailed:
            return "Resim indirilemedi"
        }
    }
}

