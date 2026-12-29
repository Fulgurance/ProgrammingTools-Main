class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Bootstrap",
                     path: inSourceBuildPath)

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --sysconfdir=/etc       \
                                 --mandir=/usr/share/man \
                                 --localstatedir=/var",
                     path: inSourceBuildPath)
    end

    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
