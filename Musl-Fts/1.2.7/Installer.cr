class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Bootstrap",
                     path: buildPath)

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --sysconfdir=/etc       \
                                 --mandir=/usr/share/man \
                                 --localstatedir=/var",
                     path: buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
