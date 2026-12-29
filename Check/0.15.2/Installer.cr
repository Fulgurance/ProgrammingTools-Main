class Target < ISM::Software
    
    def configure
        super
        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr  \
                                 --disable-static",
                     path: inSourceBuildPath)
    end
    
    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "docdir=/usr/share/doc/check-0.15.2 DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
