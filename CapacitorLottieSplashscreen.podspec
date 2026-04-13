Pod::Spec.new do |s|
  s.name = 'CapacitorLottieSplashscreen'
  s.version = '0.0.1'
  s.summary = 'Capacitor plugin for Lottie splash screens.'
  s.license = 'MIT'
  s.homepage = 'https://github.com/azerty/capacitor-lottie-splashscreen'
  s.author = 'azerty'
  s.source = { :git => 'https://github.com/azerty/capacitor-lottie-splashscreen.git', :tag => s.version.to_s }
  s.source_files = 'ios/Sources/**/*.{swift,h,m,c,cc,mm,cpp}'
  s.ios.deployment_target  = '13.0'
  s.dependency 'Capacitor'
  s.dependency 'lottie-ios', '~> 4.5'
  s.swift_version = '5.9'
end
