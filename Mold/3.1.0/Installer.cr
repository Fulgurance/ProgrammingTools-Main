class Target < ISM::Software

    def build
        super

        runCargoCommand(arguments: "build --release --frozen", path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}/usr/bin")
        createDirectory(path: "#{stagedPath}/usr/lib/ism/linkers/mold")
        copyFile(path: "#{inSourceBuildPath}/target/release/mold",
                 targetPath: "#{stagedPath}/usr/bin/mold")
        createSymlink(target: "mold", path: "#{stagedPath}/usr/bin/ld.mold", type: :symbolicLink)
        createSymlink(target: "../../../../bin/ld.mold", path: "#{stagedPath}/usr/lib/ism/linkers/mold/ld", type: :symbolicLink)
    end
end
