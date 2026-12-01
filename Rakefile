AREA512_ROOT = File.dirname(File.expand_path(__FILE__))
MRUBY_ROOT = File.join(AREA512_ROOT, "R2P2-ESP32/components/picoruby-esp32/picoruby")
IDF_BUILD_DIR = File.join(AREA512_ROOT, "build")
IDF_SDKCONFIG = File.join(AREA512_ROOT, "sdkconfig")
IDF_SDKCONFIG_DEFAULTS = File.join(AREA512_ROOT, "sdkconfig.defaults")
IDF_2432S028_SDKCONFIG_DEFAULTS = File.join(AREA512_ROOT, "sdkconfig.defaults.2432s028")
MRUBY_BUILD_CONFIG = File.join(AREA512_ROOT, "components/area512/build_config/area512.rb")
$LOAD_PATH << File.join(MRUBY_ROOT, "lib")

def idf_py(command)
  sh "idf.py #{command}"
end

def idf_cmake_build_dir?
  File.file?(File.join(IDF_BUILD_DIR, "CMakeCache.txt"))
end

def remove_invalid_idf_build_dir
  return unless File.directory?(IDF_BUILD_DIR)
  return if idf_cmake_build_dir?

  rm_rf IDF_BUILD_DIR
end

def remove_idf_sdkconfig
  rm_f IDF_SDKCONFIG
end

# An existing sdkconfig takes precedence over sdkconfig.defaults, so options
# added to the defaults never reach a build directory configured before them.
def remove_sdkconfig_older_than_defaults(
  sdkconfig_path,
  sdkconfig_defaults_paths = [IDF_SDKCONFIG_DEFAULTS]
)
  return unless File.file?(sdkconfig_path)

  sdkconfig_modified_time = File.mtime(sdkconfig_path)

  return if sdkconfig_defaults_paths.all? do |sdkconfig_defaults_path|
    sdkconfig_modified_time >= File.mtime(sdkconfig_defaults_path)
  end

  rm_f sdkconfig_path
end

def build_2432s028_firmware(build_directory_name, revision_option_name)
  remove_sdkconfig_older_than_defaults(
    File.join(IDF_BUILD_DIR, build_directory_name, "sdkconfig"),
    [IDF_SDKCONFIG_DEFAULTS, IDF_2432S028_SDKCONFIG_DEFAULTS]
  )
  idf_py "-B build/#{build_directory_name} -DSDKCONFIG=build/#{build_directory_name}/sdkconfig -DIDF_TARGET=esp32 " \
         "'-DSDKCONFIG_DEFAULTS=sdkconfig.defaults;sdkconfig.defaults.2432s028' " \
         "-DAREA512_CARDPUTER_V11=OFF -DAREA512_EXT_DISPLAY=OFF -DAREA512_CAPTFT_ILI9341=OFF " \
         "-DAREA512_TDECK=OFF -DAREA512_CYD=ON -DAREA512_CYD_2432S028=ON -D#{revision_option_name}=ON build"
end

# load build systems
require "mruby/core_ext"
require "mruby/build"
require "picoruby/build"

# load configuration file. Default to the Area512 config so the top-level
# Rakefile does not fall back to picoruby's build_config/default.rb (which pulls
# in mruby/networking gems that Area512 has removed). CMake passes the same
# MRUBY_CONFIG to the inner picoruby build.
ENV['MRUBY_CONFIG'] ||= MRUBY_BUILD_CONFIG
MRUBY_CONFIG = MRuby::Build.mruby_config_path
load MRUBY_CONFIG

desc "Default task that runs all main tasks"
task :default => :all

desc "Build, flash, and monitor the Cardputer firmware"
task :all => %w[build flash monitor]

desc "Install dependencies and build mruby (first time only)"
task :setup do
  Rake::Task[:deep_clean].invoke
  remove_idf_sdkconfig
  idf_py "set-target esp32s3"
  FileUtils.cd MRUBY_ROOT do
    sh "bundle install"
    sh "rake"
  end
end

desc "Generate the built-in TI database"
task :gendb do
  sh "make gendb"
end

desc "Generate the built-in TI database for the CYD boards"
task :gendb_cyd do
  sh "make gendb-cyd"
end

desc "Build the Cardputer firmware"
task :build => :gendb do
  remove_sdkconfig_older_than_defaults(IDF_SDKCONFIG)
  idf_py "build -DAREA512_CARDPUTER_V11=OFF -DAREA512_EXT_DISPLAY=OFF"
end

