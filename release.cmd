@echo off
rem GitVeins release: build the installers, write the notes, publish to GitHub.
rem Usage: release.cmd [version] [normal^|standalone^|both]
setlocal
cd /d "%~dp0"
set "SELF=%~f0"
set "VER=%~1"
if not defined VER set /p "VER=Version (example 1.0.0): "
if not defined VER goto :fail
if /i "%VER:~0,1%"=="v" set "VER=%VER:~1%"
echo %VER%| findstr /r /x "[0-9][0-9.]*" >nul || (echo Use numbers and dots only, e.g. 1.0.0& goto :fail)

set "VARIANT=%~2"
if defined VARIANT goto :variant_ok
choice /c NSB /m "Installers: [N]ormal only, [S]tandalone only, [B]oth"
if errorlevel 3 (set "VARIANT=both") else if errorlevel 2 (set "VARIANT=standalone") else set "VARIANT=normal"
:variant_ok
if /i not "%VARIANT%"=="normal" if /i not "%VARIANT%"=="standalone" if /i not "%VARIANT%"=="both" (echo Build type must be normal, standalone or both.& goto :fail)

if /i "%VARIANT%"=="normal" goto :cab_ok
if exist "Microsoft.WebView2.FixedVersionRuntime.*.x64.cab" goto :cab_ok
echo WARNING: WebView2 Fixed Version x64 .cab not found, so the standalone setup cannot be built.
if /i "%VARIANT%"=="standalone" goto :fail
echo Continuing with the normal setup only.
set "VARIANT=normal"
:cab_ok

where gh >nul 2>nul || (echo Install GitHub CLI: winget install GitHub.cli& goto :fail)
gh auth status >nul 2>nul || (echo Sign in first: gh auth login& goto :fail)

rem Repository address comes from GitHub, so forks and renames work
set "REPO_URL="
for /f "delims=" %%u in ('gh repo view --json url -q .url') do set "REPO_URL=%%u"
if not defined REPO_URL (echo Could not read the GitHub repository address.& goto :fail)
rem The release tag needs a commit that GitHub already has. Nothing is committed or pushed here.
git fetch -q
set "SHA="
for /f %%h in ('git rev-parse HEAD') do set "SHA=%%h"
git branch -r --contains HEAD 2>nul | findstr . >nul && goto :shaok
echo Note: your latest commit is not on GitHub, so the tag will use the last pushed one.
set "SHA="
for /f %%h in ('git merge-base HEAD "@{upstream}"') do set "SHA=%%h"
if not defined SHA for /f %%h in ('git rev-parse origin/HEAD') do set "SHA=%%h"
if not defined SHA (echo No pushed commit found for the release tag.& goto :fail)
:shaok
git status --porcelain --untracked-files=no | findstr . >nul && echo Note: you have uncommitted changes. They will be in the installers but not in the tagged source.

if exist Release-Files rmdir /s /q Release-Files
mkdir Release-Files || goto :fail
if exist build-logs rmdir /s /q build-logs
mkdir build-logs || goto :fail
if exist release-work rmdir /s /q release-work
mkdir release-work || goto :fail

echo === Windows build ===
set "GITVEINS_VERSION=%VER%"
set "GITVEINS_SKIP_STANDALONE="
if /i "%VARIANT%"=="normal" set "GITVEINS_SKIP_STANDALONE=1"
powershell -NoProfile -Command "cmd /c '.\build-release.cmd < nul 2>&1' | Tee-Object -FilePath build-logs\windows.log; exit $LASTEXITCODE"
if errorlevel 1 goto :buildfail

if /i "%VARIANT%"=="standalone" goto :copy_standalone
if not exist "MicrosoftEdgeWebview2Setup.exe" (echo The WebView2 installer was not downloaded, so the normal setup is incomplete.& goto :buildfail)
copy /y "release\GitVeins-Setup.exe" Release-Files\ >nul || goto :buildfail
if /i "%VARIANT%"=="normal" goto :copied
:copy_standalone
copy /y "release\GitVeins-Standalone-Setup.exe" Release-Files\ >nul || goto :buildfail
:copied

