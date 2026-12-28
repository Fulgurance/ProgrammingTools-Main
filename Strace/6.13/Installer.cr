class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr --enable-mpers=no --enable-bundled=yes --disable-gcc-Werror --without-libunwind --without-libdw --without-libselinux",
                     path: buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand(arguments: "DESTDIR=#{stagedPath} install", path: buildPath)
    end

end
