Pod::Spec.new do |s|
  s.name             = 'FCZFLiveCall'
  s.version          = '0.1.0'
  s.summary          = 'LiveCommunicationKit wrapper for 房超智服 VoIP call UI'
  s.description      = 'Encapsulates iOS 18+ LiveCommunicationKit incoming call logic for uni-app UTS plugins'
  s.homepage         = 'https://github.com/xiaochunchun123/FCZFLiveCall'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Bob' => 'bob@example.com' }
  s.source           = { :git => 'https://github.com/xiaochunchun123/FCZFLiveCall.git', :tag => s.version.to_s }
  s.ios.deployment_target = '17.4'
  s.swift_version = '5.0'
  s.source_files = '*.swift'
  s.frameworks = 'LiveCommunicationKit', 'AVFoundation'
end
