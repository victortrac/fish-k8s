function __fish_k8s_require_command --argument-names command_name
    if not command -q $command_name
        echo "fish-k8s: '$command_name' is required" >&2
        return 127
    end
end
