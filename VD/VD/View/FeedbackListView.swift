//
//  FeedbackListView.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import SwiftUI
import AVKit
import PencilKit
import CoreMedia

/// 모든 피드백을 리스트로 보여주는 뷰
struct FeedbackListView: View {
    let feedbackManager: FeedbackManager
    let player: AVPlayer?
    
    /// 시트 닫기를 위한 환경 변수
    @Environment(\.dismiss) private var dismiss
    
    /// 선택된 피드백 상세보기
    @State private var selectedFeedback: FeedbackItem?
    
    /// 삭제 확인 알림 표시 여부
    @State private var showingDeleteAlert = false
    @State private var feedbackToDelete: FeedbackItem?
    
    var body: some View {
        NavigationView {
            Group {
                if feedbackManager.feedbacks.isEmpty {
                    // 빈 상태 뷰
                    emptyStateView
                } else {
                    // 피드백 리스트
                    feedbackListView
                }
            }
            .navigationTitle("피드백 리스트")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("완료") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .sheet(item: $selectedFeedback) { feedback in
            FeedbackDetailView(feedback: feedback)
        }
        .alert("피드백 삭제", isPresented: $showingDeleteAlert) {
            Button("취소", role: .cancel) { }
            Button("삭제", role: .destructive) {
                if let feedback = feedbackToDelete {
                    feedbackManager.deleteFeedback(feedback)
                }
            }
        } message: {
            Text("이 피드백을 삭제하시겠습니까?")
        }
    }
    
    /// 빈 상태 뷰
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "text.bubble.rtl")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("아직 피드백이 없습니다")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("비디오 재생 중에 피드백 버튼을 눌러\n마크업이나 텍스트 피드백을 추가해보세요")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    /// 피드백 리스트 뷰
    private var feedbackListView: some View {
        List {
            // 피드백 타입별 섹션
            ForEach(FeedbackType.allCases, id: \.self) { type in
                let typeFeedbacks = feedbackManager.feedbacks.filter { $0.type == type }
                
                if !typeFeedbacks.isEmpty {
                    Section {
                        ForEach(typeFeedbacks) { feedback in
                            FeedbackRowView(
                                feedback: feedback,
                                onTap: { selectedFeedback = feedback },
                                onSeek: { seekToTime(feedback.videoTimestamp) },
                                onDelete: {
                                    feedbackToDelete = feedback
                                    showingDeleteAlert = true
                                }
                            )
                        }
                    } header: {
                        HStack {
                            Image(systemName: type.iconName)
                                .foregroundStyle(type.color)
                            Text("\(type.displayName) (\(typeFeedbacks.count))")
                                .foregroundStyle(type.color)
                        }
                        .font(.headline)
                    }
                }
            }
        }
    }
    
