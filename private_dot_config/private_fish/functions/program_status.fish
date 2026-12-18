function program_status --description 'Report a program status to the terminal with OSC 7501'
    argparse 'a/app=' 'k/kind=' -- $argv
    or return

    if not set -q argv[1]
        echo 'Usage: program_status [--app APP] [--kind KIND] STATE [MESSAGE...]' >&2
        return 2
    end

    set -l pairs "state=$argv[1]"
    set -q _flag_kind; and set -a pairs "kind=$_flag_kind"
    if set -q _flag_app; and string match -qr '^[A-Za-z0-9_.+-]{1,32}$' -- $_flag_app
        set -a pairs "app=$_flag_app"
    end
    if set -q argv[2]
        set -l msg (string join ' ' -- $argv[2..] | string replace -ra '[[:cntrl:]]' ' ' | string shorten -m 2000)
        set -a pairs "msg="(printf '%s' $msg | base64 -w0)
    end

    printf '\e]7501;%s\e\\' (string join : -- $pairs) >/dev/tty 2>/dev/null
    return 0
end
