class Target < ISM::Software

    def prepare
        super

        runAutoreconfCommand(   arguments: "-fiv",
                                path: buildPath)
    end
    
    def configure
        super
        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                  \
                                 --with-gitconfig=/etc/gitconfig \
                                 --with-editor=nano              \
                                 --with-python=\"#{get(variable: "PYTHON")}\"",
                     path: buildPath)
    end

    def build
        super
        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super
        runMakeCommand( arguments:  "perllibdir=/usr/lib/perl5/5.40/site_perl DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
