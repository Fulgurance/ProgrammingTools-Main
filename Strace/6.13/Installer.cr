class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr --enable-mpers=no --enable-bundled=yes --disable-gcc-Werror --without-libunwind --without-libdw --without-libselinux",
                     path: inSourceBuildPath)
    end

    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        runMakeCommand(arguments: "DESTDIR=#{stagedPath} install", path: inSourceBuildPath)
    end

end
