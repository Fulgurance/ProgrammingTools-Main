class Target < ISM::Software
    
    def configure
        super

        configureSource(arguments:  "--prefix=/usr      \
                                    --enable-cplusplus  \
                                    --disable-static    \
                                    --disable-doc",
                        path:       buildDirectoryPath)
    end
    
    def build
        super

        makeSource(path: buildDirectoryPath)
    end
    
    def prepareInstallation
        super

        makeSource( arguments:  "DESTDIR=#{builtSoftwareDirectoryPath}#{rootPath} install",
                    path:       buildDirectoryPath)

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/share/man/man3")

        moveFile(   "#{buildDirectoryPath}doc/gc.man",
                    "#{builtSoftwareDirectoryPath}#{rootPath}usr/share/man/man3/gc_malloc.3")
    end

end
