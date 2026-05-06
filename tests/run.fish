#!/usr/bin/env fish

set -g test_dir (mktemp -d)
set -g repo_root (realpath (dirname (status --current-filename))/..)
set -gx FISH_K8S_COMMAND_LOG $test_dir/commands.log
set -gx FISH_K8S_FZF_LOG $test_dir/fzf.log
set -gx FISH_K8S_FZF_INPUT_LOG $test_dir/fzf-input.log
set -gx FISH_K8S_FZF_OUTPUT ''
set -gx FISH_K8S_CURRENT_CONTEXT dev
set -gx FISH_K8S_CURRENT_NAMESPACE app
set -gx FISH_K8S_NAMESPACES 'default app payments'
set -gx FISH_K8S_CONTEXTS 'dev staging prod'

mkdir -p $test_dir/bin
set -gx PATH $test_dir/bin $PATH
set -g fish_function_path $repo_root/functions $fish_function_path
set -g fish_complete_path $repo_root/completions $fish_complete_path

function fail --argument-names message
    echo "not ok - $message" >&2
    exit 1
end

function assert_log_contains --argument-names expected message
    string match -q -- "*$expected*" (cat $FISH_K8S_COMMAND_LOG)
    or fail $message
end

function assert_log_not_contains --argument-names unexpected message
    string match -q -- "*$unexpected*" (cat $FISH_K8S_COMMAND_LOG)
    and fail $message
end

function assert_fzf_log_contains --argument-names expected message
    string match -q -- "*$expected*" (cat $FISH_K8S_FZF_LOG)
    or fail $message
end

function assert_list_contains --argument-names expected message
    set -l values $argv[3..-1]
    string match -q -- "*$expected*" $values
    or fail $message
end

function assert_equal --argument-names actual expected message
    test "$actual" = "$expected"
    or fail "$message: expected '$expected', got '$actual'"
end

function reset_logs
    printf '' >$FISH_K8S_COMMAND_LOG
    printf '' >$FISH_K8S_FZF_LOG
    printf '' >$FISH_K8S_FZF_INPUT_LOG
    set -gx FISH_K8S_FZF_OUTPUT ''
    set -gx FISH_K8S_CURRENT_CONTEXT dev
    set -gx FISH_K8S_CURRENT_NAMESPACE app
    set -gx FISH_K8S_NAMESPACES 'default app payments'
    set -gx FISH_K8S_CONTEXTS 'dev staging prod'
end

function write_fakes
    printf '%s\n' \
        '#!/usr/bin/env fish' \
        'echo kubectl $argv >>$FISH_K8S_COMMAND_LOG' \
        'set -l command (string join " " -- $argv)' \
        'switch $command' \
        '    case "config current-context"' \
        '        test -n "$FISH_K8S_CURRENT_CONTEXT"; and echo $FISH_K8S_CURRENT_CONTEXT; or exit 1' \
        '    case "config view --minify --output jsonpath={..namespace}"' \
        '        echo $FISH_K8S_CURRENT_NAMESPACE' \
        '    case "get namespaces --output jsonpath={.items[*].metadata.name}"' \
        '        echo $FISH_K8S_NAMESPACES' \
        '    case "config get-contexts --output name"' \
        '        printf "%s\n" (string split " " -- $FISH_K8S_CONTEXTS)' \
        '    case "config set-context *"' \
        '        exit 0' \
        '    case "config use-context *"' \
        '        exit 0' \
        '    case "*"' \
        '        exit 2' \
        end >$test_dir/bin/kubectl

    printf '%s\n' \
        '#!/usr/bin/env fish' \
        'echo fzf $argv >>$FISH_K8S_FZF_LOG' \
        'cat >$FISH_K8S_FZF_INPUT_LOG' \
        'printf "%s\n" "$FISH_K8S_FZF_OUTPUT"' >$test_dir/bin/fzf

    chmod +x $test_dir/bin/kubectl $test_dir/bin/fzf
end

