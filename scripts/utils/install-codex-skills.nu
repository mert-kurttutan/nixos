#!/usr/bin/env nu

def main [
  --codex-home: string = "" # Install only into this specific Codex home directory.
] {
  let home = ($env.HOME? | default "" | path expand)
  if $home == "" {
    error make { msg: "HOME is not set" }
  }

  let script_dir = ($env.CURRENT_FILE | path dirname | path expand)
  let source_dir = ($script_dir | path join ".." ".." ".agents" "skills" | path expand)
  let codex_homes = if ($codex_home | is-not-empty) {
    [($codex_home | path expand)]
  } else {
    let default_homes = [
      ($home | path join ".codex" | path expand)
      ($home | path join ".codex-work" | path expand)
    ]
    let env_home = ($env.CODEX_HOME? | default "")
    if ($env_home | is-not-empty) {
      ($default_homes | append ($env_home | path expand) | uniq)
    } else {
      $default_homes
    }
  }

  if not ($source_dir | path exists) {
    error make { msg: $"source skills directory does not exist: ($source_dir)" }
  }

  let skills = (glob --no-file ($source_dir | path join "*") | where {|path|
    (($path | path join "SKILL.md") | path exists)
  })

  if ($skills | is-empty) {
    error make { msg: $"no skills containing SKILL.md found in ($source_dir)" }
  }

  for current_codex_home in $codex_homes {
    let target_dir = ($current_codex_home | path join "skills")
    mkdir $target_dir

    for skill_dir in $skills {
      let skill_name = ($skill_dir | path basename)
      let target_skill_dir = ($target_dir | path join $skill_name)

      for source in (glob --no-dir ($skill_dir | path join "**/*")) {
        let relative = ($source | path relative-to $skill_dir)
        let target = ($target_skill_dir | path join $relative)

        mkdir ($target | path dirname)
        ^cp --no-dereference --force $source $target
      }

      print $"installed ($skill_name) -> ($target_skill_dir)"
    }
  }
}
