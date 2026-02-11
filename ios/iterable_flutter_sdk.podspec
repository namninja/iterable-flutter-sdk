Pod::Spec.new do |s|
  s.name             = 'iterable_flutter_sdk'
  s.version          = '0.1.0'
  s.summary          = 'Flutter plugin for Iterable iOS SDK'
  s.description      = <<-DESC
A Flutter plugin that wraps the Iterable iOS SDK for push notifications, in-app messages, and event tracking.
                       DESC
  s.homepage         = 'https://github.com/Iterable/iterable-flutter-sdk'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Iterable' => 'support@iterable.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.dependency 'Iterable-iOS-SDK', '~> 6.6.3'
  s.platform = :ios, '13.4'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
