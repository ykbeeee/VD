//
//  MediaItemView.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import SwiftUI

/// 개별 미디어 아이템(이미지 또는 비디오)을 표시하는 뷰
struct MediaItemView: View {
    /// 표시할 미디어 아이템
    let item: MediaItem
    
    /// 삭제 버튼을 눌렀을 때 실행될 클로저
    let onDelete: () -> Void
    
    var body: some View {
        Group {
            // 이미지 타입인 경우
            if let image = item.image {
                Image(uiImage: image)
                    .resizable() // 크기 조절 가능
                    .scaledToFit() // 비율을 유지하며 맞춤
                    .frame(maxWidth: .infinity) // 최대 너비 설정
                    .cornerRadius(8) // 모서리 둥글게
            }
            // 비디오 타입인 경우
            else if let videoURL = item.videoURL {
                VideoPlayerView(url: videoURL)
                    .frame(height: 300) // 비디오 플레이어 높이 설정
                    .cornerRadius(8) // 모서리 둥글게
            }
        }
        // 길게 누르면 나타나는 컨텍스트 메뉴
        .contextMenu {
            Button(role: .destructive) { // 위험한 작업임을 나타내는 역할
                withAnimation {
                    onDelete() // 삭제 클로저 실행
                }
            } label: {
                Label("삭제", systemImage: "trash")
            }
        }
    }
}
