class Target < ISM::Software
    
    def build
        super

        usingGlibc = component(name: "C-Library") == "Glibc"

        runCargoCommand(arguments:  "build --release --frozen",
                        path:       inSourceBuildPath,
                        environment:    {   "LIBSSH2_SYS_USE_PKG_CONFIG" => "1",
                                            "LIBSQLITE3_SYS_USE_PKG_CONFIG" => "1",
                                            "RUSTFLAGS" => (usingGlibc ? "" : "-C target-feature=-crt-static")})
    end
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}usr/bin/")

        copyFile(   path: "#{inSourceBuildPath}/target/release/cargo-capi",
                    targetPath: "#{stagedPath}usr/bin/cargo-capi")

        copyFile(   path: "#{inSourceBuildPath}/target/release/cargo-cbuild",
                    targetPath: "#{stagedPath}usr/bin/cargo-cbuild")

        copyFile(   path: "#{inSourceBuildPath}/target/release/cargo-cinstall",
                    targetPath: "#{stagedPath}usr/bin/cargo-cinstall")

        copyFile(   path: "#{inSourceBuildPath}/target/release/cargo-ctest",
                    targetPath: "#{stagedPath}usr/bin/cargo-ctest")
    end

end
