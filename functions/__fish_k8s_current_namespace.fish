function __fish_k8s_current_namespace --argument-names context
    set -l namespace (kubectl config view --minify --output 'jsonpath={..namespace}' 2>/dev/null)

    if test -z "$namespace"
        echo default
    else
        echo $namespace
    end
end
