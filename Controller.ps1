param([string]$ZapretFolder, [string]$RenderFolder, [string]$VerifyFile)
# Zapret Control · @gramila77

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin -and -not $RenderFolder) {
    try {
        $powerShell = Join-Path $PSHOME 'powershell.exe'
        $arguments = '-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy RemoteSigned -File "{0}"' -f $PSCommandPath
        if ($ZapretFolder) { $arguments += ' -ZapretFolder "{0}"' -f $ZapretFolder.TrimEnd('\') }
        if ($VerifyFile) { $arguments += ' -VerifyFile "{0}"' -f $VerifyFile }
        $parameters = @{ FilePath = $powerShell; ArgumentList = $arguments; Verb = 'RunAs'; WindowStyle = 'Hidden' }
        if ($VerifyFile) {
            $verification = Start-Process @parameters -Wait -PassThru
            exit $verification.ExitCode
        }
        Start-Process @parameters
    } catch {
        if ($VerifyFile) { $_.ToString() | Set-Content ($VerifyFile + '.error.txt'); exit 1 }
        if ($_.Exception.NativeErrorCode -ne 1223 -and $_.Exception.InnerException.NativeErrorCode -ne 1223) {
            [void][Windows.MessageBox]::Show($_.Exception.Message, 'Zapret Control')
        }
    }
    return
}

$appTitle = 'Zapret Control'
$taskName = 'Zapret General (EXP) - Autostart'
$preferred = 'general (EXP).bat'
$cmd = Join-Path ([Environment]::SystemDirectory) 'cmd.exe'
$modes = @('disabled', 'all', 'tcp', 'udp')
$defaultPorts = '1024-65535'
$configDir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'ZapretControl'
$configFile = Join-Path $configDir 'preferences.json'
$state = @{
    Root = $null; Profiles = @(); Selected = $null; Page = -1; Boot = $null; Worker = $null
    WorkerKnown = $false; Pending = $null; Active = $null; Config = $null; OtherWorker = $false
}

function Test-ZapretFolder([string]$Path) {
    return $Path -and $Path -match '^[A-Za-z]:\\' -and $Path -notmatch '[%!"&|<>^\r\n]' -and
        (Test-Path -LiteralPath (Join-Path $Path 'service.bat') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $Path 'bin\winws.exe') -PathType Leaf)
}

function Find-ZapretFolder {
    $remembered = if ($state.Config.launcher -eq $PSScriptRoot) { $state.Config.root }
    foreach ($candidate in @($remembered, $ZapretFolder, (Join-Path $PSScriptRoot 'zapret'), $PSScriptRoot)) {
        if (Test-ZapretFolder $candidate) { return (Get-Item -LiteralPath $candidate).FullName.TrimEnd('\') }
    }
    foreach ($folder in Get-ChildItem -LiteralPath $PSScriptRoot -Directory -Filter 'zapret*') {
        if (Test-ZapretFolder $folder.FullName) { return $folder.FullName }
    }
}

function Write-LocalFile([string]$Path, [string]$Value) {
    $temp = $Path + '.' + [Guid]::NewGuid().ToString('N') + '.tmp'
    try {
        [IO.File]::WriteAllText($temp, $Value, (New-Object Text.UTF8Encoding($false)))
        if ([IO.File]::Exists($Path)) { [IO.File]::Replace($temp, $Path, [NullString]::Value) }
        else { [IO.File]::Move($temp, $Path) }
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}

function Write-Preferences {
    [void][IO.Directory]::CreateDirectory($configDir)
    Write-LocalFile $configFile (@{ launcher = $PSScriptRoot; root = $state.Root; profile = $state.Selected } | ConvertTo-Json -Compress)
}

function Read-Profiles([string]$Folder) {
    if (-not $Folder) { return }
    Get-ChildItem -LiteralPath $Folder -File -Filter '*.bat' |
        Where-Object { $_.Name -match '^general(?: \([A-Za-z0-9 _-]+\))?\.bat$' -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
        Sort-Object @{ Expression = { if ($_.Name -eq $preferred) { 0 } elseif ($_.Name -eq 'general.bat') { 1 } else { 2 } } },
            @{ Expression = { [regex]::Replace($_.Name, '\d+', { param($match) $match.Value.PadLeft(8, '0') }) } } |
        Select-Object -ExpandProperty Name
}

function Get-ProfilePath([string]$Name) {
    if (-not $Name -or $Name -notin @(Read-Profiles $state.Root)) { throw 'BAT-профиль не найден в папке Zapret.' }
    Join-Path $state.Root $Name
}

function Get-BatchArgument([string]$Path) { '/d /c ""{0}""' -f $Path }

function Read-Worker {
    if (-not $state.Root) { return }
    $program = Join-Path $state.Root 'bin\winws.exe'
    Get-Process -Name winws -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $program } | Select-Object -First 1
}

function Stop-Zapret {
    if (-not $state.Root) { return }
    $program = Join-Path $state.Root 'bin\winws.exe'
    foreach ($process in Get-Process -Name winws -ErrorAction SilentlyContinue) {
        if ($process.Path -ne $program -or $process.HasExited) { continue }
        $service = Get-CimInstance Win32_Service -Filter "Name='zapret' AND ProcessId=$($process.Id)"
        if ($service) { Stop-Service -Name zapret }
        elseif (-not $process.HasExited) {
            $process.Kill()
            if (-not $process.WaitForExit(6500)) { throw 'Windows ещё не остановила winws.exe.' }
        }
    }
}

function Start-Zapret {
    if (Read-Worker) { throw 'Zapret уже работает. Сначала останови его.' }
    if (Get-Process -Name winws -ErrorAction SilentlyContinue) { throw 'Уже запущен winws.exe из другой папки. Сначала останови его в той сборке.' }
    $protected = Get-ProtectedRoot $state.Root
    if ($protected -ne $state.Root) {
        Put-Root $protected $state.Selected
        Write-Preferences
    }
    $path = Get-ProfilePath $state.Selected
    $process = Start-Process -FilePath $cmd -ArgumentList (Get-BatchArgument $path) -WorkingDirectory $state.Root -WindowStyle Hidden -PassThru
    $state.Pending = @{ Deadline = [DateTime]::UtcNow.AddSeconds(14); Command = $process; Name = $state.Selected; Candidate = $null }
}

function Get-BootTask {
    try { Get-ScheduledTask -TaskName $taskName -TaskPath '\' }
    catch { if ($_.CategoryInfo.Category -ne 'ObjectNotFound') { throw } }
}

function Test-SystemAccount([string]$Account) {
    if ($Account -in @('S-1-5-18', 'SYSTEM')) { return $true }
    if (-not $Account) { return $false }
    try {
        $identity = New-Object Security.Principal.NTAccount($Account)
        return $identity.Translate([Security.Principal.SecurityIdentifier]).Value -eq 'S-1-5-18'
    } catch [Security.Principal.IdentityNotMappedException] { return $false }
}

function Read-Boot($Task) {
    $result = @{ Exists = [bool]$Task; Enabled = $false; Profile = $null; Folder = $null; Conflict = $false }
    if (-not $Task) { return $result }
    $result.Enabled = $Task.Settings.Enabled
    $result.Conflict = $true
    if (@($Task.Actions).Count -ne 1 -or @($Task.Triggers).Count -ne 1 -or
        $Task.Triggers[0].CimClass.CimClassName -ne 'MSFT_TaskBootTrigger' -or -not $Task.Triggers[0].Enabled -or
        -not (Test-SystemAccount $Task.Principal.UserId)) { return $result }

    $action = $Task.Actions[0]
    if ($action.Execute -ne $cmd -or $action.Arguments -notmatch '^/d /c ""([^"%]+\.bat)""$') { return $result }
    $path = $Matches[1]
    if (-not [IO.Path]::IsPathRooted($path) -or [IO.Path]::GetDirectoryName($path) -ne $action.WorkingDirectory) { return $result }
    $result.Profile = [IO.Path]::GetFileName($path)
    $result.Folder = $action.WorkingDirectory
    $result.Conflict = $false
    return $result
}

# Windows autostart integration by @gramila77.
function Save-Boot([bool]$Enabled, [string]$Name, [string]$Root = $state.Root) {
    $task = Get-BootTask
    $original = Read-Boot $task
    if ($original.Conflict) { throw 'Проверь одноимённое задание в Планировщике заданий Windows.' }
    if (-not $Enabled) {
        if ($task -and $original.Enabled) { Disable-ScheduledTask -InputObject $task | Out-Null }
        return
    }
    if ($Name -notin @(Read-Profiles $Root)) { throw 'Выбранный BAT-профиль отсутствует.' }
    $protected = Get-ProtectedRoot $Root
    $path = Join-Path $protected $Name
    if (-not [IO.File]::Exists($path)) { throw 'Профиль отсутствует в проверенной сборке.' }
    if ($task -and $original.Folder -eq $protected -and $original.Profile -eq $Name) {
        if (-not $original.Enabled) { Enable-ScheduledTask -InputObject $task | Out-Null }
        return
    }

    $action = New-ScheduledTaskAction -Execute $cmd -Argument (Get-BatchArgument $path) -WorkingDirectory $protected
    if ($task) {
        $task = Set-ScheduledTask -TaskName $taskName -TaskPath '\' -Action $action
        if (-not $original.Enabled) { Enable-ScheduledTask -InputObject $task | Out-Null }
    } else {
        $runAs = New-ScheduledTaskPrincipal -UserId 'S-1-5-18' -LogonType ServiceAccount -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
        Register-ScheduledTask -TaskName $taskName -TaskPath '\' -Action $action -Trigger (New-ScheduledTaskTrigger -AtStartup) `
            -Principal $runAs -Settings $settings -Description 'Starts the selected Zapret batch file when Windows boots.' | Out-Null
    }
}

function Test-PortRange([string]$Value) {
    foreach ($part in $Value.Split(',')) {
        if ($part -notmatch '^([1-9][0-9]{0,4})(?:-([1-9][0-9]{0,4}))?$') { return $false }
        $first = [int]$Matches[1]
        $last = if ($Matches[2]) { [int]$Matches[2] } else { $first }
        if ($last -gt 65535 -or $first -gt $last) { return $false }
    }
    return $true
}

function Read-Filters {
    $filters = @{ Mode = 'disabled'; Tcp = $defaultPorts; Udp = $defaultPorts; Updates = $false }
    if (-not $state.Root) { return $filters }
    $game = Join-Path $state.Root 'utils\game_filter.enabled'
    $filters.Updates = Test-Path -LiteralPath (Join-Path $state.Root 'utils\check_updates.enabled') -PathType Leaf
    if (Test-Path -LiteralPath $game -PathType Leaf) {
        foreach ($line in Get-Content -LiteralPath $game) {
            $name, $value = $line.Trim().ToLowerInvariant() -split '=', 2
            if ($value) { $value = $value.Trim() }
            if ($name -eq 'mode' -and $value -in $modes) { $filters.Mode = $value }
            if ($name -eq 'all' -or ($name -in @('tcp','udp') -and -not $value)) { $filters.Mode = $name }
            if ($name -in @('tcp','udp') -and (Test-PortRange $value)) { $filters[$name] = $value }
        }
    }
    return $filters
}

function Save-Filters {
    if (-not $state.Root) { throw 'Сначала выбери папку Zapret.' }
    $tcp = $ui.TcpPorts.Text.Replace(' ', '')
    $udp = $ui.UdpPorts.Text.Replace(' ', '')
    if (-not (Test-PortRange $tcp) -or -not (Test-PortRange $udp)) {
        throw 'Введи порты от 1 до 65535. Пример: 443,3074-3076.'
    }
    $mode = $modes[$ui.GameMode.SelectedIndex]
    Write-LocalFile (Join-Path $state.Root 'utils\game_filter.enabled') "mode=$mode`r`ntcp=$tcp`r`nudp=$udp`r`n"
    $updates = Join-Path $state.Root 'utils\check_updates.enabled'
    $exists = Test-Path -LiteralPath $updates -PathType Leaf
    if ($ui.CheckUpdates.IsChecked -and -not $exists) { Write-LocalFile $updates "ENABLED`r`n" }
    if (-not $ui.CheckUpdates.IsChecked -and $exists) { Remove-Item -LiteralPath $updates }
    $ui.TcpPorts.Text = $tcp
    $ui.UdpPorts.Text = $udp
}

function Fade-In([Windows.UIElement]$Element) {
    if (-not $window.IsLoaded -or -not [Windows.SystemParameters]::ClientAreaAnimation) { return }
    $fade = [Windows.Media.Animation.DoubleAnimation]::new(0.62, 1.0, [Windows.Duration]::new([TimeSpan]::FromMilliseconds(170)))
    $fade.FillBehavior = 'Stop'
    $Element.BeginAnimation([Windows.UIElement]::OpacityProperty, $fade)
}

function Set-ButtonLabel($Button, [string]$Label, [string]$Glyph) {
    if ($Button.Content -is [Windows.Controls.StackPanel] -and $Button.Content.Children[1].Text -eq $Label) { return }
    $row = [Windows.Controls.StackPanel]::new()
    $row.Orientation = 'Horizontal'
    $icon = [Windows.Controls.TextBlock]::new()
    $icon.FontFamily = 'Segoe MDL2 Assets'
    $icon.Text = [char][Convert]::ToInt32($Glyph,16)
    $icon.Margin = '0,0,8,0'
    $icon.VerticalAlignment = 'Center'
    $text = [Windows.Controls.TextBlock]::new()
    $text.Text = $Label
    foreach ($block in @($icon,$text)) {
        $binding = [Windows.Data.Binding]::new('Foreground')
        $binding.Source = $Button
        [void]$block.SetBinding([Windows.Controls.TextBlock]::ForegroundProperty,$binding)
        [void]$row.Children.Add($block)
    }
    $Button.Content = $row
    [Windows.Automation.AutomationProperties]::SetName($Button,$Label)
}

function Initialize-ActionHelp {
    $actions = [ordered]@{
        NavHome = 'E80F|Состояние Zapret и управление запуском.'
        NavProfiles = 'E8FD|Найди и выбери BAT-профиль.'
        NavSettings = 'E713|Настройки автозапуска, игрового фильтра и папок.'
        NavService = 'E90F|Команды службы, обновления и диагностика.'
        GitHubUpdates = 'E895|Проверить стабильный релиз и скачать официальную сборку.'
        Guide = 'E82D|Открыть инструкции по настройке Zapret.'
        Back = 'E72B|Вернуться на предыдущий экран.'
        ToggleConnection = 'E768|Запустить выбранный профиль или остановить работающий Zapret.'
        RestartConnection = 'E72C|Остановить текущий процесс и запустить выбранный профиль.'
        ManageProfiles = 'E8FD|Перейти к списку BAT-профилей.'
        ManageBoot = 'E713|Выбрать профиль для запуска при загрузке Windows.'
        ProfileSearch = 'E721|Фильтровать список по имени BAT-файла.'
        UseProfile = 'E73E|Сделать выделенный профиль основным для ручного запуска.'
        Service1 = 'E896|Установить выбранный профиль как службу Windows.'
        Service2 = 'E74D|Остановить и удалить службы Zapret и WinDivert.'
        Service3 = 'E946|Показать состояние процесса и служб.'
        Service4 = 'E7FC|Настроить фильтрацию TCP и UDP для игр.'
        Service5 = 'E71C|Выбрать режим обработки списка IP-адресов.'
        Service6 = 'E72C|Настроить проверку новой версии при старте.'
        Service7 = 'E8AB|Открыть выбор файлов подмены для активных профилей.'
        Service8 = 'E896|Скачать актуальный список IP-адресов.'
        Service9 = 'E8A5|Проверить рекомендуемые записи для файла hosts.'
        Service10 = 'E895|Сравнить версию сборки с опубликованной.'
        Service11 = 'E9D9|Проверить службы и состояние системы.'
        Service12 = 'E9D2|Проверить доступность сайтов с разными профилями.'
        BootEnabled = 'E7E8|Включить или отключить задание автозапуска Windows.'
        BootProfile = 'E8FD|Выбрать BAT, который запустится при загрузке Windows.'
        SaveBoot = 'E74E|Применить параметры автозапуска.'
        GameMode = 'E7FC|Выбрать, какие протоколы обрабатывает игровой фильтр.'
        TcpPorts = 'E8A4|Указать TCP-порты и диапазоны через запятую.'
        UdpPorts = 'E8A4|Указать UDP-порты и диапазоны через запятую.'
        CheckUpdates = 'E72C|Проверять и скачивать стабильные релизы Flowseal, пока приложение открыто.'
        SaveFilters = 'E74E|Записать параметры фильтра и проверки обновлений.'
        ChooseRoot = 'E8DA|Указать другую папку со сборкой Zapret.'
        OpenRoot = 'E838|Открыть папку Zapret в Проводнике.'
        OpenHosts = 'E8A5|Редактировать список своих доменов.'
        OpenExclusions = 'E711|Редактировать список доменов, исключённых из фильтрации.'
        OpenService = 'E90F|Перейти к управлению службой и диагностике.'
        MinimizeWindow = 'E921|Свернуть окно на панель задач.'
        MaximizeWindow = 'E922|Развернуть окно или восстановить его размер.'
        CloseWindow = 'E8BB|Закрыть интерфейс. Запущенный профиль продолжит работу.'
    }
    foreach ($key in $actions.Keys) {
        $control = $ui[$key]
        $glyph, $description = $actions[$key].Split('|',2)
        if ($control -is [Windows.Controls.ContentControl] -and $control.Content -is [string] -and
            $key -notin @('MinimizeWindow','MaximizeWindow','CloseWindow','ToggleConnection')) {
            $label = if ($key -eq 'Back') { 'Назад' } else { $control.Content }
            Set-ButtonLabel $control $label $glyph
        }
        $control.ToolTip = $description
        [Windows.Controls.ToolTipService]::SetShowOnDisabled($control,$true)
        [Windows.Automation.AutomationProperties]::SetHelpText($control,$description)
        $control.Add_MouseEnter({ param($sender) $ui.ActionHelp.Text = $sender.ToolTip })
        $control.Add_GotKeyboardFocus({ param($sender) $ui.ActionHelp.Text = $sender.ToolTip })
    }
    $ui.ActionHelp.Text = 'Наведи на действие, чтобы прочитать, что оно делает.'
}

function Show-Feedback([string]$Message, [switch]$Failure) {
    $changed = $ui.Feedback.Text -ne $Message
    $ui.Feedback.Text = $Message
    $ui.Feedback.Foreground = if ($Failure) { $warning } else { $muted }
    if ($Message -and $changed) { Fade-In $ui.Feedback }
}

function Update-BootControls {
    $canEdit = $null -ne $state.Boot -and -not $state.Boot.Conflict
    $ui.BootEnabled.IsEnabled = $canEdit -and ($state.Root -or $state.Boot.Exists)
    $ui.BootProfile.IsEnabled = $canEdit -and $state.Root -and $ui.BootEnabled.IsChecked
    $ui.SaveBoot.IsEnabled = $ui.BootEnabled.IsEnabled -and (-not $ui.BootEnabled.IsChecked -or $ui.BootProfile.SelectedItem)
}

function Put-Boot {
    $boot = $state.Boot
    $current = $boot -and $boot.Folder -eq $state.Root
    $ui.BootSummary.Text = if (-not $boot) { 'Статус неизвестен' } elseif ($boot.Conflict) { 'Проверь задание' }
        elseif (-not $boot.Enabled) { 'Выключен' } elseif (-not $current) { 'Другая папка' } else { $boot.Profile }
    $ui.BootSummary.ToolTip = $boot.Profile
    $ui.BootDetail.Text = if (-not $boot) { 'Планировщик заданий недоступен.' }
        elseif ($boot.Conflict) { 'Одноимённое задание уже есть. Проверь его в Планировщике Windows.' }
        elseif ($boot.Enabled -and -not $current) { 'Автозапуск указывает на другую папку. Сохрани, чтобы привязать выбранную сборку.' }
        elseif ($boot.Enabled -and $boot.Profile -notin $state.Profiles) { 'BAT-файл автозапуска не найден. Выбери другой профиль.' }
        else { 'Запуск до входа в аккаунт. Профиль можно выбрать отдельно от ручного запуска.' }
    $ui.BootEnabled.IsChecked = $boot -and $boot.Enabled
    $ui.BootProfile.ItemsSource = [string[]]$state.Profiles
    $ui.BootProfile.SelectedItem = if ($current -and $boot.Profile -in $state.Profiles) { $boot.Profile } else { $state.Selected }
    Update-BootControls
}

function Put-Filters {
    $filters = Read-Filters
    $ui.GameMode.SelectedIndex = [array]::IndexOf($modes, $filters.Mode)
    $ui.TcpPorts.Text = $filters.Tcp
    $ui.UdpPorts.Text = $filters.Udp
    $ui.CheckUpdates.IsChecked = $filters.Updates
}

function Put-Root([string]$Path, [string]$Profile) {
    $state.Root = if ($Path) { $Path } else { $null }
    $state.Profiles = @(Read-Profiles $Path)
    $state.Selected = if ($Profile -in $state.Profiles) { $Profile } else { $state.Profiles | Select-Object -First 1 }
    $ui.RootPath.Text = if ($Path) { $Path } else { 'Укажи папку, где находятся service.bat и bin\winws.exe.' }
    $ui.BuildLabel.Text = if ($Path -match '(\d+\.\d+\.\d+)(?:[\\/])?$') { 'Windows · ' + $Matches[1] } else { 'Windows' }
    foreach ($control in @('OpenRoot', 'OpenHosts', 'OpenExclusions', 'OpenService', 'GameMode', 'TcpPorts', 'UdpPorts', 'CheckUpdates', 'SaveFilters')) {
        $ui[$control].IsEnabled = [bool]$Path
    }
    Put-Boot
    Put-Filters
}

function Set-ProfileList {
    $candidate = if ($ui.ProfileList.SelectedItem) { $ui.ProfileList.SelectedItem } else { $state.Selected }
    $needle = $ui.ProfileSearch.Text.Trim()
    $results = @($state.Profiles | Where-Object { $_.IndexOf($needle, [StringComparison]::OrdinalIgnoreCase) -ge 0 })
    $ui.ProfileList.ItemsSource = [string[]]$results
    if ($candidate -in $results) {
        $ui.ProfileList.SelectedItem = $candidate
        $ui.ProfileList.ScrollIntoView($candidate)
    }
    $ui.ProfileCount.Text = 'Найдено: {0} из {1}' -f $results.Count, $state.Profiles.Count
    $ui.EmptyProfiles.Visibility = if ($results.Count) { 'Collapsed' } else { 'Visible' }
    $ui.UseProfile.IsEnabled = [bool]$ui.ProfileList.SelectedItem
}

function Update-Overview {
    $worker = $state.Worker
    $active = $state.WorkerKnown -and $null -ne $worker
    $starting = $null -ne $state.Pending
    $previousBadge = $ui.StateBadge.Text
    $ui.StateBadge.Text = if ($starting) { 'Запускается' } elseif (-not $state.Root) { 'Сборка не выбрана' }
        elseif ($state.OtherWorker) { 'Другая сборка' }
        elseif (-not $state.WorkerKnown) { 'Статус неизвестен' } elseif ($active) { 'Запущен' } else { 'Остановлен' }
    $ui.StateTitle.Text = if ($starting) { 'Запускаем Zapret' } elseif ($active) { 'Zapret работает' }
        elseif ($state.OtherWorker) { 'Zapret уже запущен' }
        elseif ($state.WorkerKnown -and $state.Root) { 'Zapret остановлен' } else { 'Zapret' }
    $ui.StateDetail.Text = if ($starting) { $state.Pending.Name }
        elseif (-not $state.Root) { 'Выбери папку со сборкой в настройках.' }
        elseif (-not $state.WorkerKnown) { 'Не удалось определить состояние winws.exe.' }
        elseif ($state.OtherWorker) { 'Работает winws.exe из другой папки. Выбери эту папку в настройках или останови ту сборку.' }
        elseif ($active -and $state.Active -and $worker.Id -eq $state.Active.Id -and $worker.StartTime -eq $state.Active.StartTime) { 'Активный профиль: ' + $state.Active.Name }
        elseif ($active) { 'Процесс winws.exe активен. PID ' + $worker.Id + '.' }
        elseif ($state.Selected) { 'Запусти выбранный BAT-профиль.' } else { 'В папке нет BAT-профилей.' }
    $ui.SelectedSummary.Text = if ($state.Selected) { $state.Selected } else { 'Нет профиля' }
    $ui.SelectedSummary.ToolTip = $state.Selected
    $statusColor = if ($active) { $mint } else { $muted }
    $ui.StatusDot.Fill = $statusColor
    $ui.SignalPath.Stroke = $statusColor
    $actionLabel = if (-not $state.Root) { 'Выбрать папку' } elseif ($starting) { 'Запускается…' } elseif ($active) { 'Выключить Zapret' } else { 'Запустить' }
    $actionGlyph = if (-not $state.Root) { 'E838' } elseif ($starting) { 'E72C' } elseif ($active) { 'E71A' } else { 'E768' }
    Set-ButtonLabel $ui.ToggleConnection $actionLabel $actionGlyph
    if ($previousBadge -ne $ui.StateBadge.Text) { Fade-In $ui.StateBadge; Fade-In $ui.SignalPath }
    $ui.ToggleConnection.IsEnabled = -not $starting -and (-not $state.Root -or ($state.WorkerKnown -and -not $state.OtherWorker -and ($active -or $state.Selected)))
    $ui.RestartConnection.Visibility = if ($active -and -not $starting) { 'Visible' } else { 'Collapsed' }
    $ui.RestartConnection.IsEnabled = [bool]$state.Selected
    $ui.ChooseRoot.IsEnabled = -not $starting -and -not $active
}

function Refresh-Worker {
    $state.Worker = Read-Worker
    $state.WorkerKnown = $true
    $state.OtherWorker = $state.Root -and -not $state.Worker -and [bool](Get-Process -Name winws -ErrorAction SilentlyContinue)
    if ($state.Pending) {
        $pending = $state.Pending
        $worker = $state.Worker
        if ($worker -and $pending.Candidate -eq $worker.Id) {
            $state.Active = @{ Id = $worker.Id; StartTime = $worker.StartTime; Name = $pending.Name }
            $state.Pending = $null
            $pending.Command.Dispose()
            Show-Feedback 'BAT-профиль запущен.'
        } elseif ([DateTime]::UtcNow -ge $pending.Deadline) {
            $exitInfo = if ($pending.Command.HasExited) { ' Код BAT: ' + $pending.Command.ExitCode + '.' } else { '' }
            $state.Pending = $null
            $pending.Command.Dispose()
            Show-Feedback ('winws.exe не запустился. Попробуй другой профиль.' + $exitInfo) -Failure
        } else {
            $pending.Candidate = if ($worker) { $worker.Id } else { $null }
        }
    }
    Update-Overview
}

function Run-Safely([scriptblock]$Action) {
    try { & $Action }
    catch { Show-Feedback $_.Exception.Message -Failure }
}

function Change-Page([int]$Index, [bool]$Remember = $true) {
    if ($state.Page -eq $Index) { return }
    if ($Index -eq 0) { $history.Clear() }
    elseif ($Remember -and $state.Page -ge 0) { $history.Push($state.Page) }
    $ui.Back.Visibility = if ($Index -ne 0 -and $history.Count) { "Visible" } else { "Collapsed" }
    $state.Page = $Index
    $ui.PageTitle.Text = @('Обзор','Профили','Настройки','Сервис','Операция')[$Index]
    if ($Index -eq 4 -and $operation.Title) { $ui.PageTitle.Text = $operation.Title }
    for ($i = 0; $i -lt $pages.Length; $i++) {
        $active = $i -eq $Index
        $pages[$i].Visibility = if ($active) { 'Visible' } else { 'Collapsed' }
        if ($i -ge $nav.Count) { continue }
        $nav[$i].Background = if ($active) { $activeNav } else { [Windows.Media.Brushes]::Transparent }
        $nav[$i].BorderBrush = if ($active) { $activeStroke } else { [Windows.Media.Brushes]::Transparent }
        $nav[$i].Foreground = if ($active) { $light } else { $muted }
    }
    Show-Feedback ''
    if ($Index -eq 1) { Set-ProfileList }
    Fade-In $pages[$Index]
}

function Invoke-ServiceAction([int]$Number) {
    if (-not $state.Root) { throw 'Сначала выбери папку Zapret в настройках.' }
    if ($Number -in @(4,6)) {
        Put-Filters
        Change-Page 2
        $field = if ($Number -eq 4) { $ui.GameMode } else { $ui.CheckUpdates }
        $field.BringIntoView()
        [void]$field.Focus()
        return
    }
    if ($Number -notin (1..12)) { throw 'Неизвестная команда.' }
    if ($Number -in @(1,2)) {
        $message = if ($Number -eq 1) { 'Установить службу Windows? После выбора профиля служба будет запускаться при загрузке ПК. Если включено задание автозапуска, сначала выключи его в настройках.' }
                   else { 'Удалить службы Zapret и WinDivert и остановить запущенный winws.exe?' }
        if ([Windows.MessageBox]::Show($window,$message,'Службы Zapret','YesNo','Question','No') -ne 'Yes') { return }
    }
    if ($Number -eq 10) { Check-Release; return }
    if ($Number -eq 9) { Show-HostsUpdate; return }
    Start-ServiceOperation $Number
}

function Show-Guide {
    $guide = [Windows.Window]::new()
    $guide.Title = 'Справочник · Zapret Control'
    $guide.Owner = $window
    $guide.WindowStartupLocation = 'CenterOwner'
    $guide.Width = 690
    $guide.Height = [Math]::Min(705,[Windows.SystemParameters]::WorkArea.Height)
    $guide.MinWidth = 410
    $guide.Resources = $window.Resources
    $guide.Background = $window.Background
    $guide.Icon = $window.Icon
    $chrome = [Windows.Shell.WindowChrome]::new()
    $chrome.CaptionHeight = 38
    $chrome.GlassFrameThickness = '0'
    $chrome.UseAeroCaptionButtons = $false
    [Windows.Shell.WindowChrome]::SetWindowChrome($guide,$chrome)
    $guide.FontFamily = $window.FontFamily
    $guide.FontSize = 16
    $dock = [Windows.Controls.DockPanel]::new()
    $bodyDock = [Windows.Controls.DockPanel]::new()
    $bodyDock.Margin = '25,12,25,20'
    $titleBar = [Windows.Controls.DockPanel]::new()
    $titleBar.Height = 39
    $titleBar.Background = $brushes.ConvertFromString('#291934')
    [Windows.Controls.DockPanel]::SetDock($titleBar,'Top')
    $caption = [Windows.Controls.TextBlock]::new()
    $caption.Text = $guide.Title
    $caption.Margin = '13,0,0,0'
    $caption.FontSize = 13
    $caption.VerticalAlignment = 'Center'
    $close = [Windows.Controls.Button]::new()
    $close.Content = '×'
    $close.MinHeight = 0
    $close.Width = 46
    $close.Padding = '0'
    [Windows.Automation.AutomationProperties]::SetName($close,'Закрыть справочник')
    [Windows.Shell.WindowChrome]::SetIsHitTestVisibleInChrome($close,$true)
    [Windows.Controls.DockPanel]::SetDock($close,'Right')
    $close.Add_Click({ $guide.Close() })
    [void]$titleBar.Children.Add($close)
    [void]$titleBar.Children.Add($caption)
    [void]$dock.Children.Add($titleBar)
    $back = [Windows.Controls.Button]::new()
    $back.Content = '←  Назад'
    $back.HorizontalAlignment = 'Left'
    $back.Add_Click({ $guide.Close() })
    [Windows.Controls.DockPanel]::SetDock($back,'Top')
    [void]$bodyDock.Children.Add($back)
    $scroll = [Windows.Controls.ScrollViewer]::new()
    $scroll.VerticalScrollBarVisibility = 'Auto'
    $panel = [Windows.Controls.StackPanel]::new()
    foreach ($entry in @(
        @('Первый запуск','Распакуй архив целиком. Открой Start Zapret Control.cmd и подтверди запрос Windows. На экране «Обзор» нажми «Запустить», затем проверь нужный сайт или звонок в Discord.'),
        @('Как подобрать профиль','В разделе «Сервис» открой «Протестировать профили». В тестах выбери Standard tests, затем All configs. Вернись в «Профили», выбери подходящий BAT и запусти его. Если Zapret уже работает, нажми «Перезапустить».'),
        @('Запуск вместе с Windows','В настройках отметь автозапуск, выбери проверенный профиль и сохрани. Другой вариант — установить службу через «Сервис». Выбери один способ автозапуска, чтобы две копии не стартовали одновременно.'),
        @('Игры и списки адресов','В игровом фильтре выбери протокол игры и диапазон портов, сохрани и перезапусти профиль. Для добавления домена открой «Мои домены». Добавь по одному имени на строку. Для доменов, которые нужно пропускать, используй «Исключения».'),
        @('Если сайт не открывается','Проверь состояние службы в разделе «Сервис». Затем запусти диагностику и прочитай результат. Если процесс запущен, попробуй другой профиль и снова проверь сайт.'),
        @('Обновление hosts','Команда в разделе «Сервис» проверяет список и при необходимости открывает предложенные записи. Просмотри их перед сохранением в системный файл hosts.')
    )) {
        $title = [Windows.Controls.TextBlock]::new()
        $title.Text = $entry[0]
        $title.FontFamily = 'Georgia'
        $title.FontSize = 24
        $title.Margin = '0,20,0,6'
        [void]$panel.Children.Add($title)
        $body = [Windows.Controls.TextBlock]::new()
        $body.Text = $entry[1]
        $body.TextWrapping = 'Wrap'
        $body.LineHeight = 25
        [void]$panel.Children.Add($body)
    }
    $sourceButton = [Windows.Controls.Button]::new()
    $sourceButton.Content = 'Инструкция Flowseal на GitHub ↗'
    $sourceButton.Margin = '0,22,0,8'
    $sourceButton.Add_Click({ Start-Process 'https://github.com/Flowseal/zapret-discord-youtube#readme' })
    [void]$panel.Children.Add($sourceButton)
    $scroll.Content = $panel
    [void]$bodyDock.Children.Add($scroll)
    [void]$dock.Children.Add($bodyDock)
    $guide.Content = $dock
    [void]$guide.ShowDialog()
}

function Choose-Root {
    if ($operation.Process -or $operation.Job) { throw 'Дождись завершения операции.' }
    if ($state.Pending -or $state.Worker) { throw 'Останови Zapret перед сменой папки.' }
    $picker = New-Object Windows.Forms.FolderBrowserDialog
    try {
        $picker.Description = 'Выбери папку с service.bat и bin\winws.exe'
        $picker.ShowNewFolderButton = $false
        if ($state.Root) { $picker.SelectedPath = $state.Root }
        if ($picker.ShowDialog() -ne [Windows.Forms.DialogResult]::OK) { return }
        if (-not (Test-ZapretFolder $picker.SelectedPath)) { throw 'В выбранной папке должны быть service.bat и bin\winws.exe.' }
        $source = (Get-Item -LiteralPath $picker.SelectedPath).FullName.TrimEnd('\')
        Put-Root (Get-ProtectedRoot $source) $preferred
        Write-Preferences
        Refresh-Worker
        Show-Feedback 'Папка Zapret выбрана.'
    } finally { $picker.Dispose() }
}

function Select-Profile {
    if (-not $ui.ProfileList.SelectedItem) { return }
    $state.Selected = [string]$ui.ProfileList.SelectedItem
    Write-Preferences
    Change-Page 0
    Update-Overview
    if ($state.Worker) { Show-Feedback 'Профиль выбран. Нажми «Перезапустить», чтобы применить его.' }
    elseif (-not $state.Pending) { Show-Feedback 'Профиль выбран и готов к запуску.' }
}

function Change-Connection([bool]$Restart) {
    if ($operation.Process) { throw 'Дождись завершения сервисной команды.' }
    if ($state.Pending) { return }
    if (-not $state.Root) { Change-Page 2; Choose-Root; return }
    $wasRunning = [bool](Read-Worker)
    if ($Restart -or -not $wasRunning) { [void](Get-ProfilePath $state.Selected) }
    try {
        if ($wasRunning) { Stop-Zapret }
        if ($Restart -or -not $wasRunning) { Start-Zapret; Show-Feedback '' }
        else { Show-Feedback 'Zapret остановлен.' }
    } finally { Refresh-Worker }
}

function Edit-List([string]$Name) {
    if (-not $state.Root) { throw 'Сначала выбери папку Zapret.' }
    $path = Join-Path $state.Root ('lists\' + $Name)
    Open-Editor $path $(if ($Name -eq 'list-general-user.txt') { 'Мои домены' } else { 'Исключения' })
}

function Export-Views([string]$Directory) {
    [void][IO.Directory]::CreateDirectory($Directory)
    $state.WorkerKnown = $true
    $state.Worker = @{ Id = 10988; StartTime = [DateTime]::Now }
    $state.Active = @{ Id = $state.Worker.Id; StartTime = $state.Worker.StartTime; Name = $preferred }
    $state.Boot = @{ Exists = $true; Enabled = $true; Profile = $preferred; Folder = $state.Root; Conflict = $false }
    Put-Boot
    Update-Overview
    $shell = $ui.WindowSurface
    for ($index = 0; $index -lt 6; $index++) {
        $title = @('overview', 'profiles', 'settings', 'settings-compact', 'overview-off', 'service')[$index]
        Change-Page @(0,1,2,2,0,3)[$index]
        if ($index -eq 4) { $state.Worker = $null; Update-Overview }
        $width, $height = if ($index -in @(3,4)) { 840, 555 } else { 1044, 695 }
        $shell.Measure([Windows.Size]::new($width, $height))
        $shell.Arrange([Windows.Rect]::new(0, 0, $width, $height))
        $shell.UpdateLayout()
        $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new($width, $height, 96, 96, [Windows.Media.PixelFormats]::Pbgra32)
        $bitmap.Render($shell)
        $png = [Windows.Media.Imaging.PngBitmapEncoder]::new()
        $png.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
        $output = [IO.File]::Create((Join-Path $Directory ($title + '.png')))
        try { $png.Save($output) } finally { $output.Dispose() }
    }
}

try {
    if ($RenderFolder) {
        $root = Find-ZapretFolder
    } else {
        if (Test-Path -LiteralPath $configFile -PathType Leaf) {
            try { $state.Config = Get-Content -LiteralPath $configFile -Raw | ConvertFrom-Json } catch { $state.Config = $null }
        }
        $root = Find-ZapretFolder
    }

    if ($root -and -not $RenderFolder -and -not $VerifyFile) {
        $running = @(Get-Process -Name winws -ErrorAction SilentlyContinue | Where-Object { $_.Path })
        $managed = $running | Where-Object { [IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName($_.Path))) -eq $versionStore } | Select-Object -First 1
        if ($managed) { $root = [IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName($managed.Path)) }
        elseif (-not $running.Count -and [IO.File]::ReadAllText((Join-Path $root 'service.bat')) -match 'LOCAL_VERSION=1\.10\.4"') {
            $root = Get-ProtectedRoot $root
        }
    }
    $window = [Windows.Markup.XamlReader]::Parse($mainMarkup)
    $window.ShowInTaskbar = $true
    $iconPath = Join-Path $PSScriptRoot 'Zapret W.ico'
    if (Test-Path -LiteralPath $iconPath) {
        $iconStream = [IO.File]::OpenRead($iconPath)
        try {
            $decoder = [Windows.Media.Imaging.BitmapDecoder]::Create($iconStream,'None','OnLoad')
            $window.Icon = $decoder.Frames | Sort-Object PixelWidth -Descending | Select-Object -First 1
        }
        finally { $iconStream.Dispose() }
    }
    $ui = @{}
    foreach ($match in [regex]::Matches($mainMarkup, 'x:Name="(\w+)"')) {
        $name = $match.Groups[1].Value
        $element = $window.FindName($name)
        if ($element) { $ui[$name] = $element }
    }
    $history = [Collections.Generic.Stack[int]]::new()
    Initialize-ActionHelp
    $ui.MinimizeWindow.Add_Click({ [Windows.SystemCommands]::MinimizeWindow($window) })
    $ui.MaximizeWindow.Add_Click({
        if ($window.WindowState -eq 'Maximized') { [Windows.SystemCommands]::RestoreWindow($window) }
        else { [Windows.SystemCommands]::MaximizeWindow($window) }
    })
    $window.Add_StateChanged({ $ui.MaximizeWindow.Content = if ($window.WindowState -eq 'Maximized') { '❐' } else { '□' } })
    $ui.CloseWindow.Add_Click({ $window.Close() })
    $nav = @($ui.NavHome, $ui.NavProfiles, $ui.NavSettings, $ui.NavService)
    $pages = @($ui.HomeScroll, $ui.ProfilesPage, $ui.SettingsScroll, $ui.ServicePage, $ui.OperationPage)
    $brushes = [Windows.Media.BrushConverter]::new()
    $muted = $brushes.ConvertFromString('#CFC0D6')
    $light = $brushes.ConvertFromString('#FFF4E3')
    $mint = $brushes.ConvertFromString('#B176E8')
    $warning = $brushes.ConvertFromString('#DDC4F5')
    $activeNav = $brushes.ConvertFromString('#38234B')
    $activeStroke = $brushes.ConvertFromString('#543A6D')
    $ui.GameMode.ItemsSource = [string[]]@('Выключен', 'TCP и UDP', 'Только TCP', 'Только UDP')
    $bootError = $null
    if (-not $RenderFolder) { try { $state.Boot = Read-Boot (Get-BootTask) } catch { $bootError = $_ } }
    $selected = if ($state.Config.root -eq $root -and $state.Config.profile) { $state.Config.profile } else { $preferred }
    Put-Root $root $selected
    Change-Page 0

    if ($RenderFolder) { Export-Views $RenderFolder; return }
    Refresh-Worker
    if ($VerifyFile) {
        if ($bootError) { throw $bootError }
        $filters = Read-Filters
        @{
            Admin = $isAdmin; Folder = $state.Root; Profiles = $state.Profiles.Count; Selected = $state.Selected
            BootEnabled = $state.Boot.Enabled; BootProfile = $state.Boot.Profile; BootConflict = $state.Boot.Conflict
            Pid = if ($state.Worker) { $state.Worker.Id } else { $null }; Mode = $filters.Mode
            ValidPorts = (Test-PortRange $filters.Tcp) -and (Test-PortRange $filters.Udp)
            Validation = (Test-PortRange '443,3074-3076') -and -not (Test-PortRange '65536') -and -not (Test-PortRange '101-100')
        } | ConvertTo-Json | Set-Content -LiteralPath $VerifyFile -Encoding UTF8
        return
    }

    $mutex = [Threading.Mutex]::new($false, 'Local\ZapretControlWindow')
    $acquired = $false
    try {
        try { $acquired = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $acquired = $true }
        if (-not $acquired) { [void][Windows.MessageBox]::Show('Zapret Control уже открыт.', $appTitle); return }
        $ui.NavHome.Add_Click({ Change-Page 0 })
        $ui.NavProfiles.Add_Click({ Change-Page 1 })
        $ui.NavSettings.Add_Click({ Change-Page 2 })
        $ui.ManageProfiles.Add_Click({ Change-Page 1 })
        $ui.ManageBoot.Add_Click({ Change-Page 2 })
        $ui.ToggleConnection.Add_Click({ Run-Safely { Change-Connection $false } })
        $ui.RestartConnection.Add_Click({ Run-Safely { Change-Connection $true } })
        $ui.ChooseRoot.Add_Click({ Run-Safely { Choose-Root } })
        $ui.OpenRoot.Add_Click({ Run-Safely { Start-Process -FilePath $state.Root } })
        $ui.OpenHosts.Add_Click({ Run-Safely { Edit-List 'list-general-user.txt' } })
        $ui.OpenExclusions.Add_Click({ Run-Safely { Edit-List 'list-exclude-user.txt' } })
        $ui.OpenService.Add_Click({ Change-Page 3 })
        $ui.NavService.Add_Click({ Change-Page 3 })
        $ui.NavOperation.Add_Click({ Change-Page 4 })
        $ui.Back.Add_Click({ if ($history.Count) { Change-Page ($history.Pop()) $false } })
        $ui.GitHubUpdates.Add_Click({ Run-Safely { Check-Release } })
        $ui.OperationSend.Add_Click({ Run-Safely { Send-OperationInput } })
        $ui.OperationInput.Add_KeyDown({ param($sender,$eventArgs)
            if ($eventArgs.Key -eq 'Enter') { $eventArgs.Handled = $true; Run-Safely { Send-OperationInput } }
        })
        $ui.OperationApply.Add_Click({ Run-Safely { Apply-Operation } })
        $ui.ReleaseLink.Add_Click({ Run-Safely { Start-Process -FilePath $operation.Release.Link } })
        $window.Add_Closing({ param($sender,$eventArgs)
            if ($operation.Process -or $operation.Job) { $eventArgs.Cancel = $true; Show-Feedback 'Дождись завершения операции.' }
        })
        $ui.Guide.Add_Click({ Run-Safely { Show-Guide } })
        foreach ($number in 1..12) {
            $ui["Service$number"].Add_Click({ param($sender,$eventArgs) Run-Safely { Invoke-ServiceAction ([int]$sender.Tag) } })
        }
        $ui.ProfileSearch.Add_TextChanged({ Set-ProfileList })
        $ui.ProfileList.Add_SelectionChanged({ $ui.UseProfile.IsEnabled = [bool]$ui.ProfileList.SelectedItem })
        $ui.ProfileList.Add_MouseDoubleClick({ param($sender, $eventArgs)
            if ([Windows.Controls.ItemsControl]::ContainerFromElement($sender, $eventArgs.OriginalSource) -is [Windows.Controls.ListBoxItem]) {
                Run-Safely { Select-Profile }
            }
        })
        $ui.ProfileList.Add_KeyDown({ param($sender, $eventArgs)
            if ($eventArgs.Key -eq 'Enter') { Run-Safely { Select-Profile }; $eventArgs.Handled = $true }
        })
        $ui.UseProfile.Add_Click({ Run-Safely { Select-Profile } })
        $ui.BootEnabled.Add_Checked({ Update-BootControls })
        $ui.BootEnabled.Add_Unchecked({ Update-BootControls })
        $ui.BootProfile.Add_SelectionChanged({ Update-BootControls })
        $ui.SaveBoot.Add_Click({ Run-Safely {
            Save-Boot $ui.BootEnabled.IsChecked $ui.BootProfile.SelectedItem
            $state.Boot = Read-Boot (Get-BootTask)
            Put-Boot
            if ($state.Boot.Enabled) { Show-Feedback ('Автозапуск включён для ' + $state.Boot.Profile + '.') }
            else { Show-Feedback 'Автозапуск выключен.' }
        } })
        $ui.SaveFilters.Add_Click({ Run-Safely {
            Save-Filters
            if ($state.Worker) { Show-Feedback 'Параметры сохранены. Перезапусти Zapret, чтобы применить игровой фильтр.' }
            else { Show-Feedback 'Параметры сохранены.' }
        } })
        $timer = [Windows.Threading.DispatcherTimer]::new()
        $timer.Interval = [TimeSpan]::FromMilliseconds(600)
        $timer.Add_Tick({ Run-Safely { Refresh-Worker; Update-Operation; Update-AutomaticProfiles } })
        $timer.Start()
        if (-not $state.Root) { Change-Page 2 }
        if ($bootError) { Show-Feedback $bootError.Exception.Message -Failure }
        try {
            Add-Type -Namespace ZapretControl -Name Taskbar -MemberDefinition @'
                [System.Runtime.InteropServices.DllImport("shell32.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode)]
                public static extern int SetCurrentProcessExplicitAppUserModelID(string id);
'@
            [void][ZapretControl.Taskbar]::SetCurrentProcessExplicitAppUserModelID('ZapretControl.Desktop')
        } catch { Write-Verbose 'Using Windows default taskbar grouping.' }
        [void]$window.ShowDialog()
    } finally {
        if ($timer) { $timer.Stop() }
        if ($acquired) { $mutex.ReleaseMutex() }
        $mutex.Dispose()
    }
} catch {
    if ($RenderFolder -or $VerifyFile) {
        $logPath = if ($RenderFolder) { $RenderFolder } else { $VerifyFile }
        $_ | Format-List * -Force | Out-String | Set-Content -LiteralPath ($logPath + '.error.txt') -Encoding UTF8
    } else { [void][Windows.MessageBox]::Show($_.Exception.Message, $appTitle, 'OK', 'Error') }
    exit 1
}
