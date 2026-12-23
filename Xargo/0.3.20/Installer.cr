class Target < ISM::Software
    
    def build
        super

        runCargoCommand(arguments:  "build --release --frozen",
                        path:       buildPath)
    end
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}usr/bin/")

        copyFile(   path: "#{buildPath}/target/release/xargo",
                    targetPath: "#{stagedPath}usr/bin/xargo")
    end

end
