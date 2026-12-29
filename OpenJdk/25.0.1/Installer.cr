class Target < ISM::Software

    def prepare
        super

        moveFile(path: additionalSource(file: "OpenJdk-Binaries-25.0.1.tar.xz"),
                 newPath: "#{workspacePath}/OpenJdk-Binaries-#{version}")
    end

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                                  \
                                 --with-stdc++lib=dynamic                        \
                                 --with-boot-jdk=#{workspacePath}/OpenJdk-Binaries-#{version}  \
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
                     path: inSourceBuildPath)
    end

    def build
        super

        runMakeCommand( arguments: "images",
                    path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}/opt")

        moveFile(   path: "#{inSourceBuildPath}/build/*/images/jdk",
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
