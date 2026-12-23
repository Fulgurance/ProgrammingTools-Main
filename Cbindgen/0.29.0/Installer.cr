class Target < ISM::Software
    
    def build
        super

        runCargoCommand(arguments:  "build --release --frozen",
                        path:       buildPath)
    end
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}usr/bin/")

        copyFile(   path: "#{buildPath}/target/release/cbindgen",
                    targetPath: "#{stagedPath}usr/bin/cbindgen")
    end

end
