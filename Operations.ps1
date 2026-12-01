# Zapret Control by @gramila77. Upstream profiles and binaries belong to their respective authors.
$baseline = @'
__BASELINE_JSON__
'@ | ConvertFrom-Json
$versionStore = Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'ZapretControl\versions'
$operation = @{ Process = $null; Readers = @(); Job = $null; Release = $null; Mode = ''; Path = ''; Temp = $null; Automatic = $false }

function Assert-PlainPath([string]$Path) {
    $item = [IO.Path]::GetFullPath($Path)
    while ($item) {
        if ((Test-Path -LiteralPath $item) -and ((Get-Item -Force -LiteralPath $item).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Для защищённой сборки требуется обычная локальная папка без ссылок.'
        }
        $item = [IO.Path]::GetDirectoryName($item)
    }
}

function Get-ProtectedRoot([string]$Source) {
    Assert-PlainPath $versionStore
    if ($Source -and [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Source)) -eq $versionStore) {
        Assert-PlainPath $Source
        return $Source
    }
    if (-not (Test-ZapretFolder $Source) -or [IO.File]::ReadAllText((Join-Path $Source 'service.bat')) -notmatch '(?m)^set "LOCAL_VERSION=1\.10\.4"\r?$') {
        throw 'Выбери проверенную сборку из Program Files или скачай актуальную версию через GitHub.'
    }
    $dest = Join-Path $versionStore 'zapret-discord-youtube-1.10.4'
    Assert-PlainPath $dest
    if (Test-ZapretFolder $dest) { return $dest }
    [void][IO.Directory]::CreateDirectory($versionStore)
    $stage = Join-Path $versionStore ('.import-' + [Guid]::NewGuid().ToString('N'))
    try {
        foreach ($entry in $baseline.PSObject.Properties) {
            $from = Join-Path $Source $entry.Name
            $to = Join-Path $stage $entry.Name
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
            if ($entry.Name -eq 'utils\check_updates.enabled' -and -not [IO.File]::Exists($from)) { continue }
            [IO.File]::Copy($from,$to)
            if ($entry.Name -notlike 'lists\*' -and (Get-FileHash -LiteralPath $to).Hash -ne $entry.Value) { throw "Файл отличается от официальной сборки: $($entry.Name)" }
        }
        foreach ($name in 'list-general-user.txt','list-exclude-user.txt','ipset-exclude-user.txt') {
            $from = Join-Path $Source "lists\$name"
            if ([IO.File]::Exists($from)) { [IO.File]::Copy($from,(Join-Path $stage "lists\$name")) }
        }
        $game = Join-Path $Source 'utils\game_filter.enabled'
        if ([IO.File]::Exists($game)) {
            $lines = [IO.File]::ReadAllLines($game)
            foreach ($line in $lines) {
                if ($line -notmatch '^(mode=(disabled|all|tcp|udp)|(tcp|udp)=[0-9,-]+|all|tcp|udp)$') { throw 'Некорректные параметры игрового фильтра.' }
            }
            [IO.File]::WriteAllLines((Join-Path $stage 'utils\game_filter.enabled'),$lines)
        }
        [IO.Directory]::Move($stage,$dest)
        return $dest
    } finally { if ([IO.Directory]::Exists($stage)) { [IO.Directory]::Delete($stage,$true) } }
}

function Open-Operation([string]$Title,[string]$Hint) {
    if ($operation.Process -or $operation.Job) {
        Change-Page 4
        throw 'Сначала заверши текущую операцию.'
    }
    Change-Page 4
    $operation.Title = $Title
    $ui.NavOperation.Visibility = 'Visible'
    $ui.PageTitle.Text = $Title
    $ui.OperationState.Text = $Title
    $ui.OperationHint.Text = $Hint
    $ui.OperationOutput.Clear()
    $ui.OperationOutput.IsReadOnly = $true
    $ui.OperationInput.Clear()
    $ui.OperationEntry.Visibility = 'Collapsed'
    $ui.OperationApply.Visibility = 'Collapsed'
    $ui.ReleaseLink.Visibility = 'Collapsed'
    $operation.Mode = ''
}

