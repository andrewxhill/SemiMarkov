Pod::Spec.new do |s|
  s.platform = :ios
  s.ios.deployment_target = '10.0'
  s.name = "SemiMarkov"
  s.summary = "A sketch-based semi-Markov learner with approximate duration estimation"
  s.version = "0.1.0"
  s.license = { :type => "MIT", :file => "LICENSE" }
  s.author = { "Andrew Hill" => "andrew@set.gl" }
  s.homepage = "http://set.gl"
  s.source = { :git => "git@gitlab.com:weareset/SemiMarkov.git", :tag => "#{s.version}"}
  s.dependency 'RealmSwift'
  s.dependency 'StreamHist'
  s.requires_arc = true
  s.source_files = "SemiMarkov/**/*.{swift}"
end
