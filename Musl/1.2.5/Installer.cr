class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super

        if option(name: "Pass1")
            createSymlink(   target: "ld-musl-x86_64.so.1",
                        path:   "#{rootPath}/lib64/ld-lsb-x86-64.so.3",
                        type:   :symbolicLinkByOverwrite)
        end
    end

    def configure
        super

        if option(name: "Pass1")
            runLocalTool(name: "Configure",
                         arguments: "--prefix=/usr                      \
                                     --host=#{chrootSystemTarget} \
                                     --disable-warnings                  \
                                     --enable-shared                     \
                                     --enable-static",
                         path: buildPath)
        else
            runLocalTool(name: "Configure",
                         arguments: "--prefix=/usr                      \
                                     --disable-warnings                  \
                                     --enable-shared                     \
                                     --enable-static",
                         path: buildPath)
        end
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)

        createDirectory(path: "#{stagedPath}/usr/bin")
        createDirectory(path: "#{stagedPath}/etc")

        createSymlink(   target: "/lib64/ld-musl-x86_64.so.1",
                    path:   "#{stagedPath}/usr/bin/ldd",
                    type:   :symbolicLinkByOverwrite)

        ldData = <<-CODE
        /lib
        /lib64
        /usr/lib
        /usr/lib64
        CODE
        writeFile(path: "#{stagedPath}/etc/ld-musl-x86_64.path",data: ldData)
    end

end
