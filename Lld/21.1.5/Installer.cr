class Target < ISM::Software

    def configure
        super

        runCmakeCommand(arguments: "-G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr -DLLVM_DIR=/usr/lib/llvm/21/lib/cmake/llvm -DLLVM_COMMON_CMAKE_UTILS=#{sourcePath}/cmake -DLLVM_LINK_LLVM_DYLIB=ON -DLLVM_INCLUDE_TESTS=OFF #{sourcePath}",
                        path: buildPath)
    end

    def build
        super

        runNinjaCommand(arguments: "lld", path: buildPath)
    end

    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}/usr/bin")
        createDirectory(path: "#{stagedPath}/usr/lib/ism/linkers/lld")
        copyFile(path: "#{buildPath}/bin/lld",
                 targetPath: "#{stagedPath}/usr/bin/lld")
        createSymlink(target: "lld", path: "#{stagedPath}/usr/bin/ld.lld", type: :symbolicLink)
        createSymlink(target: "../../../../bin/ld.lld", path: "#{stagedPath}/usr/lib/ism/linkers/lld/ld", type: :symbolicLink)
    end
end
