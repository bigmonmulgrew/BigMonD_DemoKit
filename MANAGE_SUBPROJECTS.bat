@echo off
setlocal DisableDelayedExpansion

rem Windows launcher
rem Pass this file's full path to PowerShell, which runs the code below the marker.
rem The exit command returns its status to the caller and ends the batch portion.
set "PORTFOLIO_SCRIPT=%~f0"
powershell.exe -NoProfile -Command "$s = [IO.File]::ReadAllText($env:PORTFOLIO_SCRIPT); & ([ScriptBlock]::Create(($s -split '(?m)^# POWERSHELL\r?$', 2)[1]))"
exit /b %errorlevel%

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
    Write-Host 'Choose an action for your portfolio.'
    Write-Host ''
    Write-Host '1. Update/Init - Update to the latest tracked version and keep the files locally.'
    Write-Host '2. deinit      - Remove local files from this PC and keep the link in the repo.'
    Write-Host '3. Update only - Download temporarily, verify the checkout, then remove local files.'
    Write-Host '4. Add new submodule'
    Write-Host 'Q. Quit'

    while ($true) {
        $choice = Read-Host 'Action'
        if ($null -eq $choice) { return }
        switch ($choice.Trim()) {
            '1' { return 'Update/Init' }
            '2' { return 'deinit' }
            '3' { return 'Update only' }
            '4' { return 'Add new submodule' }
            'Q' { return }
            default { Write-Host 'Choose 1, 2, 3, 4, or Q.' }
        }
    }
}

