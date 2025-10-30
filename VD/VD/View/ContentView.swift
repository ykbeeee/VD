//
//  Untitled 2.swift
//  iPhoneDrawingTest2
//
//  Created by Libby on 10/28/25.
//

import SwiftUI
import PencilKit // Apple Pencil 및 손가락 그리기 기능을 위한 프레임워크
import PhotosUI // 사진 및 비디오 선택 기능을 위한 프레임워크
import UniformTypeIdentifiers // 파일 타입 식별을 위한 프레임워크

/// 메인 콘텐츠 뷰 - 텍스트 편집, 그리기, 미디어 관리 기능을 제공
struct ContentView: View {
    // MARK: - State Properties
    /// 텍스트 편집기에서 사용하는 텍스트 내용
    @State private var text: String = ""
    
    /// 그리기 모드 활성화 여부
    @State private var isDrawingMode: Bool = false
    
    /// PencilKit 그리기 데이터
    @State private var drawing: PKDrawing = PKDrawing()
    
    /// 미디어 아이템들(이미지, 비디오)을 저장하는 배열
    @State private var mediaItems: [MediaItem] = []
    
    /// PhotosPicker에서 선택된 사진/비디오 아이템
    @State private var selectedPhotoItem: PhotosPickerItem?

    // MARK: - Body
    var body: some View {
        ZStack {
            // 시스템 배경색으로 전체 배경 설정
            Color(.systemBackground)
                .ignoresSafeArea()

            // 메인 콘텐츠를 스크롤 가능하게 배치
            ScrollView {
                VStack(spacing: 16) {
                    // 텍스트 편집기
                    TextEditor(text: $text)
                        .frame(minHeight: 200) // 최소 높이 설정
                        .scrollDisabled(true) // 스크롤 비활성화 (외부 ScrollView 사용)
                        .background(Color.clear)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .allowsHitTesting(!isDrawingMode) // 그리기 모드일 때 텍스트 편집 비활성화
                    
                    // 미디어 아이템들을 순회하며 표시
                    ForEach(mediaItems) { item in
                        MediaItemView(item: item) {
                            // 아이템 삭제 클로저
                            mediaItems.removeAll { $0.id == item.id }
                        }
                    }
                }
                .padding()
            }
            .ignoresSafeArea(.keyboard) // 키보드 영역은 무시
            
            // 그리기 모드일 때만 PencilCanvasView 표시
            if isDrawingMode {
                PencilCanvasView(drawing: $drawing)
                    .ignoresSafeArea()
                    .transition(.opacity) // 페이드 인/아웃 애니메이션
            }
            
            // 하단 버튼들 (비디오 업로드, 그리기 모드 토글)
            VStack {
                Spacer() // 버튼들을 하단으로 밀어내기
                HStack {
                    // 비디오 업로드 버튼 (그리기 모드가 아닐 때만 표시)
                    if !isDrawingMode {
                        PhotosPicker(selection: $selectedPhotoItem, matching: .any(of: [.images, .videos])) {
                            Image(systemName: "video.fill")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundStyle(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.green)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                        }
                        .padding(.leading, 40) // 왼쪽 여백
                    }
                    
                    Spacer() // 버튼들 사이의 공간
                    
                    // 그리기 모드 토글 버튼 (펜 아이콘)
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isDrawingMode.toggle()
                        }
                    } label: {
                        Image(systemName: "pencil.tip")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(Color.blue)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                    .padding(.trailing, 40) // 오른쪽 여백
                }
                .padding(.bottom, 40) // 하단 여백
            }
        }
        // 선택된 사진/비디오 아이템 변경 감지
        .onChange(of: selectedPhotoItem) { oldValue, newValue in
            Task {
                if let newValue {
                    await loadMedia(from: newValue)
                }
            }
        }
    }
    
    // MARK: - Private Methods
    
    /// PhotosPicker에서 선택된 미디어 아이템을 로드하는 비동기 함수
    /// - Parameter item: 선택된 PhotosPicker 아이템
    private func loadMedia(from item: PhotosPickerItem) async {
        // 비디오 타입 확인 및 로드
        if item.supportedContentTypes.contains(where: { $0.conforms(to: .movie) }) {
            if let movie = try? await item.loadTransferable(type: VideoPickerTransferable.self) {
                await MainActor.run {
                    withAnimation {
                        mediaItems.append(MediaItem(videoURL: movie.url))
                    }
                }
            }
        } else {
            // 이미지 타입 로드
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                await MainActor.run {
                    withAnimation {
                        mediaItems.append(MediaItem(image: image))
                    }
                }
            }
        }
        // 선택된 아이템 초기화
        selectedPhotoItem = nil
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