rem ---- Checksums and release notes (PowerShell part at the end of this file) ----
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (([IO.File]::ReadAllText($env:SELF) -split '(?m)^#PS\r?$')[1])"
if errorlevel 1 goto :fail

echo.
echo ================ FILES CREATED ================
powershell -NoProfile -Command "Get-ChildItem Release-Files | ForEach-Object { '{0,9:N2} MB  {1}' -f ($_.Length/1MB), $_.Name }"
call :summary
echo.
echo ================ RELEASE NOTES ================
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::UTF8; Get-Content release-notes.md -Encoding UTF8"
echo ===============================================
echo.
choice /c PD /m "[P]ublish v%VER% to GitHub or [D]iscard"
if errorlevel 2 goto :discard

gh release view v%VER% >nul 2>nul
if errorlevel 1 goto :create
gh release upload v%VER% Release-Files/* --clobber
if errorlevel 1 goto :fail
gh release edit v%VER% --notes-file release-notes.md
if errorlevel 1 goto :fail
goto :done

:create
gh release create v%VER% Release-Files/* --target %SHA% --title "GitVeins %VER%" --notes-file release-notes.md
if errorlevel 1 goto :fail

:done
if exist release-notes.md del release-notes.md
if exist release-work rmdir /s /q release-work
echo.
echo Released v%VER%: %REPO_URL%/releases/tag/v%VER%
pause
exit /b 0

:discard
rmdir /s /q Release-Files
if exist release-notes.md del release-notes.md
if exist release-work rmdir /s /q release-work
echo Discarded. Nothing was published.
pause
exit /b 0

:buildfail
call :summary

:fail
echo Release failed.
pause
exit /b 1

:summary
echo.
echo ============= ERRORS AND WARNINGS =============
powershell -NoProfile -Command "foreach($k in 'error','warning'){ $p='\b'+$k+'( [A-Z]+\d+)?:|\b'+$k+' on line'; $m=@(Get-ChildItem build-logs\*.log | Select-String -Pattern $p | ForEach-Object { $_.Line.Trim() } | Select-Object -Unique); ('{0}S: {1}' -f $k.ToUpper(), $m.Count); $m | Select-Object -First 8 | ForEach-Object { '  '+$_ } }"
echo Full logs are in the build-logs folder.
exit /b 0

#PS
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$ver = $env:VER; $tag = "v$ver"; $repo = $env:REPO_URL
$root = (Get-Location).Path
$out = Join-Path $root 'Release-Files'
$work = Join-Path $root 'release-work'

function Invoke-Gh { $r = & gh @args; if ($LASTEXITCODE -ne 0) { throw "gh $args failed" }; $r }
function Save($path, $text) { [IO.File]::WriteAllText($path, $text) }   # UTF-8 without BOM

# Existing releases (needed to keep files and notes already published)
$list = @((Invoke-Gh release list --limit 100 --json 'tagName,isDraft') -join "`n" | ConvertFrom-Json | ForEach-Object { $_ })
$prev = $list | Where-Object { -not $_.isDraft -and $_.tagName -ne $tag } | Select-Object -First 1 -ExpandProperty tagName
$assets = @(); $oldBody = ''
if (@($list | ForEach-Object { $_.tagName }) -contains $tag) {
    $rel = (Invoke-Gh release view $tag --json 'assets,body') -join "`n" | ConvertFrom-Json
    $assets = @($rel.assets | ForEach-Object { $_.name })
    $oldBody = ([string]$rel.body).Replace("`r", '')
    if ($assets -contains 'SHA256SUMS.txt') { Invoke-Gh release download $tag -p SHA256SUMS.txt -O (Join-Path $work 'old-sums.txt') | Out-Null }
}

# Checksums: new files, plus lines for files already on the release
$new = @(Get-ChildItem $out -Filter *.exe)
$sums = @($new | ForEach-Object { '{0}  {1}' -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower(), $_.Name })
$oldSums = Join-Path $work 'old-sums.txt'
if (Test-Path $oldSums) {
    $names = @($new | ForEach-Object { $_.Name })
    $sums += @(Get-Content $oldSums | Where-Object { $_.Trim() -and ($names -notcontains ($_ -split '\s+', 2)[1].TrimStart('*')) })
}
Save (Join-Path $out 'SHA256SUMS.txt') (($sums -join "`n") + "`n")

# Install section, only for installers that exist
$all = @($new | ForEach-Object { $_.Name }) + $assets
$url = "$repo/releases/download/$tag"
$i = @('<!-- install:start -->', '## Install', '', 'Windows 10 (1809+) or 11, 64-bit. Download and run one installer.', '')
if ($all -contains 'GitVeins-Setup.exe') {
    $i += "- [**GitVeins-Setup.exe**]($url/GitVeins-Setup.exe): small. Downloads Microsoft WebView2 if your PC does not have it."
}
if ($all -contains 'GitVeins-Standalone-Setup.exe') {
    $i += "- [**GitVeins-Standalone-Setup.exe**]($url/GitVeins-Standalone-Setup.exe): larger, includes WebView2 and installs offline."
}
$i += @('', 'Opening repositories needs [Git](https://git-scm.com/downloads).', '',
        'To check a download, compare its hash with `SHA256SUMS.txt`:', '```powershell', 'Get-FileHash .\<file name>', '```', '<!-- install:end -->')
$install = $i -join "`n"

# What's Changed and contributors. GitHub lists only pull requests; without any, list the commits.
$genArgs = @('api', 'repos/{owner}/{repo}/releases/generate-notes', '-f', "tag_name=$tag", '-f', "target_commitish=$($env:SHA)")
if ($prev) { $genArgs += @('-f', "previous_tag_name=$prev") }
$changes = ((Invoke-Gh @genArgs) -join "`n" | ConvertFrom-Json).body.Replace("`r", '')
if ($prev -and $changes -notmatch "What's Changed") {
    $commits = ((Invoke-Gh api "repos/{owner}/{repo}/compare/$prev...$($env:SHA)") -join "`n" | ConvertFrom-Json).commits
    $l = @("## What's Changed"); $people = @()
    foreach ($c in $commits) {
        if ($c.author) { $who = '@' + $c.author.login; $people += $who } else { $who = $c.commit.author.name }
        $l += '* ' + ($c.commit.message -split "`r?`n")[0] + " by $who in $($c.sha)"
    }
    $people = @($people | Select-Object -Unique)
    if ($people.Count) { $l += @('', '## Contributors', ($people -join ', ')) }
    $l += @('', "**Full Changelog**: $repo/compare/$prev...$tag")
    $changes = $l -join "`n"
}
$changesBlock = "<!-- changes:start -->`n$($changes.Trim())`n<!-- changes:end -->"

# Keep text you wrote on the release page; replace only the marked blocks
function Swap($body, $name, $block) {
    $p = "(?s)<!-- ${name}:start -->.*?<!-- ${name}:end -->"
    $m = [regex]::Match($body, $p)
    if ($m.Success) { return $body.Remove($m.Index, $m.Length).Insert($m.Index, $block) }
    return $null
}
if ($oldBody.Trim()) {
    $body = Swap $oldBody 'install' $install
    if ($null -eq $body) { $body = "$install`n`n$oldBody" }
    $swapped = Swap $body 'changes' $changesBlock
    if ($null -ne $swapped) { $body = $swapped }
} else {
    $body = "$install`n`n$changesBlock"
}
Save (Join-Path $root 'release-notes.md') ($body.TrimEnd() + "`n")
