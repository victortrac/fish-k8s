complete -c kns -f -a '(command -q kubectl; and kubectl get namespaces --output "jsonpath={.items[*].metadata.name}" 2>/dev/null | string split " ")' -d 'Kubernetes namespace'
