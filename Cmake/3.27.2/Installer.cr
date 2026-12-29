class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                      \
                                 --system-libs                       \
                                 --mandir=/share/man                 \
                                 --no-system-jsoncpp                 \
                                 --no-system-cppdap                  \
                                 --no-system-librhash                \
                                 #{option(name: "Qtbase") ? "--qt-gui" : ""}   \
                                 --docdir=/share/doc/#{versionName}",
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
