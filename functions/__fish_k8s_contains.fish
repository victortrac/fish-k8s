function __fish_k8s_contains --argument-names needle
    for item in $argv[2..-1]
        if test "$item" = "$needle"
            return 0
        end
    end

    return 1
end
