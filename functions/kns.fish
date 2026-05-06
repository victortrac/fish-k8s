function kns --description 'Switch Kubernetes namespace'
    if contains -- --help $argv; or contains -- -h $argv
        echo 'Usage: kns [namespace|query]'
        echo 'Switch Kubernetes namespace for the current context.'
        return 0
    end

    __fish_k8s_require_command kubectl; or return $status

    set -l current_context (__fish_k8s_current_context)
    if test -z "$current_context"
        echo 'fish-k8s: no current kubectl context' >&2
        return 1
    end

    set -l namespaces (__fish_k8s_namespaces)
    if test (count $namespaces) -eq 0
        echo 'fish-k8s: could not list namespaces' >&2
        return 1
    end

    set -l selected $argv[1]
    if test -n "$selected"; and __fish_k8s_contains $selected $namespaces
        kubectl config set-context "$current_context" --namespace="$selected" >/dev/null
        return $status
    end

    __fish_k8s_require_command fzf; or return $status

    set -l current_namespace (__fish_k8s_current_namespace $current_context)
    set selected (__fish_k8s_select "$current_namespace" "$selected" $namespaces)
    if test -z "$selected"
        return 0
    end

    kubectl config set-context "$current_context" --namespace="$selected" >/dev/null
end
