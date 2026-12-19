function git-web-browse
    # Credits to @robertmeta for the initial fetch_remote code:
    # https://github.com/robertmeta/kakfiles/blob/master/kakrc
    # use the remote configured for fetching
    set -l fetch_remote (git config --get "branch.$(git symbolic-ref --short HEAD).remote" || echo origin)
    set -f url (git remote get-url "$fetch_remote" \
        | sed -E "s|^git@(.+):(.+)/(.+)|https://\1/\2/\3|" \
        # Remove the '.git' suffix
        | string sub -e -4)

    if string match -q '*github*' "$url"
        set -f url "$url/issues"
    end

    if string match -q '*sr.ht*' "$url"
        # Javascript-free, my beloved
        w3m $url
    else
        firefox $url
    end
end
