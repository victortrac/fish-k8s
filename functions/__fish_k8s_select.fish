function __fish_k8s_select --argument-names current query
    set -l items $argv[3..-1]
    set -l ordered

    for item in $items
        if test "$item" != "$current"
            set -a ordered $item
        end
    end

    if test -n "$current"; and contains -- $current $items
        set -a ordered $current
    end

    if test -n "$query"
        printf '%s\n' $ordered | fzf --tac --query "$query"
    else
        printf '%s\n' $ordered | fzf --tac
    end
end