# Project selection
function Select-Items($items, $label, $zeroLabel, $prompt, [switch]$PickFolder) {
    $pageSize = 10
    $count = $items.Count
    $pages = [Math]::Max(1, [int][Math]::Ceiling($count / $pageSize))
    $page = 1

    # Menu numbers start at 1 and carry across pages. Array indexes start at 0.
    while ($true) {
        $first = ($page - 1) * $pageSize + 1
        $last = [Math]::Min($first + $pageSize - 1, $count)

        if ($count) { Write-Heading "$label $first-$last of $count   |   Page $page of $pages" }
        else { Write-Heading "No eligible $label" }
        for ($i = $first; $i -le $last; $i++) {
            Write-Host ('{0,3}  {1}' -f $i, $items[$i - 1].Name)
        }

        Write-Host ''
        Write-Host "  0  $zeroLabel"
        Write-Host '<< First    < Previous    > Next    >> Last    Q Cancel'

        $choice = Read-Host $prompt
        if ($null -eq $choice) {
            return
        }

        switch ($choice.Trim()) {
            '0'  {
                if ($PickFolder) { return 'new' }
                return $items
            }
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
                    return $items[$number - 1]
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

# Folder names are compared without regard to case.
Set-Variable -Name ExcludedFolders -Option Constant -Value @(
    'BigMonD_DemoKit', 'Documentation', 'readme', 'UnityPackages', 'Images'
)

function Test-FolderName([string]$name) {
    return ($name -and $name.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -lt 0 -and
        $name -notmatch '[. ]$|^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)' -and
        $name -ne '.git')
}

function Add-PortfolioSubmodule($projects) {
    Write-Heading 'Add new submodule'
    $url = (Read-Host 'Git URL (Enter to cancel)').Trim()
    if (!$url) { return }

    # Both HTTPS and SSH clone URLs end with the repository name, often plus .git.
    $repoName = ($url.TrimEnd('/') -split '[/\\:]')[-1] -replace '\.git$', ''
    if (!(Test-FolderName $repoName)) { throw 'The Git URL must end with a valid repository name.' }

    $folders = @(Get-ChildItem -Directory | Where-Object {
        $ExcludedFolders -notcontains $_.Name -and
        !($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -and
        !(Test-Path -LiteralPath (Join-Path $_.FullName '.git')) -and
        $projects.Path -notcontains $_.Name
    } | Sort-Object Name)

    # The project and folder pickers share the same paging and navigation keys.
    $picked = @(Select-Items $folders 'Folders' 'Create a new folder' 'Choose a parent folder' -PickFolder)
    if (!$picked.Count) { return }
    if ($picked[0] -is [string]) {
        $folder = (Read-Host 'New top-level folder name (Enter to cancel)').Trim()
        if (!$folder) { return }
        if (!(Test-FolderName $folder) -or $ExcludedFolders -contains $folder -or
            (Test-Path -LiteralPath $folder)) {
            throw 'Choose an unused, non-excluded top-level folder name.'
        }
    } else {
        $folder = $picked[0].Name
    }

    $path = "$folder/$repoName"
    if (($projects.Path -contains $path) -or (Test-Path -LiteralPath $path)) {
        throw "The destination '$path' is already in use."
    }
    Write-Host "Destination: $path"
    $menuName = (Read-Host 'Menu name (Enter to cancel)').Trim()
    if (!$menuName) { return }
    if ($menuName.Contains('"')) { throw 'Use a menu name without double quotes.' }

    # Preserve existing edits to the shared files for manual review if necessary.
    $list = 'SubprojectsList.txt'
    $priorChanges = @(git status --porcelain -- .gitmodules $list)
    if ($LASTEXITCODE -ne 0) { throw 'Could not check the portfolio files.' }

    # A failed checkout can leave the child repository in the parent's Git directory.
    # Reuse only a matching cache at an untracked, non-ignored destination.
    $cache = git rev-parse --git-path "modules/$path"
    if ($LASTEXITCODE -ne 0) { throw 'Could not locate the submodule cache.' }
    $addOptions = @()
    if (Test-Path -LiteralPath $cache) {
        $cacheConfig = Join-Path $cache 'config'
        $origin = @(git config --file $cacheConfig --get-all remote.origin.url)
        if ($LASTEXITCODE -ne 0 -or $origin.Count -ne 1 -or $origin[0] -cne $url) {
            throw "The cached origin for '$path' does not match the entered URL. Check the URL before retrying."
        }
        $tracked = @(git --literal-pathspecs ls-files -- $path)
        if ($LASTEXITCODE -ne 0 -or $tracked.Count) { throw "Cannot reuse the cache at tracked path '$path'." }
        git check-ignore --quiet -- $path
        if ($LASTEXITCODE -ne 1) { throw "Cannot reuse the cache at '$path'. Check the portfolio ignore rules." }

        Write-Host 'Found the matching cached repository. Git will reuse it for this checkout.'
        $addOptions = @('--force')
    }
    git submodule add @addOptions -- $url $path
    if ($LASTEXITCODE -ne 0) { throw "Git could not add '$path'. The list was not changed." }

    # The old last entry might not end in a newline. Keep it on its own line.
    $listPath = Join-Path (Get-Location).Path $list
    $oldText = if ([IO.File]::Exists($listPath)) { [IO.File]::ReadAllText($listPath) }
    $entry = '"{0}"  "{1}"' -f $menuName, $path
    $newline = [Environment]::NewLine
    if ($oldText -and $oldText -notmatch '[\r\n]$') { $entry = $newline + $entry }
    [IO.File]::AppendAllText($listPath, $entry + $newline)
    git add -- $list
    if ($LASTEXITCODE -ne 0) { throw "Registration succeeded. Stage '$list' before committing." }

    Write-Host "Added '$menuName' to the project menu."
    if ($priorChanges.Count) {
        Write-Host 'The shared files had existing edits. Review and commit the staged registration manually.'
        return
    }
    git --literal-pathspecs commit --only -m "Add $menuName to portfolio" -- .gitmodules $list $path
    if ($LASTEXITCODE -ne 0) { throw 'Registration is staged. Review git status before retrying the commit.' }
    Publish-Portfolio (Confirm-Push 'Add new submodule')
}

function Confirm-Push($action) {
    Write-Heading 'Review before pushing'
    Write-Host 'The files are ready. You can test them in another window before answering.'
    if ($action -eq 'Update only') {
        Write-Host 'After you answer, temporary checkouts will be removed for either choice.'
    }
    Write-Host ''
    $answer = Read-Host 'Push the portfolio branch, including any pending commits? [y/N]'
    return "$answer".Trim() -in @('y', 'yes')
}

function Publish-Portfolio($pushRequested) {
    Write-Heading 'Portfolio push'
    if ($pushRequested) {
        git push
        if ($LASTEXITCODE -ne 0) { throw 'Push failed. Local commits are available to retry.' }
    } else {
        Write-Host 'Push skipped. Any new portfolio commit is available locally.'
    }
}

# Run one action with a fresh copy of the project list.
function Invoke-MenuAction($action) {
    $projects = @()
    if (Test-Path -LiteralPath 'SubprojectsList.txt') { $projects = @(Read-Projects) }

    if ($action -eq 'Add new submodule') {
        Add-PortfolioSubmodule $projects
        return
    }
    if (!$projects.Count) { throw 'There are no listed projects. Choose Add new submodule first.' }

    Write-Host "`nSelected action: $action"
    $selected = @(Select-Items $projects 'Projects' 'All projects' 'Choose a project for this action')
    if (!$selected.Count) {
        return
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
    if ($action -eq 'deinit') { return }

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

    $pushRequested = Confirm-Push $action

    if ($action -eq 'Update only') {
        Write-Heading 'Remove temporary checkouts'
        foreach ($project in $selected) {
            Write-Host ''
            Remove-Checkout $project
        }
    }

    Publish-Portfolio $pushRequested
}

# Leave the output visible until the user is ready for the next action.
while ($true) {
    $action = Select-Action
    if (!$action) { exit 0 }

    try {
        Set-Location -LiteralPath (Split-Path -LiteralPath $env:PORTFOLIO_SCRIPT)
        Invoke-MenuAction $action
    } catch {
        [Console]::Error.WriteLine()
        [Console]::Error.WriteLine("Error: $($_.Exception.Message)")
    }

    Write-Host ''
    Write-Host 'Press any key to return to the main menu . . .'
    [void][Console]::ReadKey($true)
    Clear-Host
}
