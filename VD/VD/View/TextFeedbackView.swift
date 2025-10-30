//
//  TextFeedbackView.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import SwiftUI

/// 텍스트 피드백을 작성하는 시트 뷰
struct TextFeedbackView: View {
    let videoTime: Double
    let feedbackManager: FeedbackManager
    
    /// 텍스트 입력 내용
    @State private var textContent = ""
    
    /// 시트 닫기를 위한 환경 변수
    @Environment(\.dismiss) private var dismiss
    
    /// 포커스 상태 관리
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 시간 정보 카드
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "clock")
                            .foregroundStyle(.blue)
                        Text("피드백 시간")
                            .font(.headline)
                        Spacer()
                    }
                    
                    HStack {
                        Text(formatTime(videoTime))
                            .font(.title2.monospacedDigit())
                            .fontWeight(.semibold)
                            .foregroundStyle(.blue)
                        Spacer()
                    }
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // 텍스트 입력 영역
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "text.bubble")
                            .foregroundStyle(.primary)
                        Text("피드백 내용")
                            .font(.headline)
                        Spacer()
                    }
                    
                    TextEditor(text: $textContent)
                        .focused($isTextFieldFocused)
                        .font(.body)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .frame(minHeight: 120)
                        .overlay(
                            // 플레이스홀더
                            Group {
                                if textContent.isEmpty {
                                    VStack {
                                        HStack {
                                            Text("여기에 피드백을 입력하세요...")
                                                .foregroundStyle(.secondary)
                                                .padding(.leading, 16)
                                                .padding(.top, 20)
                                            Spacer()
                                        }
                                        Spacer()
                                    }
                                }
                            }
                        )
                }
                
                Spacer()
                
                // 저장 버튼
                Button {
                    saveFeedback()
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("피드백 저장")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
            .navigationTitle("텍스트 피드백")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("취소") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("저장") {
                        saveFeedback()
                    }
                    .fontWeight(.semibold)
                    .disabled(textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            isTextFieldFocused = true
        }
    }
    
    /// 피드백 저장
    private func saveFeedback() {
        let trimmedText = textContent.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }
        
        feedbackManager.addFeedback(
            type: .text,
            videoTime: videoTime,
            textContent: trimmedText
        )
        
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

#Preview {
    TextFeedbackView(
        videoTime: 125.5,
        feedbackManager: FeedbackManager()
    )
}

