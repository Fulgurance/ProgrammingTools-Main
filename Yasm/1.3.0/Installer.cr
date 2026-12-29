class Target < ISM::Software
    
    def prepare
        super

        replaceFileTextAtLine(path:       "#{sourcePath}/Makefile.in",
                                    text:       "yasm$(EXEEXT) ytasm$(EXEEXT) vsyasm$(EXEEXT)",
                                    newText:    "yasm$(EXEEXT)",
                                    lineNumber: 101)
    end
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr",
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
