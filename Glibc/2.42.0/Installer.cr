class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super

        if option(name: "Pass1")
            createSymlink(   target: "ld-linux-x86-64.so.2",
                        path:   "#{rootPath}/lib64/ld-lsb-x86-64.so.3",
                        type:   :symbolicLinkByOverwrite)
        end
    end

    def configure
        super

        if option(name: "Pass1")
            runLocalTool(name: "Configure",
                         arguments: "--prefix=/usr                                                          \
                                     --host=#{chrootSystemTarget}                                     \
                                     --build=#{getLocalToolOutput(name: "ConfigGuess")}                                      \
                                     --enable-kernel=5.4                                                     \
                                     --disable-nscd                                                          \
                                     --with-headers=#{rootPath}/usr/include                     \
                                     #{option(name: "32Bits") || option(name: "x32Bits") ? "--enable-multi-arch" : ""}   \
                                        libc_cv_slibdir=/usr/lib",
                         path: buildPath)
        else
            runLocalTool(name: "Configure",
                         arguments: "--prefix=/usr                                                          \
                                     --disable-werror                                                        \
                                     --enable-kernel=5.4                                                     \
                                     --disable-nscd                                                          \
                                     --enable-stack-protector=strong                                         \
                                     --with-headers=/usr/include                                             \
                                     #{option(name: "32Bits") || option(name: "x32Bits") ? "--enable-multi-arch" : ""}   \
                                        libc_cv_slibdir=/usr/lib",
                         path: buildPath)
        end
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        if option(name: "Pass1")
            createDirectory(path: "#{stagedPath}")
        else
            createDirectory(path: "#{stagedPath}etc")
            createDirectory(path: "#{stagedPath}var/cache/nscd")
            createDirectory(path: "#{stagedPath}usr/lib/locale")
            createDirectory(path: "#{stagedPath}etc/ld.so.conf.d")

            createFile(path: "#{stagedPath}etc/ld.so.conf")

            replaceFileText(path:       "#{sourcePath}/Makefile",
                            text:       "$(PERL)",
                            newText:    "echo not running")
        end

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)

        replaceFileText(path:       "#{stagedPath}/usr/bin/ldd",
                        text:       "RTLDLIST=\"/usr/lib/ld-linux.so.2 /usr/lib64/ld-linux-x86-64.so.2 /usr/libx32/ld-linux-x32.so.2\"",
                        newText:    "RTLDLIST=\"/lib/ld-linux.so.2 /lib64/ld-linux-x86-64.so.2 /libx32/ld-linux-x32.so.2\"")

        if !option(name: "Pass1")
            copyFile(   path: "#{sourcePath}/nscd/nscd.conf",
                        targetPath: "#{stagedPath}/etc/nscd.conf")

            nsswitchData = <<-CODE
            passwd: files
            group: files
            shadow: files

            hosts: files dns
            networks: files

            protocols: files
            services: files
            ethers: files
            rpc: files
            CODE
            writeFile(path: "#{stagedPath}etc/nsswitch.conf",data: nsswitchData)

            ldsoData = <<-CODE
            include /etc/ld.so.conf.d/*.conf
            CODE
            writeFile(path: "#{stagedPath}etc/ld.so.conf",data: ldsoData)
        end
    end


end
