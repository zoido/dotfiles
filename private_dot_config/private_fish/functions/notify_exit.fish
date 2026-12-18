function notify_exit --description 'Report the exit status of the previous command with OSC 7501'
    set -l exit_status $status

    # Use the typed command line without this call as the message.
    set -l cmd (status current-commandline | string join ' ' | string replace -r '\s*(;|&&|\|\||and|or)?\s*notify_exit\b.*$' '')
    set -l app (string split -f1 ' ' -- (string trim -- $cmd))

    if test $exit_status -eq 0
        program_status --app "$app" done $cmd
    else
        program_status --app "$app" error "Exit $exit_status: $cmd"
    end
    return $exit_status
end
