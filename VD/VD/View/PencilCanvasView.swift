//
//  PencilCanvasView.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import SwiftUI
import PencilKit // Apple Pencil 및 손가락 그리기 기능
import PhotosUI

/// UIKit의 PKCanvasView를 SwiftUI에서 사용하기 위한 UIViewRepresentable 래퍼
struct PencilCanvasView: UIViewRepresentable {
    /// 그리기 데이터를 바인딩으로 연결
    @Binding var drawing: PKDrawing

    /// PKCanvasView의 델리게이트 역할을 하는 코디네이터 클래스
    /// 그리기 변경 사항을 SwiftUI로 전달하는 역할
    class Coordinator: NSObject, PKCanvasViewDelegate {
        /// 부모 뷰에 대한 참조
        var parent: PencilCanvasView
        
        /// 코디네이터 초기화
        /// - Parameter parent: 부모 PencilCanvasView
        init(_ parent: PencilCanvasView) {
            self.parent = parent
        }
        
        /// PKCanvasView에서 그리기가 변경될 때 호출되는 델리게이트 메서드
        /// - Parameter canvasView: 변경된 캔버스 뷰
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            parent.drawing = canvasView.drawing
        }
    }

    /// UIViewRepresentable 요구사항: 코디네이터 생성
    /// - Returns: 새로운 Coordinator 인스턴스
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    /// UIViewRepresentable 요구사항: UIKit 뷰 생성
    /// - Parameter context: SwiftUI 컨텍스트
    /// - Returns: 구성된 PKCanvasView
    func makeUIView(context: Context) -> PKCanvasView {
            let canvasView = PKCanvasView()
            canvasView.drawing = drawing // 초기 그리기 데이터 설정
            canvasView.delegate = context.coordinator // 델리게이트 설정
            canvasView.isOpaque = false // 투명 배경 설정
            canvasView.backgroundColor = .clear // 배경색을 투명하게
            canvasView.drawingPolicy = .anyInput  // 손가락과 Apple Pencil 모두 사용 가능
            canvasView.tool = PKInkingTool(.pen, color: .label, width: 5) // 기본 펜 도구 설정
            return canvasView
        }

    /// UIViewRepresentable 요구사항: UIKit 뷰 업데이트
    /// - Parameters:
    ///   - uiView: 업데이트할 PKCanvasView
    ///   - context: SwiftUI 컨텍스트
    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        // 바인딩된 그리기 데이터가 변경되었을 때만 업데이트
        if uiView.drawing != drawing {
            uiView.drawing = drawing
        }
    }
}