namespace :build do
  desc "Build the Cardputer v1.1 firmware"
  task :"v1.1" => :gendb do
    remove_sdkconfig_older_than_defaults(File.join(IDF_BUILD_DIR, "v11/sdkconfig"))
    idf_py "-B build/v11 -DSDKCONFIG=build/v11/sdkconfig " \
           "-DAREA512_CARDPUTER_V11=ON -DAREA512_EXT_DISPLAY=OFF build"
  end

  desc "Build the 320x240 ST7789 display firmware with windows"
  task :tft7789 => :gendb do
    remove_sdkconfig_older_than_defaults(File.join(IDF_BUILD_DIR, "tft7789/sdkconfig"))
    idf_py "-B build/tft7789 -DSDKCONFIG=build/tft7789/sdkconfig " \
           "-DAREA512_CARDPUTER_V11=OFF -DAREA512_EXT_DISPLAY=ON -DAREA512_CAPTFT_ILI9341=OFF build"
  end

  desc "Build the 320x240 ILI9341 display firmware with windows"
  task :tft9341 => :gendb do
    remove_sdkconfig_older_than_defaults(File.join(IDF_BUILD_DIR, "tft9341/sdkconfig"))
    idf_py "-B build/tft9341 -DSDKCONFIG=build/tft9341/sdkconfig " \
           "-DAREA512_CARDPUTER_V11=OFF -DAREA512_EXT_DISPLAY=ON -DAREA512_CAPTFT_ILI9341=ON build"
  end

  desc "Build the T-Deck firmware with windows"
  task :tdeck => :gendb do
    remove_sdkconfig_older_than_defaults(File.join(IDF_BUILD_DIR, "tdeck/sdkconfig"))
    idf_py "-B build/tdeck -DSDKCONFIG=build/tdeck/sdkconfig " \
           "-DAREA512_CARDPUTER_V11=OFF -DAREA512_EXT_DISPLAY=ON -DAREA512_CAPTFT_ILI9341=OFF " \
           "-DAREA512_TDECK=ON build"
  end

  desc "Build the ES3C28P (CYD) firmware with windows and a touch keyboard"
  task :es3c28p => :gendb_cyd do
    remove_sdkconfig_older_than_defaults(File.join(IDF_BUILD_DIR, "es3c28p/sdkconfig"))
    idf_py "-B build/es3c28p -DSDKCONFIG=build/es3c28p/sdkconfig " \
           "-DAREA512_CARDPUTER_V11=OFF -DAREA512_EXT_DISPLAY=OFF -DAREA512_CAPTFT_ILI9341=OFF " \
           "-DAREA512_TDECK=OFF -DAREA512_CYD=ON -DAREA512_CYD_ES3C28P=ON build"
  end

  desc "Build the ESP32-2432S028R (CYD, ILI9341) firmware with windows and a touch keyboard"
  task :"2432s028r" => :gendb_cyd do
    build_2432s028_firmware("2432s028r", "AREA512_CYD_2432S028R")
  end

  desc "Build the ESP32-2432S028Rv2 (CYD, inverted ILI9341) firmware with windows and a touch keyboard"
  task :"2432s028rv2" => :gendb_cyd do
    build_2432s028_firmware("2432s028rv2", "AREA512_CYD_2432S028RV2")
  end

  desc "Build the ESP32-2432S028Rv3 (CYD, ST7789) firmware with windows and a touch keyboard"
  task :"2432s028rv3" => :gendb_cyd do
    build_2432s028_firmware("2432s028rv3", "AREA512_CYD_2432S028RV3")
  end
end

desc "Flash the built firmware"
task :flash do
  sh "idf.py flash"
end

desc "Flash the committed firmware image (no rebuild needed)"
task :flash_firmware do
  fw = File.join(AREA512_ROOT, "firmware")
  image = File.join(fw, "Area512.bin")
  raise "missing firmware image: #{image}" unless File.file?(image)

  port = ENV["ESPPORT"] ? "-p #{ENV['ESPPORT']} " : ""
  sh "esptool.py #{port}-c esp32s3 -b 460800 write_flash " \
     "--flash_mode dio --flash_size 8MB --flash_freq 80m 0x0 #{image}"
end

desc "Merge freshly built binaries into firmware/"
task :save_firmware do
  sh "make save-firmware"
end

desc "Erase factory partition and flash firmware binary"
task :flash_factory do
  sh "esptool.py -b 460800 erase_region 0x10000 0x600000"
  sh "esptool.py -b 460800 write_flash 0x10000 build/Area512.bin"
end

desc "Monitor ESP32 serial output"
task :monitor do
  sh "idf.py monitor"
end

desc "Clean build artifacts"
task :clean do
  remove_invalid_idf_build_dir
  idf_py "clean" if idf_cmake_build_dir?
  FileUtils.cd MRUBY_ROOT do
    sh "MRUBY_CONFIG=#{MRUBY_BUILD_CONFIG} rake clean"
  end
end

desc "Perform deep clean including ESP32 build repos"
task :deep_clean => %w[clean] do
  idf_py "fullclean" if idf_cmake_build_dir?
  rm_rf File.join(MRUBY_ROOT, "build/repos/esp32")
end
