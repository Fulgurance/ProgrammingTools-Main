class Target < ISM::Software
    
    def build
        super

        runCargoCommand(arguments:  "build --release",
                        path:       buildDirectoryPath)
    end
    
    def prepareInstallation
        super

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/bin/")

        copyFile(   "#{buildDirectoryPath}/target/release/cbindgen",
                    "#{builtSoftwareDirectoryPath}#{rootPath}usr/bin/cbindgen")
    end

end
