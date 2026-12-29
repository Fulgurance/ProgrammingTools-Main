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

        createSymlink(   target: "node",
                    path:   "#{stagedPath}usr/share/doc/#{versionName}",
                    type:   :symbolicLinkByOverwrite)
    end

end
