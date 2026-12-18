class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super

        if option("Pass1")
            makeLink(   target: "ld-musl-x86_64.so.1",
                        path:   "#{rootPath}/lib64/ld-lsb-x86-64.so.3",
                        type:   :symbolicLinkByOverwrite)
        end
    end

    def configure
        super

        if option("Pass1")
            configureSource(arguments:  "--prefix=/usr                      \
                                        --host=#{chrootSystemTarget} \
                                        --disable-warnings                  \
                                        --enable-shared                     \
                                        --enable-static",
                            path:       buildDirectoryPath)
        else
            configureSource(arguments:  "--prefix=/usr                      \
                                        --disable-warnings                  \
                                        --enable-shared                     \
                                        --enable-static",
                            path:       buildDirectoryPath)
        end
    end

    def build
        super

        makeSource(path: buildDirectoryPath)
    end

    def prepareInstallation
        super

        makeSource( arguments:  "DESTDIR=#{builtSoftwareDirectoryPath}#{rootPath} install",
                    path:       buildDirectoryPath)

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin")
        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/etc")

        makeLink(   target: "/lib64/ld-musl-x86_64.so.1",
                    path:   "#{builtSoftwareDirectoryPath}#{rootPath}/usr/bin/ldd",
                    type:   :symbolicLinkByOverwrite)

        ldData = <<-CODE
        /lib
        /lib64
        /usr/lib
        /usr/lib64
        CODE
        fileWriteData("#{builtSoftwareDirectoryPath}/#{rootPath}/etc/ld-musl-x86_64.path",ldData)
    end

end
