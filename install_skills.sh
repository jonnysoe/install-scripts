#!/usr/bin/env bash
add-skill() {
    # Temporary return for testing
    local dir="$1"
    dir=${dir%/}
    local name=${dir##*/}
    echo "Adding skill: $dir"

    # Make symbolic link to skill name
    [[ -d "$HOME/.agents/skills/${name}" ]] || ln -s "$dir" "$HOME/.agents/skills/${name}"
    return 0
}

add-rust() {
    if [[ ! -d "$HOME/skills" ]]; then
        git clone "https://github.com/rewrite-rs/skills.git" "$HOME/skills" --single-branch
    fi
    if [[ -d "$HOME/skills" ]]; then
        # For each directory in skills, except in-progress, to get subdirectories of skill categories
        # Note: this is actually skills/skills directory
        for category in "$HOME/skills/skills"/*/; do
            local dir=${category%/}
            local name=${dir##*/}
            [[ "$name" == "in-progress" ]] && continue
            for skill in "$dir"/*/; do
                add-skill "$skill"
            done
        done
        return 0
    fi
    return 1
}

main() {
    mkdir -p "$HOME/.agents/skills"
    add-rust
    return $?
}

main
exit $?