function test_kns_direct_namespace_switches_without_fzf
    reset_logs

    kns payments

    assert_log_contains 'kubectl config set-context dev --namespace=payments' 'kns should set the selected namespace'
    test -s $FISH_K8S_FZF_LOG
    and fail 'kns direct namespace switch should not invoke fzf'
end

function test_kns_interactive_switches_to_selected_namespace
    reset_logs
    set -gx FISH_K8S_FZF_OUTPUT payments

    kns

    assert_fzf_log_contains 'fzf --tac' 'kns should invoke fzf with tac ordering'
    assert_log_contains 'kubectl config set-context dev --namespace=payments' 'kns should switch to the fzf-selected namespace'
end

function test_kns_interactive_uses_default_when_current_namespace_is_blank
    reset_logs
    set -gx FISH_K8S_CURRENT_NAMESPACE ''
    set -gx FISH_K8S_FZF_OUTPUT app

    kns

    set -l input_lines (cat $FISH_K8S_FZF_INPUT_LOG)
    assert_equal "$input_lines[-1]" default 'kns should order default as the current namespace when kubectl has no namespace set'
end

function test_kns_interactive_cancels_without_switching
    reset_logs

    kns

    assert_log_not_contains set-context 'kns should not switch namespaces when fzf selection is empty'
end

function test_kns_query_seeds_fzf_when_not_exact_namespace_match
    reset_logs
    set -gx FISH_K8S_FZF_OUTPUT payments

    kns pay

    assert_fzf_log_contains 'fzf --tac --query pay' 'kns should seed fzf with a non-exact query'
    assert_log_contains 'kubectl config set-context dev --namespace=payments' 'kns should switch to selected namespace after query selection'
end

function test_ktx_direct_context_switches_without_fzf
    reset_logs

    ktx prod

    assert_log_contains 'kubectl config use-context prod' 'ktx should use the selected context'
    test -s $FISH_K8S_FZF_LOG
    and fail 'ktx direct context switch should not invoke fzf'
end

function test_ktx_interactive_switches_to_selected_context
    reset_logs
    set -gx FISH_K8S_FZF_OUTPUT staging

    ktx

    assert_fzf_log_contains 'fzf --tac' 'ktx should invoke fzf with tac ordering'
    assert_log_contains 'kubectl config use-context staging' 'ktx should switch to the fzf-selected context'
end

function test_ktx_interactive_cancels_without_switching
    reset_logs

    ktx

    assert_log_not_contains use-context 'ktx should not switch contexts when fzf selection is empty'
end

function test_ktx_query_seeds_fzf_when_not_exact_context_match
    reset_logs
    set -gx FISH_K8S_FZF_OUTPUT staging

    ktx sta

    assert_fzf_log_contains 'fzf --tac --query sta' 'ktx should seed fzf with a non-exact query'
    assert_log_contains 'kubectl config use-context staging' 'ktx should switch to selected context after query selection'
end

function test_kns_completes_namespaces
    reset_logs

    set -l completions (complete --do-complete 'kns ')

    assert_list_contains default 'kns completions should include default namespace' $completions
    assert_list_contains payments 'kns completions should include payments namespace' $completions
end

function test_ktx_completes_contexts
    reset_logs

    set -l completions (complete --do-complete 'ktx ')

    assert_list_contains dev 'ktx completions should include dev context' $completions
    assert_list_contains prod 'ktx completions should include prod context' $completions
end

write_fakes
test_kns_direct_namespace_switches_without_fzf
test_kns_interactive_switches_to_selected_namespace
test_kns_interactive_uses_default_when_current_namespace_is_blank
test_kns_interactive_cancels_without_switching
test_kns_query_seeds_fzf_when_not_exact_namespace_match
test_ktx_direct_context_switches_without_fzf
test_ktx_interactive_switches_to_selected_context
test_ktx_interactive_cancels_without_switching
test_ktx_query_seeds_fzf_when_not_exact_context_match
test_kns_completes_namespaces
test_ktx_completes_contexts

echo 'ok - tests completed'
