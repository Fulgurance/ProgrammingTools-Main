class Target < ISM::Software
    
    def configure
        super

        if option(name: "Pass1")
            runLocalTool(name: "Configure",
                         arguments: "--prefix=/usr                              \
                                        gl_cv_func_strcasecmp_works=y               \
                                     --host=#{chrootSystemTarget}   \
                                     --build=#{getLocalToolOutput(name: "ConfigGuess")}",
                         path: buildPath)
        else
            runLocalTool(name: "Configure",
                         arguments: "--prefix=/usr",
                         path: buildPath)
        end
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
