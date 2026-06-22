module Ruboto
  module Util
    module Update
      module JrubyRepack
        module ExcludedPackages

          # JRuby 10.x core jar trim list.
          #noinspection RubyLiteralArrayInspection
          V10 = [
              'META-INF',
              'com/headius/options/example',
              'com/kenai/constantine',
              'com/kenai/jffi',
              'com/kenai/jnr/x86asm',
              'com/martiansoftware',
              'jni',
              'jnr/constants/platform/darwin',
              'jnr/constants/platform/fake',
              'jnr/constants/platform/freebsd',
              'jnr/constants/platform/openbsd',
              'jnr/ffi/annotations',
              'jnr/ffi/byref',
              'jnr/ffi/mapper',
              'jnr/ffi/provider',
              'jnr/ffi/util',
              'jnr/ffi/Struct$*',
              'jnr/ffi/types',
              'jnr/posix/Aix*',
              'jnr/posix/FreeBSD*',
              'jnr/posix/MacOS*',
              'jnr/posix/OpenBSD*',
              'jnr/x86asm',
              'org/jruby/ant',
              'org/jruby/embed/bsf',
              'org/jruby/embed/jsr223',
              'org/jruby/embed/osgi',
              'org/jruby/ext/ffi/Enums*',
              'org/jruby/javasupport/bsf',
          ].freeze

          # JRuby 9.2.x core jar trim list.
          #noinspection RubyLiteralArrayInspection
          V9_2 = [

              # FIXME(uwe): Exclude these packages?
              # '**/*Darwin*',
              # '**/*Solaris*',
              # '**/*windows*',
              # '**/*Windows*',
              # EMXIF

              'META-INF',
              # 'com/headius',
              # 'com/headius/invokebinder',
              'com/headius/options/example',
              'com/kenai/constantine',
              'com/kenai/jffi',
              'com/kenai/jnr/x86asm',
              'com/martiansoftware',
              'jni',
              'jnr/constants/platform/darwin',
              'jnr/constants/platform/fake',
              'jnr/constants/platform/freebsd',
              'jnr/constants/platform/openbsd',
              # 'jnr/enxio',
              'jnr/ffi/annotations',
              'jnr/ffi/byref',
              'jnr/ffi/mapper',
              'jnr/ffi/provider',
              'jnr/ffi/util',
              'jnr/ffi/Struct$*',
              'jnr/ffi/types',
              # 'jnr/netdb',
              'jnr/posix/Aix*',
              'jnr/posix/FreeBSD*',
              'jnr/posix/MacOS*',
              'jnr/posix/OpenBSD*',
              'jnr/x86asm',
              'org/jruby/ant',
              # 'org/jruby/compiler',      # Needed for initialization, but should not be necessary
              # 'org/jruby/compiler/impl', # Needed for initialization, but should not be necessary
              'org/jruby/embed/bsf',
              'org/jruby/embed/jsr223',
              'org/jruby/embed/osgi',
              'org/jruby/ext/ffi/Enums*',
              # 'org/jruby/ext/tracepoint',
              'org/jruby/javasupport/bsf',
              # 'org/jruby/management', # should be excluded
              # 'org/jruby/runtime/invokedynamic', # Should be excluded
              # 'org/jruby/runtime/opto',              # What is this?
              # 'org/jruby/runtime/opto/OptoFactory*', # What is this?
          ].freeze

          # JRuby 9.1.11+ (pre-9.2) core jar trim list. Same content as V9_2
          # today but kept separate so we can diverge if needed.
          #noinspection RubyLiteralArrayInspection
          V9_1_11 = [

              # FIXME(uwe): Exclude these packages?
              # '**/*Darwin*',
              # '**/*Solaris*',
              # '**/*windows*',
              # '**/*Windows*',
              # EMXIF

              'META-INF',
              # 'com/headius',
              # 'com/headius/invokebinder',
              'com/headius/options/example',
              'com/kenai/constantine',
              'com/kenai/jffi',
              'com/kenai/jnr/x86asm',
              'com/martiansoftware',
              'jni',
              'jnr/constants/platform/darwin',
              'jnr/constants/platform/fake',
              'jnr/constants/platform/freebsd',
              'jnr/constants/platform/openbsd',
              # 'jnr/enxio',
              'jnr/ffi/annotations',
              'jnr/ffi/byref',
              'jnr/ffi/mapper',
              'jnr/ffi/provider',
              'jnr/ffi/util',
              'jnr/ffi/Struct$*',
              'jnr/ffi/types',
              # 'jnr/netdb',
              'jnr/posix/Aix*',
              'jnr/posix/FreeBSD*',
              'jnr/posix/MacOS*',
              'jnr/posix/OpenBSD*',
              'jnr/x86asm',
              'org/jruby/ant',
              # 'org/jruby/compiler',      # Needed for initialization, but should not be necessary
              # 'org/jruby/compiler/impl', # Needed for initialization, but should not be necessary
              'org/jruby/embed/bsf',
              'org/jruby/embed/jsr223',
              'org/jruby/embed/osgi',
              'org/jruby/ext/ffi/Enums*',
              # 'org/jruby/ext/tracepoint',
              'org/jruby/javasupport/bsf',
              # 'org/jruby/management', # should be excluded
              # 'org/jruby/runtime/invokedynamic', # Should be excluded
              # 'org/jruby/runtime/opto',              # What is this?
              # 'org/jruby/runtime/opto/OptoFactory*', # What is this?
          ].freeze

          # dx.jar trim list.
          #noinspection RubyLiteralArrayInspection
          DX = [
              'com/android/dx/command',
              # 'com/android/dx/ssa', # Tests run OK without this package, but we may loose some optimizations.
              'junit',
          ].freeze

        end
      end
    end
  end
end
