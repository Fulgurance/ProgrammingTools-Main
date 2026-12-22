class Target < ISM::Software

    def download
        super

        if option(name: "Pass1") || option(name: "Pass3")
            downloadAddition(software: "@BaseLibraries-Main:Mpfr")
            downloadAddition(software: "@BaseLibraries-Main:Gmp")
            downloadAddition(software: "@BaseLibraries-Main:Mpc")
        end
    end

    def prepare
        @buildDirectory = true
        super

        if option(name: "Pass1") || option(name: "Pass3")
            mpfrVersion = "#{softwareVersion(fullName: "@BaseLibraries-Main:Mpfr")}"
            gmpVersion = "#{softwareVersion(fullName: "@BaseLibraries-Main:Gmp")}"
            mpcVersion = "#{softwareVersion(fullName: "@BaseLibraries-Main:Mpc")}"

            moveFile(   path: "#{workPath}/Mpfr-#{mpfrVersion}",
                        newPath: "#{sourcePath}/mpfr")

            moveFile(   path: "#{workPath}/Gmp-#{gmpVersion}",
                        newPath: "#{sourcePath}/gmp")

            moveFile(   path: "#{workPath}/Mpc-#{mpcVersion}",
                        newPath: "#{sourcePath}/mpc")
        end

        if architecture(architecture: "x86_64")
            if option(name: "Pass1") || option(name: "Pass3")
                if option(name: "32Bits")
                    replaceMatchingFileLine(  path:       "#{sourcePath}/gcc/config/i386/t-linux64",
                                                text:       "MULTILIB_OSDIRNAMES+= m32=",
                                                newLine:    "MULTILIB_OSDIRNAMES+= m32=../lib32$(call if_multiarch,:i386-linux-gnu)")
                end
            else
                if !option(name: "Pass2")
                    if option(name: "32Bits")
                        replaceMatchingFileLine(  path:       "#{sourcePath}/gcc/config/i386/t-linux64",
                                                    text:       "MULTILIB_OSDIRNAMES+= m32=",
                                                    newLine:    "MULTILIB_OSDIRNAMES+= m32=../lib32$(call if_multiarch,:i386-linux-gnu)")
                    end
                end
            end
        end

        if option(name: "Pass3")
            replaceFileTextAtLine(path:       "#{sourcePath}/libgcc/Makefile.in",
                                        text:       "@thread_header@",
                                        newText:    "gthr-posix.h",
                                        lineNumber: 52)

            replaceFileTextAtLine(path:       "#{sourcePath}/libstdc++-v3/include/Makefile.in",
                                        text:       "@thread_header@",
                                        newText:    "gthr-posix.h",
                                        lineNumber: 348)
        end
    end
    
    def configure
        super

        if option(name: "Multilib") && !option(name: "Pass2")
            multilibList = "m64"

            if option(name: "32Bits")
                multilibList += ",m32"
            end

            if option(name: "x32Bits")
                multilibList += ",mx32"
            end
        end

        glibcSoftwareName = "@ProgrammingTools-Main:Glibc"
        glibcVersion = "#{softwareMajorVersion(fullName: glibcSoftwareName)}.#{softwareMinorVersion(fullName: glibcSoftwareName)}"

        if option(name: "Pass1")
            runConfigureCommand(arguments:  "--target=#{chrootSystemTarget}                                                                  \
                                        --prefix=#{toolsPath}                                                                      \
                                        --with-glibc-version=#{glibcVersion}                                                                    \
                                        --with-sysroot=#{rootPath}                                                                 \
                                        --with-newlib                                                                                           \
                                        --without-headers                                                                                       \
                                        --enable-default-pie                                                                                    \
                                        --enable-default-ssp                                                                                    \
                                        --disable-nls                                                                                           \
                                        --disable-shared                                                                                        \
                                        #{option(name: "Multilib") ? "--enable-multilib --with-multilib-list=#{multilibList}" : "--disable-multilib"} \
                                        --disable-threads                                                                                       \
                                        --disable-libatomic                                                                                     \
                                        --disable-libgomp                                                                                       \
                                        --disable-libquadmath                                                                                   \
                                        --disable-libssp                                                                                        \
                                        --disable-libvtv                                                                                        \
                                        --disable-libstdcxx                                                                                     \
                                        --enable-languages=c,c++",
                            path:       buildPath)
        elsif option(name: "Pass2")
            runConfigureCommand(arguments:          "--host=#{chrootSystemTarget}                                \
                                                --build=#{getLocalToolOutput(name: "ConfigGuess")}                                          \
                                                --prefix=#{rootPath}/usr                               \
                                                #{option(name: "Multilib") ? "--enable-multilib" : "--disable-multilib"}  \
                                                --disable-nls                                                       \
                                                --disable-libstdcxx-pch                                             \
                                                --with-gxx-include-dir=#{toolsPath}#{chrootSystemTarget}/include/c++/#{version}",
                            path:               buildPath,
                            configureDirectory: "libstdc++-v3")
        elsif option(name: "Pass3")
            runConfigureCommand(arguments:  "--build=#{getLocalToolOutput(name: "ConfigGuess")}                                                                             \
                                        --host=#{chrootSystemTarget}                                                                     \
                                        --target=#{chrootSystemTarget}                                                                   \
                                        LDFLAGS_FOR_TARGET=-L#{buildPath}/#{chrootSystemTarget}/libgcc                          \
                                        --prefix=/usr                                                                                           \
                                        --with-build-sysroot=#{rootPath}                                                           \
                                        --enable-default-pie                                                                                    \
                                        --enable-default-ssp                                                                                    \
                                        --disable-nls                                                                                           \
                                        #{option(name: "Multilib") ? "--enable-multilib --with-multilib-list=#{multilibList}" : "--disable-multilib"} \
                                        --disable-libatomic                                                                                     \
                                        --disable-libgomp                                                                                       \
                                        --disable-libquadmath                                                                                   \
                                        --disable-libsanitizer                                                                                  \
                                        --disable-libssp                                                                                        \
                                        --disable-libvtv                                                                                        \
                                        --enable-languages=c,c++",
                            path:       buildPath)
        else
            runConfigureCommand(arguments:  "--prefix=/usr                                                                                          \
                                        LD=ld                                                                                                   \
                                        --enable-languages=c,c++                                                                                \
                                        --enable-default-pie                                                                                    \
                                        --enable-host-pie                                                                                       \
                                        --enable-default-ssp                                                                                    \
                                        #{option(name: "Multilib") ? "--enable-multilib --with-multilib-list=#{multilibList}" : "--disable-multilib"} \
                                        --disable-bootstrap                                                                                     \
                                        --disable-fixincludes                                                                                   \
                                        --with-system-zlib",
                            path:       buildPath)
        end
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        if option(name: "Pass1")
            runMakeCommand( arguments:  "DESTDIR=#{stagingPath} install",
                        path:       buildPath)

            appendFromFile( path:       "#{stagingPath}#{toolsPath}lib/gcc/#{chrootSystemTarget}/#{version}/include/limits.h",
                                    fromPath:   sourcePath + "/gcc/limitx.h")

            appendFromFile( path:       "#{stagingPath}#{toolsPath}lib/gcc/#{chrootSystemTarget}/#{version}/include/limits.h",
                                    fromPath:   sourcePath + "/gcc/glimits.h")

            appendFromFile( path:       "#{stagingPath}#{toolsPath}lib/gcc/#{chrootSystemTarget}/#{version}/include/limits.h",
                                    fromPath:   sourcePath + "/gcc/limity.h")
        elsif option(name: "Pass2")
            runMakeCommand( arguments:  "DESTDIR=#{stagingPath} install",
                        path:       buildPath)
        else
            runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                        path:       buildPath)
        end

        if !passEnabled
            createDirectory(path: "#{stagedPath}usr/share/gdb/auto-load/usr/lib")
            createDirectory(path: "#{stagedPath}usr/lib/bfd-plugins")

            moveFile(   path: "#{stagedPath}usr/lib64/*gdb.py",
                        newPath: "#{stagedPath}usr/share/gdb/auto-load/usr/lib")


            createSymlink(   target: "/usr/bin/cpp",
                        path:   "#{stagedPath}usr/lib/cpp",
                        type:   :symbolicLink)

            createSymlink(   target: "/usr/libexec/gcc/#{systemTarget}/#{version}/liblto_plugin.so",
                        path:   "#{stagedPath}usr/lib/bfd-plugins/liblto_plugin.so",
                        type:   :symbolicLinkByOverwrite)
        end

        if option(name: "Pass3")
            createSymlink(   target: "gcc",
                        path:   "#{stagedPath}usr/bin/cc",
                        type:   :symbolicLink)
        end
    end

end
