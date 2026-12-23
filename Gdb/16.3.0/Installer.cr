class Target < ISM::Software
    
    def prepare
        @buildDirectory = true
        super

    end

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --with-system-readline  \
                                 --with-python=\"#{get(variable: "PYTHON")}\"",
                     path: buildPath,
                     environment: {"LDFLAGS" => "#{linkerFlags} -Wl,-rpath,#{pathDirectory(path: pathDirectory(path: get(variable: "PYTHON")))}/lib"})
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} -C gdb install",
                    path:       buildPath)

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} -C gdbserver install",
                    path:       buildPath)
    end

end
