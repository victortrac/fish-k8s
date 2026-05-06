function __fish_k8s_namespaces
    kubectl get namespaces --output 'jsonpath={.items[*].metadata.name}' 2>/dev/null | string split ' '
end
