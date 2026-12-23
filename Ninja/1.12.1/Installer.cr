class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--bootstrap --verbose",
                     path: buildPath)
    end
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}/usr/bin/")

        copyFile(   path: "#{buildPath}/ninja",
                    targetPath: "#{stagedPath}/usr/bin/")

        createDirectory(path: "#{stagedPath}/usr/share/bash-completion/completions/ninja")

        copyFile(   path: "#{buildPath}/misc/bash-completion",
                    targetPath: "#{stagedPath}/usr/share/bash-completion/completions/ninja")

        createDirectory(path: "#{stagedPath}/usr/share/zsh/site-functions/_ninja")

        copyFile(   path: "#{buildPath}/misc/zsh-completion",
                    targetPath: "#{stagedPath}/usr/share/zsh/site-functions/_ninja")
    end

end
