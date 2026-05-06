function __fish_k8s_current_context
    kubectl config current-context 2>/dev/null
end
