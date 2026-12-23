class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr      \
                                 --disable-static    \
                                 --disable-doc",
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

        createSymlink(   target: "pkgconf",
                    path:   "#{stagedPath}/usr/bin/pkg-config",
                    type:   :symbolicLink)

        createSymlink(   target: "pkgconf.1",
                    path:   "#{stagedPath}/usr/share/man/man1/pkg-config.1",
                    type:   :symbolicLink)
    end

end
