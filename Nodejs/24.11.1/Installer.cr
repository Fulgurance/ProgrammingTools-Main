class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                                  \
                                 #{option(name: "C-Ares") ? "--shared-cares" : ""}     \
                                 #{option(name: "Libuv") ? "--shared-libuv" : ""}      \
                                 --shared-openssl                                \
                                 #{option(name: "Nghttp2") ? "--shared-nghttp2" : ""}  \
                                 --shared-zlib                                   \
                                 --with-intl=system-icu",
                     path: buildPath)
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)

        createSymlink(   target: "node",
                    path:   "#{stagedPath}usr/share/doc/#{versionName}",
                    type:   :symbolicLinkByOverwrite)
    end

end
