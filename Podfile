# Uncomment the next line to define a global platform for your project
platform :ios, '10.0'

target 'm-rate-ios' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for m-rate-ios
  pod 'Alamofire'
  
  target 'm-rate-iosTests' do
    inherit! :search_paths
    # Pods for testing
    pod 'OHHTTPStubs/Swift'
    
  end

  target 'm-rate-iosUITests' do
    # Pods for testing
  end
  
  post_install do |installer|
    installer.pods_project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '10.0'
      end
    end
  end
  
end
