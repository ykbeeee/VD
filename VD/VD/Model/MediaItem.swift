//
//  MediaItem.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

/// 미디어 아이템(이미지 또는 비디오)을 나타내는 구조체
/// Identifiable 프로토콜을 채택하여 ForEach에서 사용 가능
struct MediaItem: Identifiable {
    /// 각 미디어 아이템의 고유 식별자
    let id = UUID()
    
    /// 이미지 데이터 (선택사항)
    var image: UIImage?
    
    /// 비디오 파일 URL (선택사항)
    var videoURL: URL?
    
    /// 이 미디어 아이템이 비디오인지 확인하는 계산 속성
    var isVideo: Bool {
        videoURL != nil
    }
}

/// PhotosPicker에서 비디오 파일을 전송하기 위한 Transferable 구조체
/// Swift의 Transferable 프로토콜을 구현하여 파일 전송을 처리
struct VideoPickerTransferable: Transferable {
    /// 비디오 파일의 URL
    let url: URL
    
    /// Transferable 프로토콜 요구사항: 파일 전송 방식을 정의
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { video in
            // 비디오 파일 내보내기
            SentTransferredFile(video.url)
        } importing: { received in
            // 비디오 파일 가져오기: Documents 디렉터리에 복사
            let copy = URL.documentsDirectory.appending(path: "video-\(UUID().uuidString).mov")
            try FileManager.default.copyItem(at: received.file, to: copy)
            return Self(url: copy)
        }
    }
}
