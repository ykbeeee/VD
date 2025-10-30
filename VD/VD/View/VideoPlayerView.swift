
//
//  VideoMarkupApp.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import SwiftUI
import AVKit
import CoreMedia

/// 피드백 기능이 포함된 비디오 플레이어 뷰
struct VideoPlayerView: View {
    /// 재생할 비디오 파일의 URL
    let url: URL
    
    /// 피드백 관리자
    @State private var feedbackManager = FeedbackManager()
    
    /// 마크업 모드 활성화 여부
    @State private var showMarkupMode = false
    
    /// 텍스트 피드백 입력 모드 활성화 여부
    @State private var showTextInput = false
    
    /// 피드백 리스트 표시 여부
    @State private var showFeedbackList = false
    
    /// 텍스트 입력 내용
    @State private var textInput = ""
    
    /// 현재 비디오 재생 시간
    @State private var currentTime: Double = 0
    
    /// 캡처된 비디오 스크린샷
    @State private var capturedScreenshot: UIImage?
    
    /// AVPlayer 인스턴스
    @State private var player: AVPlayer?
    
    var body: some View {
        ZStack {
            // 메인 비디오 플레이어
            if let player = player {
                VideoPlayer(player: player)
                    .onAppear {
                        startTimeObserver()
                    }
                    .onDisappear {
                        player.pause()
                    }
            }
            
            // 피드백 버튼들 (하단)
            VStack {
                Spacer()
                
                HStack(spacing: 20) {
                    // 마크업 피드백 버튼
                    Button {
                        Task {
                            // 현재 비디오 프레임 캡처
                            if let screenshot = await VideoScreenshotCapture.captureScreenshot(from: player!) {
                                // 메인 스레드에서 UI 업데이트
                                await MainActor.run {
                                    capturedScreenshot = screenshot
                                    showMarkupMode = true
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "scribble.variable")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(Color.red)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                    
                    // 텍스트 피드백 버튼
                    Button {
                        showTextInput = true
                    } label: {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(Color.blue)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                    
                    // 피드백 리스트 버튼
                    Button {
                        showFeedbackList = true
                    } label: {
                        ZStack {
                            Image(systemName: "list.clipboard")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundStyle(.white)
                            
                            // 피드백 개수 표시
                            if !feedbackManager.feedbacks.isEmpty {
                                Text("\(feedbackManager.feedbacks.count)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.green)
                                    .padding(4)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .offset(x: 15, y: -15)
                            }
                        }
                        .frame(width: 56, height: 56)
                        .background(Color.green)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                }
                .padding(.bottom, 100) // 비디오 컨트롤과 겹치지 않게 여백 조정
            }
        }
        .onAppear {
            setupPlayer()
        }
        // 마크업 모드 모달
        .fullScreenCover(isPresented: $showMarkupMode) {
            MarkupFeedbackView(
                videoTime: currentTime,
                feedbackManager: feedbackManager,
                backgroundImage: capturedScreenshot,
                onDismiss: { showMarkupMode = false }
            )
        }
        // 텍스트 입력 시트
        .sheet(isPresented: $showTextInput) {
            TextFeedbackView(
                videoTime: currentTime,
                feedbackManager: feedbackManager
            )
        }
        // 피드백 리스트 시트
        .sheet(isPresented: $showFeedbackList) {
            FeedbackListView(
                feedbackManager: feedbackManager,
                player: player
            )
        }
    }
    
    /// AVPlayer 설정
    private func setupPlayer() {
        player = AVPlayer(url: url)
    }
    
    /// 비디오 재생 시간 관찰자 설정
    private func startTimeObserver() {
        guard let player = player else { return }
        
        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
            currentTime = time.seconds
        }
    }
}
