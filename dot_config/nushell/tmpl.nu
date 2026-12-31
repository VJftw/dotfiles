use std/log

export def chezmoi [content: string] {
    let chezmoiDataDir = [ (^chezmoi source-path), ".chezmoidata" ] | path join
    mkdir $chezmoiDataDir

    let chezmoiData = ^chezmoi data | from json
    let userChezmoiDataPath = ([ $chezmoiDataDir, "user.json" ] | path join)
    if not ($userChezmoiDataPath | path exists) {
        {} | to json | save -f $userChezmoiDataPath
    }
    mut userChezmoiData = (open $userChezmoiDataPath)

    for variable in ($content | parse --regex '({{([^}]*)}})' | get capture1 | str trim | uniq) {
        if not ($variable | str starts-with '.') {
            log info $"Skipped ($variable) as it is a function."
            continue
        }

        let variableKey = $variable | str substring 1..-1 | split row "." | into cell-path

        if ($chezmoiData | get -o $variableKey | is-not-empty) {
            log info $'($variableKey) = ($chezmoiData | get $variableKey)'
            $userChezmoiData = $userChezmoiData | upsert $variableKey ($chezmoiData | get $variableKey)
        } else {
            log info $'Enter new value for ($variableKey):'
            let value = (input)
            $userChezmoiData = $userChezmoiData | upsert $variableKey $value
        }
    }

    $userChezmoiData | to json | save -f $userChezmoiDataPath
    log info $"wrote ($userChezmoiDataPath)"

    let completedTemplate = ($content | ^chezmoi execute-template | complete)
    if $completedTemplate.exit_code == 0 {
        return $completedTemplate.stdout
    }

    error make {
        msg: $"Failed templating: ($completedTemplate)"
    }
}
