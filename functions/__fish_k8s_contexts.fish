function __fish_k8s_contexts
    kubectl config get-contexts --output name 2>/dev/null
end