function Set-OperationAction([string]$Mode,[string]$Label) {
    $operation.Mode = $Mode
    $ui.OperationApply.Content = $Label
    $ui.OperationApply.Visibility = 'Visible'
}

function Open-Editor([string]$Path,[string]$Title) {
    Open-Operation $Title 'Одна запись на строку. Сохрани, чтобы применить изменения.'
    if ([IO.File]::Exists($Path)) { $ui.OperationOutput.Text = [IO.File]::ReadAllText($Path) }
    $operation.Path = $Path
    $ui.OperationOutput.IsReadOnly = $false
    Set-OperationAction 'edit' 'Сохранить'
}

function Start-ServiceOperation([int]$Number) {
    $labels = @{
        1='Установить службу'; 2='Удалить службы'; 3='Состояние служб'; 5='Фильтр IPSet'
        7='Активные фейки'; 8='Обновить список IPSet'; 11='Диагностика'; 12='Тестирование профилей'
    }
    Open-Operation $labels[$Number] 'Ход операции и запросы исходного инструмента отображаются здесь.'
    $root = Get-ProtectedRoot $state.Root
    if ($root -ne $state.Root -and $Number -in @(1,5,7,8)) {
        if (Get-Process -Name winws -ErrorAction SilentlyContinue) { throw 'Останови Zapret на главной, чтобы перейти на проверенную сборку.' }
        Put-Root $root $state.Selected
        Write-Preferences
    }
    $interactive = $Number -in @(1,7,11,12)
    $psi = [Diagnostics.ProcessStartInfo]::new()
    if ($Number -eq 12) {
        if (Get-Process -Name winws -ErrorAction SilentlyContinue) { throw 'Перед тестированием выключи работающий Zapret на главной.' }
        $original = Join-Path $root 'utils\test zapret.ps1'
        $content = [IO.File]::ReadAllText($original).Replace('-WindowStyle Minimized','-WindowStyle Hidden')
        $operation.Temp = Join-Path (Split-Path $original -Parent) ('zapret-control-test-' + [Guid]::NewGuid().ToString('N') + '.ps1')
        [IO.File]::WriteAllText($operation.Temp,$content,[Text.UTF8Encoding]::new($true))
        $psi.FileName = Join-Path $PSHOME 'powershell.exe'
        $psi.Arguments = '-NoProfile -ExecutionPolicy RemoteSigned -File "{0}"' -f $operation.Temp
    } else {
        $source = [IO.File]::ReadAllText((Join-Path $root 'service.bat'))
        $prompt = '(?im)^\s*set /p "?menu_choice=[^\r\n]*'
        if ($source -notmatch $prompt -or $source -notmatch ('(?im)^\s*if "%menu_choice%"=="{0}" goto ' -f $Number)) {
            throw 'Формат service.bat в этой сборке отличается. Команда требует адаптации.'
        }
        $body = $source -replace $prompt,'set "menu_choice=%~2"' -replace '(?i)goto menu\b','exit /b'
        $body = $body -replace '(?im)^(\s*)(pause|cls)(?=\s*$)','$1rem $2'
        $operation.Temp = Join-Path $root ('service-control-' + [Guid]::NewGuid().ToString('N') + '.bat')
        Write-LocalFile $operation.Temp $body
        $psi.FileName = $cmd
        $psi.Arguments = '/d /c ""{0}" admin {1}"' -f $operation.Temp,$Number
        $psi.StandardOutputEncoding = [Text.Encoding]::GetEncoding(437)
        $psi.StandardErrorEncoding = $psi.StandardOutputEncoding
    }
    $psi.WorkingDirectory = $root
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardInput = $true
    try { $process = [Diagnostics.Process]::Start($psi) }
    catch { [IO.File]::Delete($operation.Temp); $operation.Temp = $null; throw }
    $operation.Process = $process
    $operation.CommandNumber = $Number
    $operation.Readers = foreach ($reader in @($process.StandardOutput,$process.StandardError)) {
        $buffer = New-Object 'char[]' 4096
        @{ Reader = $reader; Buffer = $buffer; Read = $reader.ReadAsync($buffer,0,$buffer.Length) }
    }
    $ui.OperationState.Text = 'Выполняется'
    if ($interactive) {
        $ui.OperationEntry.Visibility = 'Visible'
        $ui.OperationHint.Text = 'Когда появится запрос, введи ответ и нажми Enter. Пустой ответ выбирает указанное значение по умолчанию.'
    } else { $process.StandardInput.Close() }
}

