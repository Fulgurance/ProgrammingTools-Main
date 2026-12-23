class Target < ISM::Software
    
    def build
        super

        runCargoCommand(arguments:  "build --release --frozen",
                        path:       buildPath)
    end
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}usr/bin/")

        copyFile(   path: "#{buildPath}/target/release/bindgen",
                    targetPath: "#{stagedPath}usr/bin/bindgen")
    end

end
