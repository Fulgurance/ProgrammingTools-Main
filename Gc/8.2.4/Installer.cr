class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr      \
                                 --enable-cplusplus  \
                                 --disable-static    \
                                 --disable-doc",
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

        createDirectory(path: "#{stagedPath}usr/share/man/man3")

        moveFile(   path: "#{inSourceBuildPath}/doc/gc.man",
                    newPath: "#{stagedPath}usr/share/man/man3/gc_malloc.3")
    end

end
