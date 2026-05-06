complete -c ktx -f -a '(command -q kubectl; and kubectl config get-contexts --output name 2>/dev/null)' -d 'Kubernetes context'
