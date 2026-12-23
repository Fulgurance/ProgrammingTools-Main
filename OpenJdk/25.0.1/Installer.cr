class Target < ISM::Software

    def configure
        super

        runConfigureCommand(arguments:  "--prefix=/usr                                  \
                                    --with-stdc++lib=dynamic                        \
                                    --with-boot-jdk=../OpenJdk-Binaries-#{version}  \
                                    --disable-ccache                                \
                                    --disable-precompiled-headers                   \
                                    --disable-warnings-as-errors                    \
                                    --enable-full-docs=no                           \
                                    --with-freetype=system                          \
                                    --with-libjpeg=system                           \
                                    --with-giflib=system                            \
                                    --with-libpng=system                            \
                                    --with-lcms=system                              \
                                    --with-zlib=system                              \
                                    --enable-unlimited-crypto                       \
                                    --with-harfbuzz=system",
                        path:       buildPath)
    end

    def build
        super

        runMakeCommand( arguments: "images",
                    path: buildPath)
    end

    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}/opt")

        moveFile(   path: "#{buildPath}/build/*/images/jdk",
                    newPath: "#{stagedPath}/opt/jdk-#{version}")

        createSymlink(   target: "/etc/pki/tls/java/cacerts",
                    path:   "#{stagedPath}/opt/jdk-#{version}/lib/security/cacerts",
                    type:   :symbolicLink)

        if isGreatestVersion
            createSymlink(   target: "jdk-#{version}",
                        path:   "#{stagedPath}/opt/jdk",
                        type:   :symbolicLink)
        end
    end

end
