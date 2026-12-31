# Run with:
# Invoke-WebRequest -Uri https://raw.githubusercontent.com/jonnysoe/install-scripts/refs/heads/main/install_skill.ps1 -UseBasicParsing -OutFile install_skill.ps1
# powershell -ExecutionPolicy RemoteSigned -File install_skill.ps1
# Or without additional download:
# Invoke-RestMethod -Uri https://raw.githubusercontent.com/jonnysoe/install-scripts/refs/heads/main/install_skill.ps1 | Invoke-Expression
# If user haven't set the execution policy, they may need to run:
# Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

function Make-Directory {
    param (
        $Path
    )

    # Create directory
    # -Force - similar to "mkdir --parents" to create nested directories
    #    https://stackoverflow.com/a/20983885
    # -ErrorAction SilentlyContinue - parents will also not error out if directory already exist
    #    https://serverfault.com/a/336139
    New-Item -Path "$Path" -Type directory -Force -ErrorAction SilentlyContinue > $null
}

function Add-Skill {
    param (
        $SkillPath
    )
    "Adding skill: $SkillPath" | Out-Host

    # Get Skill name
    $SkillName = Split-Path -Path $SkillPath -Leaf

    # Make junction link to skill name
    $LinkPath = "$env:USERPROFILE\.agents\skills\$SkillName"
    if (-Not (Test-Path $LinkPath)) {
        New-Item -ItemType Junction -Path $LinkPath -Target $SkillPath > $null
    }
}

function Add-Rust {
    if (-Not (Test-Path "$env:USERPROFILE\skills")) {
        git clone "https://github.com/rewrite-rs/skills.git" "$env:USERPROFILE\skills" --single-branch
    }
    if (Test-Path "$env:USERPROFILE\skills") {
        Push-Location "$env:USERPROFILE\skills"
        # For each directory in skills, except in-progress, to get subdirectories of skill categories
        # Note: this is actually skills/skills directory
        Get-ChildItem -Directory -Path "skills" | Where-Object { $_.Name -ne "in-progress" } | ForEach-Object {
            # Loop through all categories (subdirectories) of the current skill directory
            Get-ChildItem -Directory -Path $_.FullName| ForEach-Object {
                Add-Skill -SkillPath $_.FullName
            }
        }
        Pop-Location
        return $true
    }
    return $false
}

function Main {
    Make-Directory -Path "$env:USERPROFILE\.agents\skills"
    $ret = Add-Rust
    return $ret
}

Main
exit $?