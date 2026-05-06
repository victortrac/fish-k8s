function ktx --description 'Switch Kubernetes context'
    if contains -- --help $argv; or contains -- -h $argv
        echo 'Usage: ktx [context|query]'
        echo 'Switch Kubernetes context.'
        return 0
    end

    __fish_k8s_require_command kubectl; or return $status

    set -l contexts (__fish_k8s_contexts)
    if test (count $contexts) -eq 0
        echo 'fish-k8s: could not list contexts' >&2
        return 1
    end

    set -l selected $argv[1]
    if test -n "$selected"; and __fish_k8s_contains $selected $contexts
        kubectl config use-context "$selected" >/dev/null
        return $status
    end

    __fish_k8s_require_command fzf; or return $status

    set -l current_context (__fish_k8s_current_context)
    set selected (__fish_k8s_select "$current_context" "$selected" $contexts)
    if test -z "$selected"
        return 0
    end

    kubectl config use-context "$selected" >/dev/null
end