function Send-OperationInput {
    $process = $operation.Process
    if (-not $process -or $process.HasExited) { return }
    $line = $ui.OperationInput.Text
    $pattern = switch ($operation.CommandNumber) {
        11 { '^[yYnN]?$' }
        7 { '^([0-9]+( [0-9]+)?)?$' }
        12 { '^[0-9, -]*$' }
        default { '^[0-9]*$' }
    }
    if ($line -notmatch $pattern) { throw 'Введи номер варианта или ответ из показанного меню.' }
    $process.StandardInput.WriteLine($line)
    $ui.OperationOutput.AppendText("> $line`r`n")
    $ui.OperationInput.Clear()
    [void]$ui.OperationInput.Focus()
}

function Update-Operation {
    if ($operation.Process) {
        foreach ($stream in $operation.Readers) {
            for ($chunk = 0; $chunk -lt 32 -and $stream.Read -and $stream.Read.IsCompleted; $chunk++) {
                $read = $stream.Read.GetAwaiter().GetResult()
                if (-not $read) { $stream.Read = $null; break }
                $ui.OperationOutput.AppendText([string]::new($stream.Buffer,0,$read))
                $ui.OperationOutput.ScrollToEnd()
                $stream.Read = $stream.Reader.ReadAsync($stream.Buffer,0,$stream.Buffer.Length)
            }
        }
        if ($operation.Process.HasExited -and -not ($operation.Readers | Where-Object { $_.Read })) {
            $code = $operation.Process.ExitCode
            $operation.Process.Dispose()
            $operation.Process = $null
            if ($operation.Temp) { [IO.File]::Delete($operation.Temp); $operation.Temp = $null }
            $ui.OperationEntry.Visibility = 'Collapsed'
            $ui.OperationState.Text = if ($code -eq 0) { 'Завершено' } else { "Завершено с кодом $code" }
        }
    }
    if ($operation.Job -and $operation.Job.Invocation.IsCompleted) {
        $job = $operation.Job
        $operation.Job = $null
        try { & $job.Finish ($job.Shell.EndInvoke($job.Invocation)) }
        catch { $ui.OperationState.Text = 'Операция не завершена'; $ui.OperationOutput.Text = $_.Exception.Message }
        finally { $job.Shell.Dispose() }
    }
}

function Start-OperationJob([scriptblock]$Work,[object[]]$Arguments,[scriptblock]$Finish) {
    $runner = [PowerShell]::Create()
    [void]$runner.AddScript("`$ErrorActionPreference = 'Stop'`n& {`n" + $Work.ToString() + "`n} @args")
    foreach ($argument in $Arguments) { [void]$runner.AddArgument($argument) }
    try { $operation.Job = @{ Shell = $runner; Invocation = $runner.BeginInvoke(); Finish = $Finish } }
    catch { $runner.Dispose(); throw }
}

