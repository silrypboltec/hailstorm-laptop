function __olrun_model_names
    command ollama ls | awk 'NR > 1 {print $1}'
end

complete -c olrun -f -n '__fish_is_nth_token 1' -a '(__olrun_model_names)'
