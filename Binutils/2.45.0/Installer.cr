class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super

        if option(name: "Pass2")
            replaceFileTextAtLine(path:       "#{sourcePath}/ltmain.sh",
                                        text:       "$add_dir",
                                        newText:    "",
                                        lineNumber: 6009)
        end
    end

    def configure
        super

        usingGlibc = component(name: "C-Library") == "Glibc"

        gprofng = (usingGlibc ? "yes" : "no")

        if option(name: "Pass1")
            runConfigureCommand(arguments:  "--prefix=#{toolsPath}     \
                                        --with-sysroot=#{rootPath} \
                                        --target=#{chrootSystemTarget}   \
                                        --disable-nls                           \
                                        --enable-gprofng=no                     \
                                        --disable-werror                        \
                                        --enable-new-dtags                      \
                                        --enable-default-hash-style=gnu         \
                                        #{option(name: "Multilib") ? "--enable-multilib" : "--disable-multilib"}",
                            path:       buildPath)
        elsif option(name: "Pass2")
            runConfigureCommand(arguments:  "--prefix=/usr                                                  \
                                        --build=#{getLocalToolOutput(name: "ConfigGuess")}                                      \
                                        --host=#{chrootSystemTarget}                             \
                                        --disable-nls                                                   \
                                        --enable-shared                                                 \
                                        --enable-gprofng=no                                             \
                                        --disable-werror                                                \
                                        --enable-64-bit-bfd                                             \
                                        --enable-new-dtags                                              \
                                        --enable-default-hash-style=gnu                                 \
                                        #{option(name: "Multilib") ? "--enable-multilib" : "--disable-multilib"}",
                            path:       buildPath)
        else
            runConfigureCommand(arguments:  "--prefix=/usr                          \
                                        --sysconfdir=/etc                       \
                                        --enable-gold                           \
                                        --enable-ld=default                     \
                                        --enable-plugins                        \
                                        --enable-shared                         \
                                        --enable-gprofng=#{gprofng}             \
                                        --disable-werror                        \
                                        --enable-64-bit-bfd                     \
                                        --with-system-zlib                      \
                                        --enable-new-dtags                      \
                                        --enable-default-hash-style=gnu         \
                                        #{option(name: "Multilib") ? "--enable-multilib" : "--disable-multilib"}",
                            path:       buildPath)
        end
    end

    def build
        super

        if option(name: "Pass1") || option(name: "Pass2")
            runMakeCommand(path: buildPath)
        else
            runMakeCommand( arguments:  "tooldir=/usr",
                        path:       buildPath)
        end
    end

    def prepareInstallation
        super

        if option(name: "Pass1")
            runMakeCommand( arguments:  "DESTDIR=#{stagingPath} install",
                        path:       buildPath)
        elsif option(name: "Pass2")
            runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                        path:       buildPath)

            deleteFile(path: "#{stagedPath}/usr/lib/libbfd.a")
            deleteFile(path: "#{stagedPath}/usr/lib/libctf.a")
            deleteFile(path: "#{stagedPath}/usr/lib/libctf-nobfd.a")
            deleteFile(path: "#{stagedPath}/usr/lib/libopcodes.a")
            deleteFile(path: "#{stagedPath}/usr/lib/libsframe.a")

            deleteFile(path: "#{stagedPath}/usr/lib/libbfd.la")
            deleteFile(path: "#{stagedPath}/usr/lib/libctf.la")
            deleteFile(path: "#{stagedPath}/usr/lib/libctf-nobfd.la")
            deleteFile(path: "#{stagedPath}/usr/lib/libopcodes.la")
            deleteFile(path: "#{stagedPath}/usr/lib/libsframe.la")
        else
            runMakeCommand( arguments:  "tooldir=/usr DESTDIR=#{stagedPath} install",
                        path:       buildPath)

            deleteFile(path: "#{stagedPath}/usr/lib/libbfd.a")
            deleteFile(path: "#{stagedPath}/usr/lib/libctf.a")
            deleteFile(path: "#{stagedPath}/usr/lib/libctf-nobfd.a")

            if component(name: "C-Library") == "Glibc"
                deleteFile(path: "#{stagedPath}/usr/lib/libgprofng.a")
            end

            deleteFile(path: "#{stagedPath}/usr/lib/libopcodes.a")
            deleteFile(path: "#{stagedPath}/usr/lib/libsframe.a")

            deleteFile(path: "#{stagedPath}/usr/lib/libbfd.la")
            deleteFile(path: "#{stagedPath}/usr/lib/libctf.la")
            deleteFile(path: "#{stagedPath}/usr/lib/libctf-nobfd.la")
            deleteFile(path: "#{stagedPath}/usr/lib/libopcodes.la")
            deleteFile(path: "#{stagedPath}/usr/lib/libsframe.la")
        end
    end

end
