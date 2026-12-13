# Area512 build config: Cardputer (ESP32-S3, no PSRAM), femtoruby (mrubyc) VM only.
require_relative 'cyd_ti_database'

cyd_ti_generated_directory = ENV['AREA512_CYD_TI_GENERATED_DIR']

# Build names match LIBMRUBY_PATH in CMakeLists.txt.
build_name =
  if ENV['AREA512_TDECK'] == 'ON'
    "esp32-femtoruby-tdeck"
  elsif ENV['AREA512_CYD_2432S028'] == 'ON'
    "esp32-femtoruby-cyd-2432s028"
  elsif ENV['AREA512_CYD'] == 'ON'
    "esp32-femtoruby-cyd"
  elsif ENV['AREA512_EXT_DISPLAY'] == 'ON'
    "esp32-femtoruby-captft"
  else
    "esp32-femtoruby"
  end
MRuby::CrossBuild.new(build_name) do |conf|
  conf.toolchain("gcc")

  conf.cc.command = "xtensa-#{ENV['CONFIG_IDF_TARGET']}-elf-gcc"
  conf.linker.command = "xtensa-#{ENV['CONFIG_IDF_TARGET']}-elf-ld"
  conf.archiver.command = "xtensa-#{ENV['CONFIG_IDF_TARGET']}-elf-ar"

  conf.cc.host_command = "gcc"
  conf.cc.flags << "-Wall"
  conf.cc.flags << "-Wno-format"
  conf.cc.flags << "-Wno-unused-function"
  conf.cc.flags << "-Wno-maybe-uninitialized"
  conf.cc.flags << "-mlongcalls"

  conf.cc.defines << "MRBC_TICK_UNIT=10"
  conf.cc.defines << "MRBC_TIMESLICE_TICK_COUNT=1"
  conf.cc.defines << "MRBC_USE_FLOAT=2"
  conf.cc.defines << "MRBC_CONVERT_CRLF=1"
  conf.cc.defines << "ESP32_PLATFORM"
  conf.cc.defines << "PICORB_INT64"
  conf.cc.defines << "NDEBUG"
  conf.cc.defines << "MAX_SYMBOLS_COUNT=2000"
  conf.cc.defines << "TI_ARENA_SIZE=24576"
  conf.cc.defines << "AREA512_EXT_DISPLAY" if ENV['AREA512_EXT_DISPLAY'] == 'ON'
  conf.cc.defines << "AREA512_INTERNAL_DISPLAY" if ENV['AREA512_EXT_DISPLAY'] == 'ON' && ENV['AREA512_TDECK'] != 'ON'
  conf.cc.defines << "AREA512_CYD" if ENV['AREA512_CYD'] == 'ON'
  conf.cc.defines << "AREA512_CYD_2432S028" if ENV['AREA512_CYD_2432S028'] == 'ON'
  conf.femtoruby(alloc_libc: false)

  # Pristine gems from ./R2P2-ESP32; the build root stays the Area512 tree.
  pure = File.expand_path('../../../R2P2-ESP32/components/picoruby-esp32/picoruby/mrbgems', __dir__)

  conf.gem gemdir: File.join(pure, 'mruby-compiler2')

  # machine/mrubyc/io-console must stay version-matched as a set; the esp32
  # machine port is kept in area512/ports/machine_port.c.
  conf.gem gemdir: File.join(pure, 'picoruby-machine')
  conf.gem gemdir: File.join(pure, 'picoruby-mrubyc')
  conf.gem gemdir: File.join(pure, 'picoruby-io-console')

  # require first so Kernel#require is defined early.
  conf.gem gemdir: File.join(pure, 'picoruby-require')

  # picoruby-require hard-depends on vfs/littlefs on non-POSIX builds; these
  # empty shims shadow them so no flash FS code enters the build. File/Dir
  # come from picoruby-area512-sdfat (SD/FAT via esp_vfs) instead.
  conf.gem gemdir: File.expand_path('../mrbgems/stubs/picoruby-vfs', __dir__)
  conf.gem gemdir: File.expand_path('../mrbgems/stubs/picoruby-littlefs', __dir__)

  conf.gem gemdir: File.join(pure, 'picoruby-picorubyvm')
  conf.gem gemdir: File.join(pure, 'picoruby-time')
  conf.gem gemdir: File.join(pure, 'picoruby-watchdog')
  conf.gem gemdir: File.join(pure, 'picoruby-env')
  conf.gem gemdir: File.join(pure, 'picoruby-gpio')
  conf.gem gemdir: File.join(pure, 'picoruby-metaprog')

  # Runtime: edit Ruby files with vim and run them in an isolated mruby/c VM.
  conf.gem gemdir: File.join(pure, 'picoruby-sandbox')
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-sandbox', __dir__)

  # Separate from Sandbox: the Sandbox compile path leaks heap per compile.
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-compile', __dir__)

  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-micropython', __dir__)

  # Native C editor replacing upstream vim/editor; still required as "vim".
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-ti', __dir__) do |spec|
    if cyd_ti_generated_directory
      use_cyd_ti_database(spec, "#{cyd_ti_generated_directory}/picoruby")
    end
  end

  conf.gem gemdir: File.expand_path('../mrbgems/micropython-ti', __dir__) do |spec|
    if cyd_ti_generated_directory
      use_cyd_ti_database(spec, "#{cyd_ti_generated_directory}/micropython")
    end
  end

  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-edit', __dir__)

  # Console/HAL C helpers: Cardputer keyboard (I2C) and battery ADC status.
  # Not exposed as user-app peripherals.
  conf.gem gemdir: File.join(pure, 'picoruby-rng')
  conf.gem gemdir: File.join(pure, 'picoruby-i2c')
  conf.gem gemdir: File.join(pure, 'picoruby-adc')

  conf.gem gemdir: File.join(pure, 'picoruby-spi')

  # Flicker-free text drawing (Sprite) for the launcher and small apps.
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-sprite', __dir__)
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-quaternary-sprite', __dir__)

  # Themed UI widgets shared by storage applications.
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-widget', __dir__)

  if ENV['AREA512_CYD'] == 'ON'
    conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-touch', __dir__)
  else
    conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-keyboard', __dir__)
  end

  # Dot image format (.a5d) and its native (C) editor, launched from the filer.
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-dot', __dir__)

  # On-screen console: mirrors app stdout (puts) and run errors to the screen.
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-console', __dir__)

  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-repl', __dir__)

  # Native (C) framed-console file browser. Keeps the per-frame rendering and
  # input loop out of the mruby/c heap to avoid fragmentation as it grows.
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-filer', __dir__)

  # microSD (FAT over SPI). Mounts at /sdcard via ESP-IDF's
  # esp_vfs_fat_sdspi_mount (hardware init lives in area512_hal/area512_sd.c);
  # also provides the minimal libc-backed File/Dir and the seed restore.
  conf.gem gemdir: File.expand_path('../mrbgems/picoruby-area512-sdfat', __dir__)
end
