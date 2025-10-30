//
//  FeedbackModel.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import SwiftUI
import PencilKit

/// 피드백 타입을 나타내는 열거형
enum FeedbackType: CaseIterable, Codable {
    case markup    // 마크업 피드백
    case text      // 텍스트 피드백
    
    /// 피드백 타입별 표시 이름
    var displayName: String {
        switch self {
        case .markup: return "마크업"
        case .text: return "텍스트"
        }
    }
    
    /// 피드백 타입별 아이콘
    var iconName: String {
        switch self {
        case .markup: return "scribble.variable"
        case .text: return "text.bubble"
        }
    }
    
    /// 피드백 타입별 색상
    var color: Color {
        switch self {
        case .markup: return .red
        case .text: return .blue
        }
    }
}

/// 개별 피드백 아이템을 나타내는 구조체
struct FeedbackItem: Identifiable, Codable {
    let id: UUID
    let type: FeedbackType
    let timestamp: Date
    let videoTimestamp: Double // 비디오에서의 시간 위치
    var textContent: String?   // 텍스트 피드백 내용
    var markupData: Data?      // 마크업 그리기 데이터
    var videoScreenshot: Data? // 비디오 스크린샷 데이터
    
    /// 초기화시 UUID 자동 생성
    init(type: FeedbackType, timestamp: Date, videoTimestamp: Double, textContent: String? = nil, markupData: Data? = nil, videoScreenshot: Data? = nil) {
        self.id = UUID()
        self.type = type
        self.timestamp = timestamp
        self.videoTimestamp = videoTimestamp
        self.textContent = textContent
        self.markupData = markupData
        self.videoScreenshot = videoScreenshot
    }
    
    /// 피드백의 요약 설명
    var summary: String {
        switch type {
        case .markup:
            return "마크업 피드백"
        case .text:
            return textContent?.isEmpty == false ? String(textContent!.prefix(30)) : "텍스트 피드백"
        }
    }
}

/// 비디오별 피드백을 관리하는 클래스
@Observable
class FeedbackManager {
    /// 모든 피드백 아이템들
    private(set) var feedbacks: [FeedbackItem] = []
    
    /// 새로운 피드백 추가
    /// - Parameters:
    ///   - type: 피드백 타입
    ///   - videoTime: 비디오 재생 시간
    ///   - textContent: 텍스트 내용 (텍스트 피드백인 경우)
    ///   - markupDrawing: 마크업 그리기 (마크업 피드백인 경우)
    ///   - screenshot: 비디오 스크린샷 (마크업 피드백인 경우)
    func addFeedback(type: FeedbackType, videoTime: Double, textContent: String? = nil, markupDrawing: PKDrawing? = nil, screenshot: UIImage? = nil) {
        var markupData: Data?
        if let drawing = markupDrawing {
            markupData = drawing.dataRepresentation()
        }
        
        var screenshotData: Data?
        if let screenshot = screenshot {
            screenshotData = screenshot.jpegData(compressionQuality: 0.8)
        }
        
        let feedback = FeedbackItem(
            type: type,
            timestamp: Date(),
            videoTimestamp: videoTime,
            textContent: textContent,
            markupData: markupData,
            videoScreenshot: screenshotData
        )
        
        feedbacks.append(feedback)
        feedbacks.sort { $0.videoTimestamp < $1.videoTimestamp }
    }
    
    /// 피드백 삭제
    /// - Parameter feedback: 삭제할 피드백
    func deleteFeedback(_ feedback: FeedbackItem) {
        feedbacks.removeAll { $0.id == feedback.id }
    }
    
    /// 특정 시간대의 피드백들 가져오기
    /// - Parameter videoTime: 비디오 시간
    /// - Returns: 해당 시간대 피드백 배열
    func getFeedbacks(around videoTime: Double, tolerance: Double = 1.0) -> [FeedbackItem] {
        return feedbacks.filter { abs($0.videoTimestamp - videoTime) <= tolerance }
    }
}
