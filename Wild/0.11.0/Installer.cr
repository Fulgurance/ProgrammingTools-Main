class Target < ISM::Software

    def build
        super

        runCargoCommand(arguments: "build --release --frozen", path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}/usr/bin")
        createDirectory(path: "#{stagedPath}/usr/lib/ism/linkers/wild")
        copyFile(path: "#{inSourceBuildPath}/target/release/wild",
                 targetPath: "#{stagedPath}/usr/bin/wild")
        createSymlink(target: "wild", path: "#{stagedPath}/usr/bin/ld.wild", type: :symbolicLink)
        createSymlink(target: "../../../../bin/ld.wild", path: "#{stagedPath}/usr/lib/ism/linkers/wild/ld", type: :symbolicLink)
    end
end
