class Target < ISM::Software
    
    def configure
        super
        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr  \
                                 --disable-static",
                     path: buildPath)
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "docdir=/usr/share/doc/check-0.15.2 DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