# Release update integration by @gramila77.
function Check-Release([bool]$Automatic = $false) {
    if (-not $Automatic) { Open-Operation 'Обновления Zapret' 'Стабильные релизы официального репозитория Flowseal.' }
    $operation.Automatic = $Automatic
    $ui.OperationState.Text = 'Связь с GitHub…'
    $local = if ($state.Root) {
        [regex]::Match([IO.File]::ReadAllText((Join-Path $state.Root 'service.bat')),'LOCAL_VERSION=(\d+\.\d+(?:\.\d+){0,2})').Groups[1].Value
    }
    Start-OperationJob {
        param($Local)
        $repo = 'Flowseal/zapret-discord-youtube'
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -UseBasicParsing -TimeoutSec 25 -Headers @{ 'User-Agent' = 'ZapretControl'; 'Accept' = 'application/vnd.github+json' }
        if ($release.tag_name -notmatch '^v?(\d+\.\d+(?:\.\d+){0,2})$' -or $release.draft -or $release.prerelease) { throw 'GitHub не вернул распознаваемый стабильный релиз.' }
        $version = $Matches[1]
        $file = "zapret-discord-youtube-$version.zip"
        $url = "https://github.com/$repo/releases/download/$($release.tag_name)/$file"
        $asset = $release.assets | Where-Object { $_.name -ceq $file -and $_.browser_download_url -ceq $url -and $_.state -eq 'uploaded' } | Select-Object -First 1
        $digest = if ($asset.digest -match '^sha256:([a-fA-F0-9]{64})$') { $Matches[1] }
        [pscustomobject]@{
            Version = $version; Local = $Local; Changes = $release.body
            Link = "https://github.com/$repo/releases/tag/$($release.tag_name)"
            Newer = -not $Local -or [version]$version -gt [version]$Local
            Asset = $url; Digest = $digest; Size = $asset.size
        }
    } -Arguments @([string]$local) -Finish {
        param($Result)
        $release = $Result[0]
        $operation.Release = $release
        $ui.ReleaseLink.Visibility = 'Visible'
        $ui.OperationState.Text = if ($release.Newer) { "Доступна версия $($release.Version)" } else { "Установлена актуальная версия $($release.Local)" }
        $ui.OperationHint.Text = 'Текущая сборка сохраняется. Для переключения нужно отдельное подтверждение в приложении.'
        $ui.OperationOutput.Text = "GitHub · $($release.Version)`r`n`r`n" + $release.Changes
        if ($release.Newer -and $release.Digest -and $release.Size -gt 0 -and $release.Size -le 100MB) {
            if ($operation.Automatic) {
                $cached = Join-Path $versionStore ("zapret-discord-youtube-" + $release.Version)
                if (Test-ZapretFolder $cached) { $operation.PendingRoot = $cached }
                else { Download-Release }
            } else { Set-OperationAction 'download' 'Скачать обновление' }
        } elseif ($release.Newer) { $ui.OperationHint.Text = 'У релиза нет ZIP с контрольной суммой. Открой страницу релиза, чтобы посмотреть доступные файлы.' }
    }
}

function Update-AutomaticProfiles {
    if ($operation.Process -or $operation.Job -or $state.Pending -or -not $state.Root) { return }
    $updatesEnabled = Test-Path -LiteralPath (Join-Path $state.Root 'utils\check_updates.enabled')
    if (-not $updatesEnabled) { $operation.PendingRoot = $null; $operation.NextCheck = $null; return }
    if ($operation.PendingRoot) {
        if ($state.Worker -or $state.OtherWorker) {
            if ($state.Boot.Enabled -and -not $state.Boot.Conflict -and $state.Boot.Folder -ne $operation.PendingRoot -and
                $state.Boot.Profile -in @(Read-Profiles $operation.PendingRoot)) {
                Save-Boot $true $state.Boot.Profile $operation.PendingRoot
                $state.Boot = Read-Boot (Get-BootTask)
                Put-Boot
            }
            return
        }
        if ($operation.Mode -eq 'edit') { return }
        $next = $operation.PendingRoot
        $operation.PendingRoot = $null
        Assert-PlainPath $next
        $previous = $state.Root
        $profile = $state.Selected
        $boot = $state.Boot
        Put-Root $next $profile
        try {
            if ($boot.Enabled -and -not $boot.Conflict -and $boot.Profile -in $state.Profiles) {
                Save-Boot $true $boot.Profile
                $state.Boot = Read-Boot (Get-BootTask)
                Put-Boot
            }
            Write-Preferences
        } catch { Put-Root $previous $profile; throw }
        Show-Feedback 'Профили обновлены. Новая версия готова к запуску.'
        return
    }
    if ($state.Page -ne 0 -or ($operation.NextCheck -and [DateTime]::UtcNow -lt $operation.NextCheck)) { return }
    $operation.NextCheck = [DateTime]::UtcNow.AddHours(6)
    Check-Release $true
}