    /// 비디오의 특정 시간으로 이동
    /// - Parameter time: 이동할 시간 (초)
    private func seekToTime(_ time: Double) {
        guard let player = player else { return }
        
        let cmTime = CMTime(seconds: time, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player.seek(to: cmTime) { completed in
            if completed {
                // 잠시 후 재생 시작
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    player.play()
                }
            }
        }
        
        // 리스트 닫기
        dismiss()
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

/// 개별 피드백 행 뷰
struct FeedbackRowView: View {
    let feedback: FeedbackItem
    let onTap: () -> Void
    let onSeek: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            // 피드백 썸네일 (마크업인 경우 스크린샷 표시)
            Group {
                if feedback.type == .markup,
                   let screenshotData = feedback.videoScreenshot,
                   let screenshot = UIImage(data: screenshotData) {
                    
                    ZStack {
                        // 스크린샷 배경
                        Image(uiImage: screenshot)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        
                        // 마크업 아이콘 오버레이
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Image(systemName: feedback.type.iconName)
                                    .font(.caption)
                                    .foregroundStyle(.white)
                                    .padding(4)
                                    .background(feedback.type.color)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(4)
                    }
                } else {
                    // 기본 아이콘
                    Image(systemName: feedback.type.iconName)
                        .font(.title2)
                        .foregroundStyle(feedback.type.color)
                        .frame(width: 60, height: 60)
                        .background(feedback.type.color.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            
            // 피드백 내용
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(feedback.summary)
                        .font(.headline)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    // 시간 표시
                    Text(formatTime(feedback.videoTimestamp))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color(.systemGray5))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                
                Text(formatDate(feedback.timestamp))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            // 액션 버튼들
            VStack(spacing: 8) {
                // 재생 위치 이동 버튼
                Button {
                    onSeek()
                } label: {
                    Image(systemName: "play.circle")
                        .font(.title3)
                        .foregroundStyle(.blue)
                }
                
                // 상세보기 버튼
                Button {
                    onTap()
                } label: {
                    Image(systemName: "eye.circle")
                        .font(.title3)
                        .foregroundStyle(.green)
                }
                
                // 삭제 버튼
                Button {
                    onDelete()
                } label: {
                    Image(systemName: "trash.circle")
                        .font(.title3)
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    /// 날짜 포맷팅
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    /// 시간 포맷팅
    private func formatTime(_ seconds: Double) -> String {
        let minutes = Int(seconds) / 60
        let remainingSeconds = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

/// 피드백 상세보기 뷰
struct FeedbackDetailView: View {
    let feedback: FeedbackItem
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 피드백 정보 카드
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: feedback.type.iconName)
                                .foregroundStyle(feedback.type.color)
                            Text(feedback.type.displayName)
                                .font(.headline)
                            Spacer()
                            Text(formatTime(feedback.videoTimestamp))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        
                        Text(formatDate(feedback.timestamp))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    // 피드백 내용
                    switch feedback.type {
                    case .text:
                        if let textContent = feedback.textContent {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("피드백 내용")
                                    .font(.headline)
                                
                                Text(textContent)
                                    .font(.body)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(.systemGray6))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        
                    case .markup:
                        VStack(alignment: .leading, spacing: 8) {
                            Text("마크업 내용")
                                .font(.headline)
                            
                            if let markupData = feedback.markupData,
                               let drawing = try? PKDrawing(data: markupData) {
                                
                                // 스크린샷과 마크업을 함께 표시
                                ZStack {
                                    // 배경 스크린샷
                                    if let screenshotData = feedback.videoScreenshot,
                                       let screenshot = UIImage(data: screenshotData) {
                                        Image(uiImage: screenshot)
                                            .resizable()
                                            .scaledToFit()
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                    } else {
                                        Color.white
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                    
                                    // 마크업 오버레이
                                    MarkupPreviewView(
                                        drawing: drawing,
                                        backgroundImage: feedback.videoScreenshot != nil ? UIImage(data: feedback.videoScreenshot!) : nil
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                .frame(height: 300)
                                .shadow(radius: 2)
                                
                            } else {
                                // 스크린샷만 있는 경우
                                if let screenshotData = feedback.videoScreenshot,
                                   let screenshot = UIImage(data: screenshotData) {
                                    Image(uiImage: screenshot)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 300)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .shadow(radius: 2)
                                } else {
                                    Text("마크업을 불러올 수 없습니다")
                                        .foregroundStyle(.secondary)
                                        .frame(height: 100)
                                        .frame(maxWidth: .infinity)
                                        .background(Color(.systemGray6))
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("피드백 상세")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("닫기") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatTime(_ seconds: Double) -> String {
        let minutes = Int(seconds) / 60
        let remainingSeconds = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

/// 마크업 미리보기 뷰
struct MarkupPreviewView: UIViewRepresentable {
    let drawing: PKDrawing
    let backgroundImage: UIImage?
    
    init(drawing: PKDrawing, backgroundImage: UIImage? = nil) {
        self.drawing = drawing
        self.backgroundImage = backgroundImage
    }
    
    func makeUIView(context: Context) -> UIView {
        let containerView = UIView()
        
        // 배경 이미지뷰 추가
        if let backgroundImage = backgroundImage {
            let imageView = UIImageView(image: backgroundImage)
            imageView.contentMode = .scaleAspectFit
            imageView.translatesAutoresizingMaskIntoConstraints = false
            containerView.addSubview(imageView)
            
            NSLayoutConstraint.activate([
                imageView.topAnchor.constraint(equalTo: containerView.topAnchor),
                imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
                imageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
            ])
        }
        
        // 마크업 캔버스 추가
        let canvasView = PKCanvasView()
        canvasView.drawing = drawing
        canvasView.isUserInteractionEnabled = false
        canvasView.backgroundColor = .clear
        canvasView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(canvasView)
        
        NSLayoutConstraint.activate([
            canvasView.topAnchor.constraint(equalTo: containerView.topAnchor),
            canvasView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            canvasView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            canvasView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
        
        return containerView
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        // 캔버스뷰 찾아서 업데이트
        if let canvasView = uiView.subviews.compactMap({ $0 as? PKCanvasView }).first {
            canvasView.drawing = drawing
        }
    }
}

#Preview {
    FeedbackListView(
        feedbackManager: FeedbackManager(),
        player: nil
    )
}
