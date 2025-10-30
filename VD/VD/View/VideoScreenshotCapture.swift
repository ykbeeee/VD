//
//  VideoScreenshotCapture.swift
//  VD
//
//  Created by Libby on 10/31/25.
//

import AVFoundation
import UIKit
import CoreMedia

/// 비디오 스크린샷 캡처를 위한 유틸리티 클래스
class VideoScreenshotCapture {
    
    /// AVPlayer에서 현재 프레임의 스크린샷을 캡처합니다
    /// - Parameter player: 스크린샷을 캡처할 AVPlayer
    /// - Returns: 캡처된 이미지 (실패시 nil)
    static func captureScreenshot(from player: AVPlayer) async -> UIImage? {
        guard let playerItem = player.currentItem else { return nil }
        
        let asset = playerItem.asset
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        imageGenerator.requestedTimeToleranceAfter = .zero
        imageGenerator.requestedTimeToleranceBefore = .zero
        
        // 현재 재생 시간 가져오기
        let currentTime = player.currentTime()
        
        return await withCheckedContinuation { continuation in
            imageGenerator.generateCGImageAsynchronously(for: currentTime) { cgImage, actualTime, error in
                if let error = error {
                    print("스크린샷 캡처 실패: \(error.localizedDescription)")
                    continuation.resume(returning: nil)
                } else if let cgImage = cgImage {
                    continuation.resume(returning: UIImage(cgImage: cgImage))
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
    }
    
    /// 특정 시간의 비디오 프레임을 캡처합니다
    /// - Parameters:
    ///   - asset: 비디오 에셋
    ///   - time: 캡처할 시간
    /// - Returns: 캡처된 이미지 (실패시 nil)
    static func captureScreenshot(from asset: AVAsset, at time: CMTime) async -> UIImage? {
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        imageGenerator.requestedTimeToleranceAfter = .zero
        imageGenerator.requestedTimeToleranceBefore = .zero
        
        return await withCheckedContinuation { continuation in
            imageGenerator.generateCGImageAsynchronously(for: time) { cgImage, actualTime, error in
                if let error = error {
                    print("스크린샷 캡처 실패: \(error.localizedDescription)")
                    continuation.resume(returning: nil)
                } else if let cgImage = cgImage {
                    continuation.resume(returning: UIImage(cgImage: cgImage))
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
    }
    
    /// URL로부터 비디오의 특정 시간 스크린샷을 캡처합니다
    /// - Parameters:
    ///   - url: 비디오 파일 URL
    ///   - timeInSeconds: 캡처할 시간 (초)
    /// - Returns: 캡처된 이미지 (실패시 nil)
    static func captureScreenshot(from url: URL, at timeInSeconds: Double) async -> UIImage? {
        let asset = AVURLAsset(url: url)
        let time = CMTime(seconds: timeInSeconds, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        return await captureScreenshot(from: asset, at: time)
    }
}