function Download-Release {
    $release = $operation.Release
    $base = $versionStore
    Assert-PlainPath $base
    $ui.OperationState.Text = 'Скачивание и проверка SHA-256…'
    $ui.OperationApply.Visibility = 'Collapsed'
    Start-OperationJob {
        param($Url,$Digest,$Size,$Version,$Base,$Current)
        [void][IO.Directory]::CreateDirectory($Base)
        $stage = Join-Path $Base ('.download-' + [Guid]::NewGuid().ToString('N'))
        $dest = Join-Path $Base "zapret-discord-youtube-$Version"
        if (Test-Path -LiteralPath $dest) { throw 'Папка этой версии уже существует. Её можно выбрать в настройках.' }
        [void][IO.Directory]::CreateDirectory($stage)
        try {
            $zip = Join-Path $stage 'release.zip'
            Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 90 -OutFile $zip
            if ((Get-Item -LiteralPath $zip).Length -ne $Size -or (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $Digest) {
                throw 'Размер или контрольная сумма ZIP не совпадают с данными GitHub.'
            }
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            $expanded = Join-Path $stage 'content'
            $archive = [IO.Compression.ZipFile]::OpenRead($zip)
            try {
                $limit = [IO.Path]::GetFullPath($expanded).TrimEnd('\') + '\'
                if ($archive.Entries.Count -gt 4096) { throw 'Слишком много файлов в архиве.' }
                $bytes = 0L
                foreach ($entry in $archive.Entries) {
                    $path = [IO.Path]::GetFullPath((Join-Path $expanded $entry.FullName))
                    $bytes += $entry.Length
                    if ([IO.Path]::IsPathRooted($entry.FullName) -or ($entry.ExternalAttributes -band 1024) -or
                        (($entry.ExternalAttributes -shr 16) -band 0xF000) -eq 0xA000) { throw 'Ссылки и абсолютные пути в ZIP запрещены.' }
                    if ($entry.FullName.Contains(':') -or -not $path.StartsWith($limit,[StringComparison]::OrdinalIgnoreCase) -or $bytes -gt 300MB) {
                        throw 'ZIP содержит недопустимые пути или превышает размер распаковки.'
                    }
                }
            } finally { $archive.Dispose() }
            [IO.Compression.ZipFile]::ExtractToDirectory($zip,$expanded)
            $root = @(@($expanded) + @(Get-ChildItem -LiteralPath $expanded -Directory | Select-Object -ExpandProperty FullName)) |
                Where-Object { (Test-Path -LiteralPath (Join-Path $_ 'service.bat') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $_ 'bin\winws.exe') -PathType Leaf) } |
                Select-Object -First 1
            if (-not $root) { throw 'В ZIP не найдена полная сборка Zapret.' }
            foreach ($relative in @('lists\list-general-user.txt','lists\list-exclude-user.txt','lists\ipset-exclude-user.txt','utils\game_filter.enabled','utils\check_updates.enabled')) {
                if (-not $Current) { break }
                $old = Join-Path $Current $relative
                $new = Join-Path $root $relative
                if ($relative -eq 'utils\game_filter.enabled' -and [IO.File]::Exists($old)) {
                    $invalid = [IO.File]::ReadAllLines($old) | Where-Object { $_ -notmatch '^(mode=(disabled|all|tcp|udp)|(tcp|udp)=[0-9,-]+|all|tcp|udp)$' }
                    if ($invalid) { throw 'Не удалось перенести параметры фильтра.' }
                }
                if ((Test-Path -LiteralPath $old -PathType Leaf) -and (Test-Path -LiteralPath (Split-Path $new -Parent))) { [IO.File]::Copy($old,$new,$true) }
            }
            [IO.Directory]::Move($root,$dest)
            $dest
        } finally {
            if ([IO.Directory]::Exists($stage)) { [IO.Directory]::Delete($stage,$true) }
        }
    } -Arguments @($release.Asset,$release.Digest,$release.Size,$release.Version,$base,[string]$state.Root) -Finish {
        param($Result)
        $operation.Path = [string]$Result[0]
        $ui.OperationState.Text = 'Обновление скачано и проверено'
        $ui.OperationOutput.Text = $operation.Path
        $ui.OperationHint.Text = 'Останови текущий профиль на главной, затем вернись на этот экран или выбери новую папку в настройках.'
        Set-OperationAction 'activate' 'Использовать эту версию'
        if ($operation.Automatic) { $operation.PendingRoot = $operation.Path; Show-Feedback 'Обновление проверено. Профили переключатся после остановки Zapret.' }
    }
}

function Show-HostsUpdate {
    Open-Operation 'Обновление hosts' 'Загружаем рекомендуемые записи из репозитория Flowseal.'
    Start-OperationJob {
        [string](Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/Flowseal/zapret-discord-youtube/main/.service/hosts' -UseBasicParsing -TimeoutSec 25).Content
    } -Finish {
        param($Result)
        $path = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
        $old = [IO.File]::ReadAllText($path)
        $lines = foreach ($line in ([string]$Result[0] -split '\r?\n')) {
            $record = ($line -split '#',2)[0].Trim()
            if (-not $record) { continue }
            $parts = $record -split '\s+'
            $ip = $null
            if ($parts.Count -ne 2 -or -not [Net.IPAddress]::TryParse($parts[0],[ref]$ip) -or $parts[1] -notmatch '^[a-zA-Z0-9.-]+$') { continue }
            $name = [regex]::Escape($parts[1])
            if ($old -notmatch "(?im)^\s*[^#\s]+\s+[^#\r\n]*\b$name(?=\s|#|$)") { $record }
        }
        $operation.Path = $path
        $operation.HostsOriginal = $old
        $operation.HostsEntries = @($lines) -join "`r`n"
        $ui.OperationOutput.Text = $operation.HostsEntries
        $ui.OperationState.Text = if ($lines) { 'Новые записи для просмотра' } else { 'Новых записей нет' }
        if ($lines) { Set-OperationAction 'hosts' 'Добавить записи' }
    }
}

function Apply-Operation {
    switch ($operation.Mode) {
        'edit' { Write-LocalFile $operation.Path $ui.OperationOutput.Text; Show-Feedback 'Файл сохранён.' }
        'download' { Download-Release }
        'activate' {
            if (Get-Process -Name winws -ErrorAction SilentlyContinue) { throw 'Сначала выключи Zapret на главной.' }
            if (-not (Test-ZapretFolder $operation.Path)) { throw 'Папка скачанной версии недоступна.' }
            Put-Root $operation.Path $state.Selected
            Write-Preferences
            Refresh-Worker
            $ui.OperationState.Text = 'Новая версия выбрана'
            $ui.OperationApply.Visibility = 'Collapsed'
            $ui.OperationHint.Text = 'Если используешь автозапуск, выбери и сохрани новый профиль в настройках или переустанови службу.'
        }
        'hosts' {
            if ([IO.File]::ReadAllText($operation.Path) -cne $operation.HostsOriginal) { throw 'Файл hosts изменился. Открой проверку ещё раз.' }
            if ([Windows.MessageBox]::Show($window,'Добавить показанные записи в системный файл hosts?','Обновление hosts','YesNo','Question','No') -ne 'Yes') { return }
            [IO.File]::Copy($operation.Path,($operation.Path + '.zapret-' + [Guid]::NewGuid().ToString('N') + '.bak'))
            [IO.File]::AppendAllText($operation.Path,("`r`n" + $operation.HostsEntries + "`r`n"),[Text.Encoding]::ASCII)
            $ui.OperationApply.Visibility = 'Collapsed'
            $ui.OperationState.Text = 'Записи добавлены. Резервная копия сохранена.'
        }
    }
}
