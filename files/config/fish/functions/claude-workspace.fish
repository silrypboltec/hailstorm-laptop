function claude-workspace
    set project (basename $PWD)

    if set -q ZELLIJ
        echo "Already inside a Zellij session."
        return 1
    end

    zellij --session "$project" --layout claude
end
