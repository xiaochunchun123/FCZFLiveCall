import Foundation
import LiveCommunicationKit
import AVFoundation

/// 来电事件类型
public enum FCZFLiveCallEvent {
    case didAnswer(String)    // 用户接听，参数为 payload
    case didEnd(String)       // 用户挂断，参数为 payload
}

/// LiveCommunicationKit 来电管理器
/// 封装 iOS 18+ LiveCommunicationKit 的来电逻辑
@available(iOS 17.4, *)
public class FCZFLiveCallManager: NSObject, LCProviderDelegate {
    
    public static let shared = FCZFLiveCallManager()
    
    private var provider: LCProvider?
    private var currentCallUUID: UUID?
    private var currentPayload: String = ""
    private var callEndedByAnswer = false
    
    /// 事件回调
    public var onEvent: ((FCZFLiveCallEvent) -> Void)?
    
    private override init() {
        super.init()
        setupProvider()
    }
    
    /// 初始化 LCProvider
    private func setupProvider() {
        let configuration = LCProviderConfiguration()
        configuration.maximumCallGroups = 1
        configuration.maximumCallsPerCallGroup = 1
        configuration.supportsVideo = true
        
        let provider = LCProvider(configuration: configuration)
        provider.setDelegate(self, queue: nil)
        
        self.provider = provider
        print("[FCZFLiveCall] Provider 已初始化")
    }
    
    /// 显示来电界面
    /// - Parameters:
    ///   - callerName: 来电人名称
    ///   - callerId: 来电人 ID
    ///   - hasVideo: 是否视频通话
    ///   - payload: 推送 payload（JSON 字符串）
    public func reportIncomingCall(
        callerName: String,
        callerId: String,
        hasVideo: Bool = false,
        payload: String = ""
    ) {
        currentPayload = payload
        
        let callUUID = UUID()
        currentCallUUID = callUUID
        callEndedByAnswer = false
        
        let update = LCCallUpdate()
        update.localizedCallerName = callerName
        update.hasVideo = hasVideo
        
        let handle = LCHandle(type: .generic, value: callerId)
        update.remoteHandle = handle
        
        provider?.reportNewIncomingCall(with: callUUID, update: update) { error in
            if let error = error {
                print("[FCZFLiveCall] 来电显示失败: \(error.localizedDescription)")
            } else {
                print("[FCZFLiveCall] 来电已显示: \(callerName)")
            }
        }
    }
    
    /// 结束当前通话
    public func endCall() {
        guard let uuid = currentCallUUID else { return }
        callEndedByAnswer = true
        
        provider?.reportCall(with: uuid, endedAt: Date(), reason: .ended)
        currentCallUUID = nil
        print("[FCZFLiveCall] 通话已结束")
    }
    
    /// 获取当前是否有活跃通话
    public var hasActiveCall: Bool {
        return currentCallUUID != nil
    }
    
    // MARK: - LCProviderDelegate
    
    public func providerDidReset(_ provider: LCProvider) {
        print("[FCZFLiveCall] Provider 已重置")
        currentCallUUID = nil
        callEndedByAnswer = false
    }
    
    public func provider(_ provider: LCProvider, perform action: LCAnswerCallAction) {
        print("[FCZFLiveCall] 用户接听: \(action.callUUID)")
        action.fulfill()
        
        // 通知上层
        onEvent?(.didAnswer(currentPayload))
        
        // 接听后自动结束 LCK 通话（VR 带看不是真正的电话通话）
        endCall()
    }
    
    public func provider(_ provider: LCProvider, perform action: LCEndCallAction) {
        print("[FCZFLiveCall] 用户挂断: \(action.callUUID)")
        action.fulfill()
        
        // 如果不是接听后自动结束的，通知上层
        if !callEndedByAnswer {
            onEvent?(.didEnd(currentPayload))
        }
        
        callEndedByAnswer = false
        currentCallUUID = nil
    }
    
    public func provider(_ provider: LCProvider, didActivate audioSession: AVAudioSession) {
        print("[FCZFLiveCall] 音频会话已激活")
    }
    
    public func provider(_ provider: LCProvider, didDeactivate audioSession: AVAudioSession) {
        print("[FCZFLiveCall] 音频会话已停用")
    }
}
