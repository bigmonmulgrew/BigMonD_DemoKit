@echo off
setlocal DisableDelayedExpansion

rem Windows launcher
rem Pass this file's full path to PowerShell, which runs the code below the marker.
rem The exit command returns its status to the caller and ends the batch portion.
set "PORTFOLIO_SCRIPT=%~f0"
powershell.exe -NoProfile -Command "$s = [IO.File]::ReadAllText($env:PORTFOLIO_SCRIPT); & ([ScriptBlock]::Create(($s -split '(?m)^# POWERSHELL\r?$', 2)[1]))"
set "update_status=%errorlevel%"
echo(
pause
exit /b %update_status%

# POWERSHELL
$ErrorActionPreference = 'Stop'

# Keep headings on the console so they never become part of a menu selection.
function Write-Heading($title) {
    Write-Host ''
    Write-Host $title
    Write-Host ('-' * $title.Length)
}

# Project list
# Keep SubprojectsList.txt beside this script. Use one name and relative path per line.
# Example: "Real World Map Generator"  UnityProjects\Derbyshire
function Read-Projects {
    $lineNumber = 0
    foreach ($line in (Get-Content -LiteralPath 'SubprojectsList.txt' -Encoding UTF8)) {
        $lineNumber++

        # Skip blank lines and comments, including indented comments.
        if ($line -match '^\s*(#|$)') {
            continue
        }

        # Read the display name first, then the path. Either field can be quoted.
        if ($line -notmatch '^\s*(?:"([^"]+)"|([^"\s]+))\s+(?:"([^"]+)"|([^"].*?))\s*$') {
            throw "Invalid entry on line $lineNumber of SubprojectsList.txt. Expected a name and relative path."
        }

        # Each field fills one capture group: quoted or unquoted.
        $name = $Matches[1] + $Matches[2]
        $path = ($Matches[3] + $Matches[4]).Replace('\', '/')
        [pscustomobject]@{
            Name = $name
            Path = $path
        }
    }
}

# Pick the operation first so the same project menu serves all three actions.
function Select-Action {
    Write-Heading 'Manage Subprojects'
    Write-Host 'Choose an action, then choose one project or all projects.'
    Write-Host ''
    Write-Host '1. Update/Init - Update to the latest tracked version and keep the files locally.'
    Write-Host '2. deinit      - Remove local files from this PC and keep the link in the repo.'
    Write-Host '3. Update only - Download temporarily, verify the checkout, then remove local files.'
    Write-Host 'Q. Quit'

    while ($true) {
        $choice = Read-Host 'Action'
        if ($null -eq $choice) { return }
        switch ($choice.Trim()) {
            '1' { return 'Update/Init' }
            '2' { return 'deinit' }
            '3' { return 'Update only' }
            'Q' { return }
            default { Write-Host 'Choose 1, 2, 3, or Q.' }
        }
    }
}

# Project selection
function Select-Projects($projects) {
    $pageSize = 10
    $count = $projects.Count
    $pages = [int][Math]::Ceiling($count / $pageSize)
    $page = 1

    # Menu numbers start at 1 and carry across pages. Array indexes start at 0.
    while ($true) {
        $first = ($page - 1) * $pageSize + 1
        $last = [Math]::Min($first + $pageSize - 1, $count)

        Write-Heading "Projects $first-$last of $count   |   Page $page of $pages"
        for ($i = $first; $i -le $last; $i++) {
            Write-Host ('{0,3}  {1}' -f $i, $projects[$i - 1].Name)
        }

        Write-Host ''
        Write-Host '  0  All projects'
        Write-Host '<< First    < Previous    > Next    >> Last    Q Quit'

        $choice = Read-Host 'Choose a project for this action'
        if ($null -eq $choice) {
            return
        }

        switch ($choice.Trim()) {
            '0'  { return $projects }
            'Q'  { return }
            '<'  { $page = [Math]::Max(1, $page - 1) }
            '>'  { $page = [Math]::Min($pages, $page + 1) }
            '<<' { $page = 1 }
            '>>' { $page = $pages }
            default {
                $number = 0
                if ([int]::TryParse($choice, [ref]$number) -and
                    $number -ge $first -and
                    $number -le $last) {
                    return $projects[$number - 1]
                }
                Write-Host "Choose a number from $first to $last, 0, or a navigation command."
            }
        }
    }
}

# Git keeps the cached history and parent link when it removes a checkout.
function Remove-Checkout($project) {
    $path = $project.Path
    if (Test-Path -LiteralPath (Join-Path $path '.git')) {
        # Ignored files can include local settings or test output.
        $ignored = git -C $path ls-files --others --ignored --exclude-standard --directory
        if ($LASTEXITCODE -ne 0) { throw "Could not check ignored files in '$path'." }
        if ($ignored) { throw "Move or remove ignored files in '$path' before cleanup." }
    }

    Write-Host "Removing local checkout: $($project.Name)"
    git --literal-pathspecs submodule deinit -- $path
    if ($LASTEXITCODE -ne 0) { throw "Cleanup failed for '$path'. Check for local changes." }
}

# Main workflow
try {
    # Resolve project paths from the script folder, even when launched elsewhere.
    Set-Location -LiteralPath (Split-Path -LiteralPath $env:PORTFOLIO_SCRIPT)
    $projects = @(Read-Projects)
    if (!$projects.Count) {
        throw 'SubprojectsList.txt contains no projects.'
    }

    $action = Select-Action
    if (!$action) { exit 0 }
    Write-Host "`nSelected action: $action"

    $selected = @(Select-Projects $projects)
    if (!$selected.Count) {
        exit 0
    }

    $paths = @($selected | ForEach-Object { $_.Path })
    $projectNumber = 0
    foreach ($project in $selected) {
        $projectNumber++
        Write-Heading "[$projectNumber/$($selected.Count)] $($project.Name) | $action"
        $path = $project.Path

        # Git mode 160000 identifies a submodule pointer. Stage 0 means the index has a resolved entry.
        $entry = @(git --literal-pathspecs ls-files --stage -- $path)
        if ($LASTEXITCODE -ne 0 -or
            $entry.Count -ne 1 -or
            $entry[0] -notmatch '^160000 [0-9a-f]+ 0\t') {
            throw "Expected a registered submodule at '$path'. Check SubprojectsList.txt."
        }

        if ($action -eq 'deinit') {
            Remove-Checkout $project
            continue
        }

        # --init also handles a fresh clone. --remote follows the configured branch.
        Write-Host "Updating $path"
        git --literal-pathspecs submodule update --init --remote --checkout -- $path
        if ($LASTEXITCODE -ne 0) {
            throw "Update failed for '$path'."
        }

        # Confirm that the downloaded checkout resolves to a commit.
        $commit = git -C $path rev-parse --verify 'HEAD^{commit}'
        if ($LASTEXITCODE -ne 0) { throw "Could not verify the checkout at '$path'." }
        Write-Host "Verified commit: $commit"
    }

    # Deinitializing alone requires no portfolio commit or push.
    if ($action -eq 'deinit') { exit 0 }

    # Stage the selected pointers after every requested update has succeeded.
    Write-Heading 'Save portfolio links'
    git --literal-pathspecs add -- @paths
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not stage the selected submodules.'
    }

    # A quiet diff returns 0 for no changes and 1 when a commit is needed.
    git --literal-pathspecs diff --cached --quiet -- @paths
    switch ($LASTEXITCODE) {
        0 { Write-Host 'Selected submodule pointers are already current.' }
        1 {
            # Limit this commit to the selection so unrelated staged work stays staged.
            git --literal-pathspecs commit --only -m 'Sync selected portfolio subprojects' -- @paths
            if ($LASTEXITCODE -ne 0) {
                throw 'Commit failed.'
            }
        }
        default { throw 'Could not compare the selected submodule pointers.' }
    }

    Write-Heading 'Review before pushing'
    Write-Host 'The files are ready. You can test them in another window before answering.'
    if ($action -eq 'Update only') {
        Write-Host 'After you answer, temporary checkouts will be removed for either choice.'
    }
    Write-Host ''
    $answer = Read-Host 'Push the portfolio branch, including any pending commits? [y/N]'
    $pushRequested = "$answer".Trim() -in @('y', 'yes')

    if ($action -eq 'Update only') {
        Write-Heading 'Remove temporary checkouts'
        foreach ($project in $selected) {
            Write-Host ''
            Remove-Checkout $project
        }
    }

    Write-Heading 'Portfolio push'
    if ($pushRequested) {
        git push
        if ($LASTEXITCODE -ne 0) { throw 'Push failed. Local commits are available to retry.' }
    } else {
        Write-Host 'Push skipped. Any new portfolio commit is available locally.'
    }
    exit 0
} catch {
    [Console]::Error.WriteLine()
    [Console]::Error.WriteLine("Error: $($_.Exception.Message)")
    exit 1
}
