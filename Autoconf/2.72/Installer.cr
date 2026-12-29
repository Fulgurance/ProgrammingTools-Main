class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr  \
                                 --program-suffix=2.72",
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

        createSymlink(   target: "autoconf2.72",
                    path:   "#{stagedPath}usr/bin/autoconf",
                    type:   :symbolicLink)

        createSymlink(   target: "autoheader2.72",
                    path:   "#{stagedPath}usr/bin/autoheader",
                    type:   :symbolicLink)

        createSymlink(   target: "autom4te2.72",
                    path:   "#{stagedPath}usr/bin/autom4te",
                    type:   :symbolicLink)

        createSymlink(   target: "autoreconf2.72",
                    path:   "#{stagedPath}usr/bin/autoreconf",
                    type:   :symbolicLink)

        createSymlink(   target: "autoscan2.72",
                    path:   "#{stagedPath}usr/bin/autoscan",
                    type:   :symbolicLink)

        createSymlink(   target: "autoupdate2.72",
                    path:   "#{stagedPath}usr/bin/autoupdate",
                    type:   :symbolicLink)

        createSymlink(   target: "ifnames2.72",
                    path:   "#{stagedPath}usr/bin/ifnames",
                    type:   :symbolicLink)
    end

end
