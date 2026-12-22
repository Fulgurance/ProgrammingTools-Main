class Target < ISM::Software

    def prepareInstallation
        super

        activeOptionNames.each do |optionName|
            if optionName.starts_with?("Python-")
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
                                                 --root #{stagedPath} \
                                                 pip-24.2-py3-none-any.whl",
                                  path:         sourcePath,
                                  environment:  {"PYTHONPATH" => "#{sourcePath}/pip-24.2-py3-none-any.whl",
                                                 "ENSUREPIP_OPTIONS" => "altinstall",
                                                 "PIP_CONFIG_FILE" => "/dev/null"},
                                  version:      optionName.lchop("Python-"))
            end
        end
    end

end
