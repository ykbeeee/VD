//
//  MarkupFeedbackView.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import SwiftUI
import PencilKit

/// 마크업 피드백을 작성하는 전체화면 뷰
struct MarkupFeedbackView: View {
    let videoTime: Double
    let feedbackManager: FeedbackManager
    let backgroundImage: UIImage?
    let onDismiss: () -> Void
    
    /// PencilKit 그리기 데이터
    @State private var drawing = PKDrawing()
    
    /// 저장 완료 알림 표시 여부
    @State private var showSaveAlert = false
    
    var body: some View {
        ZStack {
            // 배경색
            Color.black
                .ignoresSafeArea()
            
            VStack {
                // 상단 바
                HStack {
                    // 취소 버튼
                    Button("취소") {
                        onDismiss()
                    }
                    .foregroundStyle(.white)
                    
                    Spacer()
                    
                    // 시간 표시
                    Text(formatTime(videoTime))
                        .foregroundStyle(.white)
                        .font(.headline)
                    
                    Spacer()
                    
                    // 저장 버튼
                    Button("저장") {
                        saveFeedback()
                    }
                    .foregroundStyle(.white)
                    .fontWeight(.semibold)
                }
                .padding()
                
                // 마크업 캔버스 (비디오 스크린샷 배경)
                ZStack {
                    // 배경 이미지 (비디오 스크린샷)
                    if let backgroundImage = backgroundImage {
                        Image(uiImage: backgroundImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    } else {
                        // 배경 이미지가 없을 때는 반투명 배경
                        Color.white.opacity(0.1)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    // 마크업 캔버스
                    PencilCanvasView(drawing: $drawing)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding()
                
                // 하단 툴바
                HStack(spacing: 20) {
                    // 지우기 버튼
                    Button {
                        drawing = PKDrawing()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 20))
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Color.red.opacity(0.8))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    // 완료 버튼
                    Button {
                        saveFeedback()
                    } label: {
                        HStack {
                            Image(systemName: "checkmark")
                            Text("완료")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.green)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
                .padding()
            }
        }
        .alert("저장 완료", isPresented: $showSaveAlert) {
            Button("확인") {
                onDismiss()
            }
        } message: {
            Text("마크업 피드백이 저장되었습니다.")
        }
    }
    
    /// 피드백 저장
    private func saveFeedback() {
        guard !drawing.strokes.isEmpty else {
            onDismiss()
            return
        }
        
        feedbackManager.addFeedback(
            type: .markup,
            videoTime: videoTime,
            markupDrawing: drawing,
            screenshot: backgroundImage
        )
        
        showSaveAlert = true
    }
    
    /// 시간 포맷팅
    /// - Parameter seconds: 초 단위 시간
    /// - Returns: "MM:SS" 형식의 시간 문자열
    private func formatTime(_ seconds: Double) -> String {
        let minutes = Int(seconds) / 60
        let remainingSeconds = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

#Preview {
    MarkupFeedbackView(
        videoTime: 125.5,
        feedbackManager: FeedbackManager(),
        backgroundImage: nil,
        onDismiss: {}
    )
}
