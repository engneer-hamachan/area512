MRuby::Gem::Specification.new('picoruby-area512-keyboard') do |spec|
  spec.license = 'MIT'
  spec.author  = 'hamachan'
  spec.summary = 'Whether a key of the onboard keyboard is held down, for Area512'

  spec.cc.include_paths << "#{spec.dir}/../../../area512_hal/include"
end
