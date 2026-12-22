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

        if pathExists?(path: "/etc/profile.d/jdk.sh", type: :target)
            copyFile(   path: "/etc/profile.d/jdk.sh",
                        targetPath: "#{stagedPath}etc/profile.d/jdk.sh")
        else
            createFile(path: "#{stagedPath}etc/profile.d/jdk.sh")
        end

        jdkData = <<-CODE
        JAVA_HOME=/opt/jdk
        AUTO_CLASSPATH_DIR=/usr/share/java

        pathappend $JAVA_HOME/bin

        for dir in `find ${AUTO_CLASSPATH_DIR} -type d 2>/dev/null`; do
            pathappend $dir CLASSPATH
        done

        for jar in `find ${AUTO_CLASSPATH_DIR} -name "*.jar" 2>/dev/null`; do
            pathappend $jar CLASSPATH
        done

        _JAVA_OPTIONS="-XX:-UsePerfData"

        export JAVA_HOME
        export _JAVA_OPTIONS
        unset AUTO_CLASSPATH_DIR dir jar _JAVA_OPTIONS
        CODE
        addMissingFileContent(path: "#{stagedPath}etc/profile.d/jdk.sh",data: jdkData)

        createSymlink(   target: "/etc/pki/tls/java/cacerts",
                    path:   "#{stagedPath}/opt/jdk/lib/security/cacerts",
                    type:   :symbolicLink)

        if isGreatestVersion
            createSymlink(   target: "jdk-#{version}",
                        path:   "#{stagedPath}/opt/jdk",
                        type:   :symbolicLink)
        end
    end

end
