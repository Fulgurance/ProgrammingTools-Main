class Target < ISM::Software

    def prepareInstallation
        super

        # Load Pip from its wheel for each selected interpreter, even on a fresh system.
        @information.options.each do |option|
            if option.active && option.name.starts_with?("Python-")
                runPythonCommand( arguments:    "-P -S -m pip \
                                                 --isolated \
                                                 --disable-pip-version-check \
                                                 install \
                                                 --ignore-installed \
                                                 --no-index \
                                                 --no-deps \
                                                 --no-cache-dir \
                                                 --no-compile \
                                                 --no-warn-script-location \
                                                 --root #{builtSoftwareDirectoryPath}#{Ism.settings.rootPath} \
                                                 pip-24.2-py3-none-any.whl",
                                  path:         mainWorkDirectoryPath,
                                  environment:  {"PYTHONPATH" => "#{mainWorkDirectoryPath}/pip-24.2-py3-none-any.whl",
                                                 "ENSUREPIP_OPTIONS" => "altinstall",
                                                 "PIP_CONFIG_FILE" => "/dev/null"},
                                  version:      option.name.lchop("Python-"))
            end
        end
    end

end
