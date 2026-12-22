
#   NetPulse Monitor - agentless network, port, web, SSL & DNS monitoring service (multilingual)
#   https://github.com/abdullah-erturk/
#   https://erturk-dev.netlify.app
#   NOTE: NetPulse Monitor.cmd is a GENERATED file. Edit the parts in src\ and run src\build.ps1
#         (src\launcher.bat, src\app.ps1, src\ui.cs, src\service.cs, src\lang\*.ini).

$AppName    = 'NetPulse Monitor'
$AppVersion = '2.0'
$AppVerText = 'v' + ($AppVersion -replace '\.0$', '')

Add-Type -AssemblyName System.Windows.Forms, System.Drawing, System.Security

# Enforce TLS 1.2 for modern SMTP servers (Gmail, Microsoft 365, etc.)
try { [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12 } catch {}

# Turkish / Azerbaijani casing fix (I <-> i) so ASCII regexes behave consistently
try {
    $uc = [Threading.Thread]::CurrentThread.CurrentCulture
    if ($uc.TextInfo.ToLower('I') -ne 'i') {
        $ic = [Globalization.CultureInfo]::InvariantCulture.Clone()
        $ic.NumberFormat = $uc.NumberFormat.Clone()
        try { $ic.DateTimeFormat = $uc.DateTimeFormat.Clone() } catch {}
        [Threading.Thread]::CurrentThread.CurrentCulture = $ic
        [Globalization.CultureInfo]::DefaultThreadCurrentCulture = $ic
    }
} catch {}
try { [System.Windows.Forms.Application]::EnableVisualStyles() } catch {}
try { [System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false) } catch {}

#region ---------------------------------------------------------------- Language & Preferences
$Lang = @{}
@@LANGUAGES@@

$RegPath    = 'HKCU:\Software\abdullah-erturk\NetPulseMonitor'
$RegPathOld = 'HKCU:\Software\abdullah-erturk\PingMonitor'
function Get-Setting([string]$Name, $Default) {
    foreach ($rp in $RegPath, $RegPathOld) {
        try {
            $v = (Get-ItemProperty -Path $rp -Name $Name -ErrorAction Stop).$Name
            if ($null -ne $v) { return $v }
        } catch {}
    }
    return $Default
}
function Set-Setting([string]$Name, $Value) {
    try {
        if (-not (Test-Path -LiteralPath $RegPath)) { New-Item -Path $RegPath -Force | Out-Null }
        Set-ItemProperty -Path $RegPath -Name $Name -Value $Value
    } catch {}
}

function Resolve-LangCode([string]$Raw) {
    if (-not $Raw) { return $null }
    $k = $Raw.Trim().ToLowerInvariant()
    if ($Lang.ContainsKey($k)) { return $k }
    switch ($k) {
        'turkish'   { if ($Lang.ContainsKey('tr')) { return 'tr' } }
        'türkçe'    { if ($Lang.ContainsKey('tr')) { return 'tr' } }
        'english'   { if ($Lang.ContainsKey('en')) { return 'en' } }
        'ukr'       { if ($Lang.ContainsKey('uk')) { return 'uk' } }
        'ukrainian' { if ($Lang.ContainsKey('uk')) { return 'uk' } }
    }
    foreach ($code in $Lang.Keys) {
        if ([string]$Lang[$code].langName -ieq $Raw.Trim()) { return $code }
    }
    return $null
}

$defLang = 'en'
$uic = Get-UICulture
foreach ($c in $uic.Name.ToLowerInvariant(), $uic.TwoLetterISOLanguageName.ToLowerInvariant()) {
    if ($Lang.ContainsKey($c)) { $defLang = $c; break }
}
$savedLang = Resolve-LangCode ([string](Get-Setting 'Language' $defLang))
if (-not $savedLang) { $savedLang = $defLang }

$ScriptPath = $env:NP_SCRIPT
if (-not $ScriptPath) { $ScriptPath = $PSCommandPath }
if (-not $ScriptPath) { $ScriptPath = $MyInvocation.MyCommand.Path }
$ScriptDir   = if ($ScriptPath) { Split-Path -Parent $ScriptPath } else { (Get-Location).Path }
$ConfigFile  = Join-Path $ScriptDir 'config.ini'
$LogFile     = Join-Path $ScriptDir 'service_log.txt'
$StatsFile   = Join-Path $ScriptDir 'uptime_stats.txt'
$ServiceExe  = Join-Path $ScriptDir 'NetPulseMonitorSvc.exe'
$ServiceName = 'NetPulseMonitorSvc'

$App = @{
    Lang             = $savedLang
    Busy             = $false
    IsMonitoring     = $false
    EditMode         = $true
    Dirty            = $false
    SuppressDirty    = $false
    ConfigLoaded     = $false
    LastSaveError    = ''
    SvcState         = 'NotInstalled'
    LastValidInt     = '30'
    LastValidFail    = '6'
    LastValidCool    = '30'
    LastValidSsl     = '14'
    LastValidPort    = '587'
    PingInFlight     = $false
    PingEpoch        = 0
    ActivePingEpoch  = 0
    TargetStatus     = @{}
    LastResults      = @()
    LastCheckTime    = $null
    BgJob            = $null
    QuietEnabled     = $false
    QuietStart       = '03:00'
    QuietEnd         = '03:30'
    DailySummary      = $false
    SummaryTime       = '08:30'
    PassDecryptFailed = $false
    FailedRawSmtpPass = ''
}

function T([string]$Key) {
    $s = $Lang[$App.Lang][$Key]
    if ($null -eq $s) { $s = $Lang.en[$Key] }
    if ($null -eq $s) { $s = $Key }
    if ($args.Count) { return ($s -f $args) }
    return $s
}
#endregion

#region ---------------------------------------------------------------- Admin check (UAC)
$IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $IsAdmin) {
    if ($env:NP_ARGS -match 'UAC_ERROR') {
        [void][System.Windows.Forms.MessageBox]::Show((T 'uacFail'), $AppName, 'OK', 'Error')
        exit
    }
    try {
        if ($env:NP_SCRIPT) {
            Start-Process -FilePath $env:NP_SCRIPT -ArgumentList 'UAC_ERROR' -Verb RunAs
        } elseif ($PSCommandPath) {
            Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        }
    } catch {
        [void][System.Windows.Forms.MessageBox]::Show((T 'uacFail'), $AppName, 'OK', 'Error')
    }
    exit
}
#endregion

#region ---------------------------------------------------------------- Embedded UI & Service C# sources
$UiSource = @'
@@UI_CS@@
'@

$ServiceSource = @'
@@SERVICE_CS@@
'@

try {
    Add-Type -TypeDefinition $UiSource -ReferencedAssemblies System.Windows.Forms, System.Drawing, System.Net, System.Core -Language CSharp -ErrorAction Stop
} catch {
    [void][System.Windows.Forms.MessageBox]::Show(((T 'uiFail') + "`n`n" + $_.Exception.Message), $AppName, 'OK', 'Error')
    exit
}

[PMUI.Theme]::Init(920, 710)
if ([string](Get-Setting 'Theme' 'dark') -eq 'light') { [PMUI.Theme]::SetPalette($true) }
#endregion

#region ---------------------------------------------------------------- Helpers (DPAPI, ACL, UI builders)
function Protect-Secret([string]$Plain) {
    if (-not $Plain) { return '' }
    $b = [System.Text.Encoding]::UTF8.GetBytes($Plain)
    $e = [System.Security.Cryptography.ProtectedData]::Protect($b, $null, [System.Security.Cryptography.DataProtectionScope]::LocalMachine)
    return [Convert]::ToBase64String($e)
}

$script:DpapiMagic = [byte[]]@(0x01, 0x00, 0x00, 0x00, 0xD0, 0x8C, 0x9D, 0xDF, 0x01, 0x15, 0xD1, 0x11, 0x8C, 0x7A, 0x00, 0xC0, 0x4F, 0xC2, 0x97, 0xEB)

function Test-IsDpapiBlob([string]$Value) {
    if (-not $Value) { return $false }
    if ($Value.StartsWith('DPAPI:', [StringComparison]::OrdinalIgnoreCase)) { return $true }
    try {
        $b = [Convert]::FromBase64String($Value)
        if ($b.Length -lt 20) { return $false }
        for ($i = 0; $i -lt 20; $i++) {
            if ($b[$i] -ne $script:DpapiMagic[$i]) { return $false }
        }
        return $true
    } catch {
        return $false
    }
}

function Unprotect-Secret([string]$Cipher) {
    if (-not $Cipher) { return '' }
    if (-not (Test-IsDpapiBlob $Cipher)) {
        # Allow manually entered plaintext password in config.ini
        return $Cipher
    }
    try {
        $payload = if ($Cipher.StartsWith('DPAPI:', [StringComparison]::OrdinalIgnoreCase)) { $Cipher.Substring(6) } else { $Cipher }
        $b = [Convert]::FromBase64String($payload)
        $d = [System.Security.Cryptography.ProtectedData]::Unprotect($b, $null, [System.Security.Cryptography.DataProtectionScope]::LocalMachine)
        return [System.Text.Encoding]::UTF8.GetString($d)
    } catch {
        if ($App) {
            $App.PassDecryptFailed = $true
            $App.FailedRawSmtpPass = $Cipher
        }
        return ''
    }
}

function Protect-ConfigAcl([string]$Path) {
    try {
        if (-not (Test-Path -LiteralPath $Path)) { return }
        $acl = Get-Acl -LiteralPath $Path
        $acl.SetAccessRuleProtection($true, $false)
        foreach ($rule in @($acl.Access)) { [void]$acl.RemoveAccessRule($rule) }
        $sysId = New-Object System.Security.Principal.SecurityIdentifier([System.Security.Principal.WellKnownSidType]::LocalSystemSid, $null)
        $admId = New-Object System.Security.Principal.SecurityIdentifier([System.Security.Principal.WellKnownSidType]::BuiltinAdministratorsSid, $null)
        $meId  = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
        $acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($sysId, 'FullControl', 'Allow')))
        $acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($admId, 'FullControl', 'Allow')))
        if ($meId) { $acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($meId, 'FullControl', 'Allow'))) }
        Set-Acl -LiteralPath $Path -AclObject $acl
    } catch {}
}

function Read-TextShared([string]$Path) {
    $fs = $null; $sr = $null
    try {
        $fs = New-Object System.IO.FileStream($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8)
        return $sr.ReadToEnd()
    } finally {
        if ($sr) { $sr.Dispose() } elseif ($fs) { $fs.Dispose() }
    }
}

function Write-TextShared([string]$Path, [string]$Text) {
    $fs = $null; $sw = $null
    try {
        $fs = New-Object System.IO.FileStream($Path, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)
        $sw = New-Object System.IO.StreamWriter($fs, (New-Object System.Text.UTF8Encoding $false))
        $sw.Write($Text)
    } finally {
        if ($sw) { $sw.Dispose() } elseif ($fs) { $fs.Dispose() }
    }
}

function Test-EmailAddress([string]$Addr) {
    if ([string]::IsNullOrWhiteSpace($Addr)) { return $false }
    try {
        $m = New-Object System.Net.Mail.MailAddress($Addr.Trim())
        return ($m.Address -ieq $Addr.Trim())
    } catch {
        return $false
    }
}

function Place($Control, [int]$X, [int]$Y, [int]$W, [int]$H) {
    [PMUI.Theme]::Place($Control, $X, $Y, $W, $H)
}

function New-Ctl([string]$Type, $Parent, [int]$X, [int]$Y, [int]$W, [int]$H) {
    $c = New-Object "PMUI.$Type"
    Place $c $X $Y $W $H
    if ($Parent) { $Parent.Controls.Add($c) }
    return $c
}

function New-Text($Parent, [int]$X, [int]$Y, [int]$W, [int]$H, $Font, $Color) {
    $l = New-Object System.Windows.Forms.Label
    $l.AutoSize = $false
    $l.UseMnemonic = $false
    $l.BackColor = [System.Drawing.Color]::Transparent
    $l.Font = $Font
    $l.ForeColor = $Color
    Place $l $X $Y $W $H
    if ($Parent) { $Parent.Controls.Add($l) }
    return $l
}

function New-Caption($Parent, [int]$X, [int]$Y, [int]$W) {
    return (New-Text $Parent $X $Y $W 18 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim))
}

function New-Dialog([string]$Title, [string]$Subtitle, [int]$W, [int]$H) {
    $d = New-Object PMUI.AppForm
    $d.Text = $Title
    $d.Title = $Title
    $d.Subtitle = $Subtitle
    $d.MinimizeBox = $false
    $d.ShowInTaskbar = $false
    $d.StartPosition = 'CenterParent'
    $d.SetDesignSize($W, $H)
    return $d
}

function Show-Msg([string]$Title, [string]$Text, [int]$Kind = 0, $Owner = $null) {
    if (-not $Owner) { $Owner = $Form }
    [void][PMUI.Dialogs]::Msg($Owner, $Title, $Text, [string[]]@((T 'btnOK')), 0, $Kind, 0)
}

function Show-Confirm([string]$Title, [string]$Text, $Owner = $null) {
    if (-not $Owner) { $Owner = $Form }
    $r = [PMUI.Dialogs]::Msg($Owner, $Title, $Text, [string[]]@((T 'btnYes'), (T 'btnNo')), 0, 3, 1)
    return ($r -eq 0)
}
#endregion

#region ---------------------------------------------------------------- Main Window
$Form = New-Object PMUI.AppForm
$Form.Text = "$AppName  $AppVerText"
$Form.Title = "$AppName  $AppVerText"
$Form.MinimizeBox = $true
$Form.SubtitleRight = 638
$Form.SetDesignSize(920, 710)

# Header controls (Language, About, Dark/Light Theme)
$btnLang  = New-Ctl 'FlatButton' $Form 648 24 104 34
$btnAbout = New-Ctl 'FlatButton' $Form 758 24 104 34
$btnTheme = New-Ctl 'FlatButton' $Form 868 24 32 34
$btnTheme.Font = [PMUI.Theme]::Icon
function Set-ThemeGlyph { $btnTheme.Text = if ([PMUI.Theme]::Light) { [string][char]0xE708 } else { [string][char]0xE706 } }
Set-ThemeGlyph

$ToolTip = New-Object System.Windows.Forms.ToolTip

# --- Left Card: Targets & Recipients ---
$cardTargets   = New-Ctl 'Card' $Form 20 84 484 444
$capTargets    = New-Caption $cardTargets 18 48 170
$btnImport     = New-Ctl 'FlatButton' $cardTargets 216 42 78 26
$btnImport.Font = [PMUI.Theme]::Small
$btnAddTarget  = New-Ctl 'FlatButton' $cardTargets 300 42 68 26
$btnAddTarget.Font = [PMUI.Theme]::Small
$btnEditTarget = New-Ctl 'FlatButton' $cardTargets 374 42 44 26
$btnEditTarget.Font = [PMUI.Theme]::Icon
$btnEditTarget.Text = [string][char]0xE70F
$btnEditTarget.Enabled = $false
$btnDelTarget  = New-Ctl 'FlatButton' $cardTargets 424 42 42 26
$btnDelTarget.Font = [PMUI.Theme]::Icon
$btnDelTarget.Text = [string][char]0xE74D
$btnDelTarget.Danger = $true
$btnDelTarget.Enabled = $false

$lblTargetHint = New-Text $cardTargets 18 72 448 16 ([PMUI.Theme]::Small) ([PMUI.Theme]::Accent2)
$tvTargets     = New-Ctl 'TargetEditorView' $cardTargets 18 92 448 160
[void]$tvTargets.List.Columns.Add('Method', [PMUI.Theme]::Px(60))
[void]$tvTargets.List.Columns.Add('Target', [PMUI.Theme]::Px(214))
[void]$tvTargets.List.Columns.Add('Alias', [PMUI.Theme]::Px(106))
[void]$tvTargets.List.Columns.Add('Status', [PMUI.Theme]::Px(48))

$capRecipients = New-Caption $cardTargets 18 262 448
$fldRecipients = New-Ctl 'Field' $cardTargets 18 282 448 144
$fldRecipients.Multiline = $true

# --- Right Card: SMTP & Monitoring Settings ---
$cardSmtp      = New-Ctl 'Card' $Form 516 84 384 444
$capSender     = New-Caption $cardSmtp 18 46 348
$fldSender     = New-Ctl 'Field' $cardSmtp 18 66 348 34

$capSmtpServer = New-Caption $cardSmtp 18 106 234
$fldSmtpServer = New-Ctl 'Field' $cardSmtp 18 126 234 34
$capSmtpPort   = New-Caption $cardSmtp 262 106 104
$fldSmtpPort   = New-Ctl 'Field' $cardSmtp 262 126 104 34
$lblPortHint   = New-Text $cardSmtp 18 162 348 16 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim)

$capSmtpUser   = New-Caption $cardSmtp 18 184 348
$fldSmtpUser   = New-Ctl 'Field' $cardSmtp 18 204 348 34

$capSmtpPass   = New-Caption $cardSmtp 18 244 348
$fldSmtpPass   = New-Ctl 'Field' $cardSmtp 18 264 306 34
$fldSmtpPass.PasswordChar = [char]0x25CF
$btnShowPass   = New-Ctl 'FlatButton' $cardSmtp 330 264 36 34
$btnShowPass.Font = [PMUI.Theme]::Icon
$btnShowPass.Text = [string][char]0xE7B3

$capInterval   = New-Caption $cardSmtp 18 304 110
$fldInterval   = New-Ctl 'Field' $cardSmtp 18 324 110 32
$fldInterval.Text = '30'
$capFailThresh = New-Caption $cardSmtp 137 304 110
$fldFailThresh = New-Ctl 'Field' $cardSmtp 137 324 110 32
$fldFailThresh.Text = '6'
$capCooldown   = New-Caption $cardSmtp 256 304 110
$fldCooldown   = New-Ctl 'Field' $cardSmtp 256 324 110 32
$fldCooldown.Text = '30'

$tgSslWarn     = New-Ctl 'Toggle' $cardSmtp 18 364 268 24
$tgSslWarn.Checked = $true
$fldSslDays    = New-Ctl 'Field' $cardSmtp 294 362 72 28
$fldSslDays.Text = '14'

$btnEdit       = New-Ctl 'FlatButton' $cardSmtp 18 398 168 34
$btnSave       = New-Ctl 'FlatButton' $cardSmtp 196 398 170 34
$btnSave.Primary = $true

# --- Status Card ---
$cardStat      = New-Ctl 'Card' $Form 20 540 880 98
$dotSvc        = New-Ctl 'StatusDot' $cardStat 18 16 14 14
$lblSvcStatus  = New-Text $cardStat 38 12 540 22 ([PMUI.Theme]::Bold) ([PMUI.Theme]::Text)
$lblLastCheck  = New-Text $cardStat 596 12 266 22 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim)
$lblLastCheck.TextAlign = 'MiddleRight'
$bar           = New-Ctl 'GlowBar' $cardStat 18 44 844 10
$lblDetail     = New-Text $cardStat 18 62 844 24 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim)

# --- Bottom Action Bar ---
$btnLog          = New-Ctl 'FlatButton' $Form 20 650 104 38
$btnLive         = New-Ctl 'FlatButton' $Form 132 650 128 38
$btnTools        = New-Ctl 'FlatButton' $Form 268 650 122 38
$btnTestMail     = New-Ctl 'FlatButton' $Form 398 650 126 38
$btnSvcAction    = New-Ctl 'FlatButton' $Form 724 650 176 38
$btnSvcAction.Primary = $true

# --- Tools Menu (WinBoot Studio style) ---
$ToolsMenu = [PMUI.DarkColors]::NewMenu()
$ToolsMenu.ShowCheckMargin = $false
$mnuToolScan   = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuToolScan.ForeColor = [PMUI.Theme]::Text
$mnuToolStats  = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuToolStats.ForeColor = [PMUI.Theme]::Text
$mnuToolSched  = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuToolSched.ForeColor = [PMUI.Theme]::Text
$mnuToolSep1   = New-Object System.Windows.Forms.ToolStripSeparator
$mnuToolImport = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuToolImport.ForeColor = [PMUI.Theme]::Text
$mnuToolExport = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuToolExport.ForeColor = [PMUI.Theme]::Text
[void]$ToolsMenu.Items.AddRange([System.Windows.Forms.ToolStripItem[]]@(
    $mnuToolScan, $mnuToolStats, $mnuToolSched, $mnuToolSep1, $mnuToolImport, $mnuToolExport
))

$autoSaveTimer = New-Object System.Windows.Forms.Timer
$autoSaveTimer.Interval = 450
$autoSaveTimer.Add_Tick({
    $autoSaveTimer.Stop()
    [void](Save-ConfigSilent)
})

function Schedule-AutoSave {
    if ($App.SuppressDirty) { return }
    $App.Dirty = $true
    $autoSaveTimer.Stop()
    $autoSaveTimer.Start()
}

$AllFields = @($fldRecipients, $fldSender, $fldSmtpServer, $fldSmtpPort, $fldSmtpUser, $fldSmtpPass, $fldInterval, $fldFailThresh, $fldCooldown, $fldSslDays)
foreach ($f in $AllFields) {
    $f.Box.Add_TextChanged({ if (-not $App.SuppressDirty) { Schedule-AutoSave } })
}
$fldSmtpPass.Box.Add_TextChanged({
    if (-not $App.SuppressDirty) {
        $App.PassDecryptFailed = $false
        $App.FailedRawSmtpPass = ''
    }
})
$tgSslWarn.Add_CheckedChanged({
    $fldSslDays.Enabled = ($tgSslWarn.Checked -and $App.EditMode -and -not $App.Busy)
    if (-not $App.SuppressDirty) { [void](Save-ConfigSilent) }
})

# Target list helpers
function Get-TargetEntries {
    $arr = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
    foreach ($it in $tvTargets.List.Items) {
        if ($it.Tag -is [PMUI.TargetEntry]) { $arr.Add($it.Tag) }
    }
    return @($arr)
}

function Update-TargetButtons {
    $hasSel = ($tvTargets.List.SelectedIndices.Count -gt 0)
    $btnEditTarget.Enabled = ($hasSel -and -not $App.Busy)
    $btnDelTarget.Enabled  = ($hasSel -and -not $App.Busy)
}

function Sort-TargetsPausedLast($Items) {
    $active = New-Object System.Collections.ArrayList
    $paused = New-Object System.Collections.ArrayList
    foreach ($x in @($Items)) {
        if ($null -eq $x) { continue }
        if ($x.Paused) { [void]$paused.Add($x) } else { [void]$active.Add($x) }
    }
    $out = New-Object System.Collections.ArrayList
    foreach ($x in $active) { [void]$out.Add($x) }
    foreach ($x in $paused) { [void]$out.Add($x) }
    return ,([object[]]$out.ToArray())
}

function Set-TargetEntries($Entries) {
    $ordered = Sort-TargetsPausedLast $Entries
    $savedTop = -1
    try { if ($tvTargets.List.TopItem) { $savedTop = $tvTargets.List.TopItem.Index } } catch {}
    $tvTargets.List.BeginUpdate()
    try {
        $tvTargets.List.Items.Clear()
        foreach ($e in $ordered) {
            if (-not $e) { continue }
            $it = New-Object System.Windows.Forms.ListViewItem($e.Kind)
            $it.Tag = $e
            [void]$it.SubItems.Add($e.Host)
            [void]$it.SubItems.Add($(if ($e.Alias) { $e.Alias } else { '—' }))
            $st = if ($e.Paused) { 'PAUSED' } else { [string]$App.TargetStatus[$e.Host.ToLowerInvariant()] }
            [void]$it.SubItems.Add($st)
            [void]$tvTargets.List.Items.Add($it)
        }
        $tvTargets.List.StretchLastColumn()
    } finally {
        $tvTargets.List.EndUpdate()
    }
    if ($savedTop -gt 0 -and $tvTargets.List.Items.Count -gt 0) {
        try {
            $idx = [Math]::Min($savedTop, $tvTargets.List.Items.Count - 1)
            $tvTargets.List.TopItem = $tvTargets.List.Items[$idx]
        } catch {}
    }
    Update-TargetButtons
}

function Update-TargetStatusDots {
    $changed = $false
    foreach ($it in $tvTargets.List.Items) {
        $te = $it.Tag
        if (-not ($te -is [PMUI.TargetEntry])) { continue }
        $st = if ($te.Paused) { 'PAUSED' } else { [string]$App.TargetStatus[$te.Host.ToLowerInvariant()] }
        if ($it.SubItems.Count -ge 4 -and $it.SubItems[3].Text -ne $st) {
            $it.SubItems[3].Text = $st
            $changed = $true
        }
    }
    if ($changed) { $tvTargets.List.Invalidate() }
}

# Target list right-click context menu
$TargetCtxMenu = [PMUI.DarkColors]::NewMenu()
$TargetCtxMenu.ShowCheckMargin = $false
$mnuTgtEdit   = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtEdit.ForeColor = [PMUI.Theme]::Text
$mnuTgtPause  = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtPause.ForeColor = [PMUI.Theme]::Text
$mnuTgtSep1   = New-Object System.Windows.Forms.ToolStripSeparator
$mnuTgtAuto   = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtAuto.ForeColor = [PMUI.Theme]::Text
$mnuTgtPing   = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtPing.ForeColor = [PMUI.Theme]::Text
$mnuTgtDns    = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtDns.ForeColor = [PMUI.Theme]::Text
$mnuTgtHttps  = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtHttps.ForeColor = [PMUI.Theme]::Text
$mnuTgtRdp    = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtRdp.ForeColor = [PMUI.Theme]::Text
$mnuTgtSep2   = New-Object System.Windows.Forms.ToolStripSeparator
$mnuTgtSelAll = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtSelAll.ForeColor = [PMUI.Theme]::Text
$mnuTgtDel    = New-Object System.Windows.Forms.ToolStripMenuItem; $mnuTgtDel.ForeColor = [PMUI.Theme]::Danger
[void]$TargetCtxMenu.Items.AddRange([System.Windows.Forms.ToolStripItem[]]@(
    $mnuTgtEdit, $mnuTgtPause, $mnuTgtSep1, $mnuTgtAuto, $mnuTgtPing, $mnuTgtDns, $mnuTgtHttps, $mnuTgtRdp, $mnuTgtSep2, $mnuTgtSelAll, $mnuTgtDel
))
$tvTargets.List.ContextMenuStrip = $TargetCtxMenu

# --- Language Menu ---
$LangMenu = [PMUI.DarkColors]::NewMenu()
foreach ($code in @($Lang.Keys | Sort-Object { $Lang[$_].langName })) {
    $mi = New-Object System.Windows.Forms.ToolStripMenuItem($Lang[$code].langName)
    $mi.Tag = $code
    $mi.ForeColor = [PMUI.Theme]::Text
    $mi.Add_Click({ param($o, $e) Set-Language ([string]$o.Tag) })
    [void]$LangMenu.Items.Add($mi)
}
#endregion

#region ---------------------------------------------------------------- Log Window
$LogForm = New-Object PMUI.AppForm
$LogForm.Header = $false
$LogForm.ShowInTaskbar = $false
$LogForm.MinimizeBox = $false
$LogForm.StartPosition = 'CenterParent'
$LogForm.SetDesignSize(720, 480)
$LogForm.Owner = $Form

$logCard = New-Ctl 'Card' $LogForm 16 16 688 378
$LogBox = New-Object System.Windows.Forms.RichTextBox
$LogBox.ReadOnly = $true; $LogBox.BorderStyle = 'None'; $LogBox.WordWrap = $false; $LogBox.DetectUrls = $false
$LogBox.BackColor = [PMUI.Theme]::Field; $LogBox.ForeColor = [PMUI.Theme]::Text; $LogBox.Font = [PMUI.Theme]::Mono
[PMUI.Glass]::DarkScroll($LogBox)
Place $LogBox 12 12 664 354
$logCard.Controls.Add($LogBox)

$lblLogInfo  = New-Text $LogForm 18 400 684 18 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim)
$btnLogRef   = New-Ctl 'FlatButton' $LogForm 16 426 112 36
$btnLogCopy  = New-Ctl 'FlatButton' $LogForm 136 426 132 36
$btnLogSave  = New-Ctl 'FlatButton' $LogForm 276 426 132 36
$btnLogClear = New-Ctl 'FlatButton' $LogForm 416 426 136 36
$btnLogClear.Danger = $true
$btnLogClose = New-Ctl 'FlatButton' $LogForm 584 426 120 36
$btnLogClose.Primary = $true

$LogForm.Add_FormClosing({ param($o, $e) if ($e.CloseReason -eq 'UserClosing') { $e.Cancel = $true; $LogForm.Hide() } })
$LogForm.Add_KeyDown({ param($o, $e) if ($e.KeyCode -eq 'Escape') { $LogForm.Hide() } })
$btnLogClose.Add_Click({ $LogForm.Hide() })
#endregion

#region ---------------------------------------------------------------- Live Target Status Window
$LiveForm = New-Object PMUI.AppForm
$LiveForm.ShowInTaskbar = $false
$LiveForm.MinimizeBox = $false
$LiveForm.StartPosition = 'CenterParent'
$LiveForm.SetDesignSize(840, 512)
$LiveForm.Owner = $Form

$liveCard = New-Ctl 'Card' $LiveForm 18 80 804 348
$lvTargets = New-Object PMUI.TargetListView
Place $lvTargets 12 12 780 324
[void]$lvTargets.Columns.Add('Alias', [PMUI.Theme]::Px(150))
[void]$lvTargets.Columns.Add('Method', [PMUI.Theme]::Px(70))
[void]$lvTargets.Columns.Add('Target', [PMUI.Theme]::Px(206))
[void]$lvTargets.Columns.Add('Status', [PMUI.Theme]::Px(176))
[void]$lvTargets.Columns.Add('Latency', [PMUI.Theme]::Px(82))
[void]$lvTargets.Columns.Add('Last check', [PMUI.Theme]::Px(92))
$liveCard.Controls.Add($lvTargets)

$liveBar      = New-Ctl 'GlowBar' $LiveForm 20 438 800 6
$lblLiveSum   = New-Text $LiveForm 20 458 516 24 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim)
$btnLivePing  = New-Ctl 'FlatButton' $LiveForm 548 452 148 36
$btnLivePing.Primary = $true
$btnLiveClose = New-Ctl 'FlatButton' $LiveForm 704 452 118 36

$LiveForm.Add_FormClosing({ param($o, $e) if ($e.CloseReason -eq 'UserClosing') { $e.Cancel = $true; $LiveForm.Hide() } })
$LiveForm.Add_KeyDown({ param($o, $e) if ($e.KeyCode -eq 'Escape') { $LiveForm.Hide() } })
$btnLiveClose.Add_Click({ $LiveForm.Hide() })
#endregion

#region ---------------------------------------------------------------- UI State & Localization
function Set-EditMode([bool]$Enable) {
    $App.EditMode = $Enable
    foreach ($f in $AllFields) { $f.ReadOnly = (-not $Enable) }
    $tvTargets.ReadOnly   = (-not $Enable)
    $tgSslWarn.Enabled    = ($Enable -and -not $App.Busy)
    $fldSslDays.Enabled   = ($Enable -and $tgSslWarn.Checked -and -not $App.Busy)
    $btnImport.Enabled    = (-not $App.Busy)
    $btnAddTarget.Enabled = (-not $App.Busy)
    $btnSave.Enabled      = ($Enable -and -not $App.Busy)
    $btnEdit.Enabled      = ((-not $Enable) -and -not $App.Busy)
    Update-TargetButtons
}

function Set-Busy([bool]$Busy, [string]$Message = '') {
    $App.Busy = $Busy
    $bar.Marquee = $Busy
    if ($Busy) {
        $bar.SplitMode = $false
        $bar.Error = $false
        $bar.OkMode = $false
        if ($Message) { $lblDetail.Text = $Message }
    }
    $btnSvcAction.Enabled    = (-not $Busy)
    $btnTestMail.Enabled     = (-not $Busy)
    $btnTools.Enabled        = (-not $Busy)
    $btnImport.Enabled       = (-not $Busy)
    $btnAddTarget.Enabled    = (-not $Busy)
    $tgSslWarn.Enabled       = ($App.EditMode -and -not $Busy)
    $fldSslDays.Enabled      = ($App.EditMode -and $tgSslWarn.Checked -and -not $Busy)
    $btnSave.Enabled         = ($App.EditMode -and -not $Busy)
    $btnEdit.Enabled         = ((-not $App.EditMode) -and -not $Busy)
    $btnLivePing.Enabled     = (-not $Busy)
    Update-TargetButtons
}

function Update-ServiceLabel {
    switch ($App.SvcState) {
        'Running' {
            $dotSvc.State = 1
            $lblSvcStatus.Text = T 'svcStatusPrefix' (T 'svcRunning')
            $lblSvcStatus.ForeColor = [PMUI.Theme]::Ok
        }
        'Stopped' {
            $dotSvc.State = 2
            $lblSvcStatus.Text = T 'svcStatusPrefix' (T 'svcStopped')
            $lblSvcStatus.ForeColor = [PMUI.Theme]::Danger
        }
        default {
            $dotSvc.State = 0
            $lblSvcStatus.Text = T 'svcStatusPrefix' (T 'svcNotInstalled')
            $lblSvcStatus.ForeColor = [PMUI.Theme]::Dim
        }
    }
    if ($App.SvcState -eq 'NotInstalled') {
        $btnSvcAction.Text    = T 'btnInstallSvc'
        $btnSvcAction.Primary = $true
        $btnSvcAction.Danger  = $false
    } else {
        $btnSvcAction.Text    = T 'btnUninstallSvc'
        $btnSvcAction.Primary = $false
        $btnSvcAction.Danger  = $true
    }
}

function Update-LiveList($Results) {
    $ordered = Sort-TargetsPausedLast $Results
    $inPlace = ($lvTargets.Items.Count -eq $ordered.Count)
    $savedTop = -1
    if (-not $inPlace) {
        try { if ($lvTargets.TopItem) { $savedTop = $lvTargets.TopItem.Index } } catch {}
    }
    $lvTargets.BeginUpdate()
    try {
        if (-not $inPlace) { $lvTargets.Items.Clear() }
        $up = 0; $down = 0
        for ($i = 0; $i -lt $ordered.Count; $i++) {
            $r = $ordered[$i]
            $aliasTxt = if ($r.Alias) { $r.Alias } else { T 'liveNoAlias' }
            $kindTxt  = [string]$r.Kind
            $hostTxt  = [string]$r.Host
            if ($r.Paused) {
                $tagVal = 'PAUSED'
                $stTxt  = T 'livePaused'
                $msTxt  = '—'
            } elseif ($r.Success) {
                $up++
                $tagVal = 'UP'
                $stTxt  = T 'liveUp'
                if ($r.SslDaysLeft -ne -999) {
                    $stTxt += (' · SSL {0}' -f (T 'sslDaysShort' $r.SslDaysLeft))
                } elseif ($r.Kind -eq 'AUTO' -or $r.Kind -eq 'HTTP' -or $r.Kind -eq 'HTTPS') {
                    $stTxt += (' ({0})' -f $r.StatusText)
                }
                $msTxt = '{0} ms' -f $r.RoundtripMs
            } else {
                $down++
                $tagVal = 'DOWN'
                $errDetail = if ($r.StatusText) { " ($($r.StatusText))" } else { '' }
                $stTxt = (T 'liveDown') + $errDetail
                $msTxt = '—'
            }
            $chkTxt = $r.CheckedAt.ToString('HH:mm:ss')

            if ($inPlace) {
                $it = $lvTargets.Items[$i]
                $it.Tag = $tagVal
                if ($it.Text -ne $aliasTxt) { $it.Text = $aliasTxt }
                if ($it.SubItems[1].Text -ne $kindTxt) { $it.SubItems[1].Text = $kindTxt }
                if ($it.SubItems[2].Text -ne $hostTxt) { $it.SubItems[2].Text = $hostTxt }
                if ($it.SubItems[3].Text -ne $stTxt)   { $it.SubItems[3].Text = $stTxt }
                if ($it.SubItems[4].Text -ne $msTxt)   { $it.SubItems[4].Text = $msTxt }
                if ($it.SubItems[5].Text -ne $chkTxt)  { $it.SubItems[5].Text = $chkTxt }
            } else {
                $it = New-Object System.Windows.Forms.ListViewItem($aliasTxt)
                $it.Tag = $tagVal
                [void]$it.SubItems.Add($kindTxt)
                [void]$it.SubItems.Add($hostTxt)
                [void]$it.SubItems.Add($stTxt)
                [void]$it.SubItems.Add($msTxt)
                [void]$it.SubItems.Add($chkTxt)
                [void]$lvTargets.Items.Add($it)
            }
        }
        $ts = if ($App.LastCheckTime) { $App.LastCheckTime.ToString('HH:mm:ss') } else { (Get-Date).ToString('HH:mm:ss') }
        $lblLiveSum.Text = T 'liveSummary' $up $down ($up + $down) $ts
        $liveBar.Marquee = $false
        $total = $up + $down
        if ($total -gt 0) {
            $liveBar.SplitMode = $true
            $liveBar.Value     = [math]::Round(($up * 100.0) / $total)
            $liveBar.Error     = ($down -gt 0)
            $liveBar.OkMode    = ($down -eq 0)
        } else {
            $liveBar.SplitMode = $false
            $liveBar.Value = 0; $liveBar.Error = $false; $liveBar.OkMode = $false
        }
    } finally {
        $lvTargets.EndUpdate()
        $lvTargets.Invalidate()
    }
    if (-not $inPlace -and $savedTop -gt 0 -and $lvTargets.Items.Count -gt 0) {
        try {
            $idx = [Math]::Min($savedTop, $lvTargets.Items.Count - 1)
            $lvTargets.TopItem = $lvTargets.Items[$idx]
        } catch {}
    }
}

function Set-LiveCheckingState([bool]$Checking, $Targets = $null) {
    $btnLivePing.Enabled = (-not $Checking -and -not $App.Busy)
    $btnLivePing.Text    = if ($Checking) { T 'livePending' } else { T 'btnPingNow' }
    if ($Checking) {
        $liveBar.SplitMode = $false; $liveBar.Error = $false; $liveBar.OkMode = $false; $liveBar.Marquee = $true
        $lblLiveSum.Text = T 'statusChecking' (@($Targets).Count)
        if ($Targets -and @($Targets).Count -gt 0) {
            $ordered = Sort-TargetsPausedLast $Targets
            $rebuild = ($lvTargets.Items.Count -ne $ordered.Count)
            $savedTop = -1
            if ($rebuild) {
                try { if ($lvTargets.TopItem) { $savedTop = $lvTargets.TopItem.Index } } catch {}
            }
            $lvTargets.BeginUpdate()
            try {
                if ($rebuild) {
                    $lvTargets.Items.Clear()
                    foreach ($t in $ordered) {
                        $aliasTxt = if ($t.Alias) { $t.Alias } else { T 'liveNoAlias' }
                        $it = New-Object System.Windows.Forms.ListViewItem($aliasTxt)
                        [void]$it.SubItems.Add($t.Kind)
                        [void]$it.SubItems.Add($t.Host)
                        if ($t.Paused) {
                            $it.Tag = 'PAUSED'
                            [void]$it.SubItems.Add((T 'livePaused'))
                            [void]$it.SubItems.Add('—')
                            [void]$it.SubItems.Add('—')
                        } else {
                            $it.Tag = 'WAIT'
                            [void]$it.SubItems.Add((T 'livePending'))
                            [void]$it.SubItems.Add('…')
                            [void]$it.SubItems.Add('…')
                        }
                        [void]$lvTargets.Items.Add($it)
                    }
                } else {
                    for ($i = 0; $i -lt $ordered.Count; $i++) {
                        $t = $ordered[$i]
                        $it = $lvTargets.Items[$i]
                        $aliasTxt = if ($t.Alias) { $t.Alias } else { T 'liveNoAlias' }
                        if ($it.Text -ne $aliasTxt) { $it.Text = $aliasTxt }
                        if ($it.SubItems[1].Text -ne $t.Kind) { $it.SubItems[1].Text = $t.Kind }
                        if ($it.SubItems[2].Text -ne $t.Host) { $it.SubItems[2].Text = $t.Host }
                        if ($t.Paused) {
                            $it.Tag = 'PAUSED'
                            $it.SubItems[3].Text = T 'livePaused'
                            $it.SubItems[4].Text = '—'
                        } else {
                            $it.Tag = 'WAIT'
                            $it.SubItems[3].Text = T 'livePending'
                        }
                    }
                }
            } finally {
                $lvTargets.EndUpdate()
                $lvTargets.Invalidate()
            }
            if ($rebuild -and $savedTop -gt 0 -and $lvTargets.Items.Count -gt 0) {
                try {
                    $idx = [Math]::Min($savedTop, $lvTargets.Items.Count - 1)
                    $lvTargets.TopItem = $lvTargets.Items[$idx]
                } catch {}
            }
        }
    } else {
        $liveBar.Marquee = $false
    }
}

function Update-PingSummary($Results) {
    if ($App.Busy) { return }
    $arr = @($Results | Where-Object { -not $_.Paused })
    if ($arr.Count -eq 0) {
        $bar.SplitMode = $false; $bar.Value = 0; $bar.Error = $false; $bar.OkMode = $false
        $lblDetail.Text = if (@($Results).Count -gt 0) { T 'statusAllPaused' } else { T 'statusNoTargets' }
        return
    }
    $up = @($arr | Where-Object { $_.Success })
    $down = @($arr | Where-Object { -not $_.Success })
    $bar.SplitMode = $true
    $bar.Value     = [math]::Round(($up.Count * 100.0) / $arr.Count)
    $bar.Error     = ($down.Count -gt 0)
    $bar.OkMode    = ($down.Count -eq 0)
    if ($down.Count -gt 0) {
        $downNames = ($down | Select-Object -First 3 | ForEach-Object { $_.Display }) -join ', '
        if ($down.Count -gt 3) { $downNames += " (+$($down.Count - 3))" }
        $lblDetail.Text = if ($App.IsMonitoring) { T 'statusMonitoringDown' $up.Count $arr.Count $downNames } else { T 'statusCheckedDown' $up.Count $arr.Count $downNames }
    } else {
        $lblDetail.Text = if ($App.IsMonitoring) { T 'statusMonitoring' $up.Count $arr.Count } else { T 'statusChecked' $up.Count $arr.Count }
    }
    if ($App.LastCheckTime) {
        $lblLastCheck.Text = T 'statusLastCheck' ($App.LastCheckTime.ToString('HH:mm:ss'))
    }
}

function Apply-Language {
    $Form.Subtitle = T 'appSubtitle'
    $btnLang.Text  = ($Lang[$App.Lang].langName) + '  ▾'
    $btnAbout.Text = T 'btnAbout'
    $ToolTip.SetToolTip($btnTheme, (T 'tipTheme'))
    $ToolTip.SetToolTip($btnShowPass, (T 'tipShowPass'))

    foreach ($mi in $LangMenu.Items) { $mi.Checked = ([string]$mi.Tag -eq $App.Lang) }

    $cardTargets.Title  = T 'cardTargets'
    $capTargets.Text    = T 'lblTargets'
    $btnImport.Text     = T 'btnImport'
    $btnAddTarget.Text  = T 'btnAddTarget'
    $ToolTip.SetToolTip($btnImport, (T 'tipImport'))
    $ToolTip.SetToolTip($btnEditTarget, (T 'tipEditTarget'))
    $ToolTip.SetToolTip($btnDelTarget, (T 'tipDelTarget'))
    $lblTargetHint.Text = T 'hintTargets'
    $tvTargets.List.Columns[0].Text = T 'colMethod'
    $tvTargets.List.Columns[1].Text = T 'colHost'
    $tvTargets.List.Columns[2].Text = T 'colAlias'
    $tvTargets.List.Columns[3].Text = T 'colStatus'
    $mnuTgtEdit.Text   = T 'ctxEditTarget'
    $mnuTgtPause.Text  = T 'ctxPauseTarget'
    $mnuTgtAuto.Text   = T 'ctxSetAuto'
    $mnuTgtPing.Text   = T 'ctxSetPing'
    $mnuTgtDns.Text    = T 'ctxSetDns'
    $mnuTgtHttps.Text  = T 'ctxSetHttps'
    $mnuTgtRdp.Text    = T 'ctxSetRdp'
    $mnuTgtSelAll.Text = T 'ctxSelectAll'
    $mnuTgtDel.Text    = T 'ctxDelete'
    $capRecipients.Text = T 'lblRecipients'

    $btnTools.Text      = (T 'btnTools') + '  ▾'
    $mnuToolScan.Text   = T 'mnuToolScan'
    $mnuToolStats.Text  = T 'mnuToolStats'
    $mnuToolSched.Text  = T 'mnuToolSched'
    $mnuToolImport.Text = T 'mnuToolImport'
    $mnuToolExport.Text = T 'mnuToolExport'

    $cardSmtp.Title     = T 'cardSmtp'
    $capSender.Text     = T 'lblSender'
    $capSmtpServer.Text = T 'lblSmtpServer'
    $capSmtpPort.Text   = T 'lblSmtpPort'
    $lblPortHint.Text   = T 'hintSmtpPort'
    $capSmtpUser.Text   = T 'lblSmtpUser'
    $capSmtpPass.Text   = T 'lblSmtpPass'
    $capInterval.Text   = T 'lblInterval'
    $capFailThresh.Text = T 'lblFailThresh'
    $capCooldown.Text   = T 'lblCooldown'
    $tgSslWarn.Text     = T 'lblSslWarn'

    $btnSave.Text         = T 'btnSave'
    $btnEdit.Text         = T 'btnEdit'
    $btnLog.Text          = T 'btnShowLog'
    $btnLive.Text         = T 'btnLiveStatus'
    $btnTestMail.Text     = T 'btnTestMail'

    # Log window
    $LogForm.Text     = T 'logTitle'
    $btnLogRef.Text   = T 'btnRefresh'
    $btnLogCopy.Text  = T 'btnCopyAll'
    $btnLogSave.Text  = T 'btnSaveAs'
    $btnLogClear.Text = T 'btnClearLog'
    $btnLogClose.Text = T 'btnClose'

    # Live status window
    $LiveForm.Text     = T 'liveTitle'
    $LiveForm.Title    = T 'liveTitle'
    $LiveForm.Subtitle = T 'liveSubtitle'
    $lvTargets.Columns[0].Text = T 'colAlias'
    $lvTargets.Columns[1].Text = T 'colMethod'
    $lvTargets.Columns[2].Text = T 'colHost'
    $lvTargets.Columns[3].Text = T 'colStatus'
    $lvTargets.Columns[4].Text = T 'colLatency'
    $lvTargets.Columns[5].Text = T 'colChecked'
    $btnLivePing.Text  = T 'btnPingNow'
    $btnLiveClose.Text = T 'btnClose'

    Update-ServiceLabel
    if (-not $App.Busy) {
        if ($App.LastResults.Count -gt 0 -and ($App.IsMonitoring -or $LiveForm.Visible)) {
            Update-PingSummary $App.LastResults
            Update-LiveList $App.LastResults
        } elseif ($App.SvcState -eq 'Running') {
            $tc = (Get-TargetEntries).Count
            $lblDetail.Text = T 'statusSvcActive' $tc
        } else {
            $lblDetail.Text = T 'statusIdle'
        }
    }
}

function Set-Language([string]$Code) {
    if (-not $Lang.ContainsKey($Code)) { return }
    if ($App.Lang -eq $Code) { return }
    $App.Lang = $Code
    Set-Setting 'Language' $Code
    Apply-Language
    if (-not $App.SuppressDirty -and (Test-Path -LiteralPath $ConfigFile)) { [void](Save-ConfigSilent) }
}
#endregion

#region ---------------------------------------------------------------- Configuration Load / Save
function Load-Config {
    $App.SuppressDirty = $true
    $App.PassDecryptFailed = $false
    $App.FailedRawSmtpPass = ''
    try {
        if (Test-Path -LiteralPath $ConfigFile) {
            $raw = Read-TextShared $ConfigFile
            $c = @{}
            foreach ($line in ($raw -split '\r?\n')) {
                $t = $line.Trim()
                if (-not $t -or $t.StartsWith(';') -or $t.StartsWith('#') -or $t.StartsWith('[')) { continue }
                $eq = $t.IndexOf('=')
                if ($eq -gt 0) {
                    $c[$t.Substring(0, $eq).Trim()] = $t.Substring($eq + 1).Trim()
                }
            }
            if ($c.ContainsKey('Target')) {
                $parsed = @($c['Target'] -split ';' | ForEach-Object { [PMUI.TargetEntry]::Parse($_) } | Where-Object { $_ })
                Set-TargetEntries $parsed
            }
            if ($c.ContainsKey('Recipients')) {
                $rcpts = @($c['Recipients'] -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
                $fldRecipients.Text = $rcpts -join "`r`n"
            }
            if ($c.ContainsKey('Sender'))       { $fldSender.Text     = $c['Sender'] }
            if ($c.ContainsKey('SmtpServer'))   { $fldSmtpServer.Text = $c['SmtpServer'] }
            if ($c.ContainsKey('SmtpPort'))     {
                $fldSmtpPort.Text   = $c['SmtpPort']
                $pp = 0
                if ([int]::TryParse($c['SmtpPort'], [ref]$pp) -and $pp -ge 1 -and $pp -le 65535) { $App.LastValidPort = $pp.ToString() }
            }
            if ($c.ContainsKey('SmtpUser'))     { $fldSmtpUser.Text   = $c['SmtpUser'] }
            if ($c.ContainsKey('SmtpPass'))     { $fldSmtpPass.Text   = Unprotect-Secret $c['SmtpPass'] }
            if ($c.ContainsKey('PingInterval')) {
                $iv = 0
                if ([int]::TryParse($c['PingInterval'], [ref]$iv) -and $iv -ge 5) {
                    $fldInterval.Text = $iv.ToString()
                    $App.LastValidInt = $iv.ToString()
                }
            }
            if ($c.ContainsKey('FailThreshold')) {
                $ft = 0
                if ([int]::TryParse($c['FailThreshold'], [ref]$ft) -and $ft -ge 1 -and $ft -le 100) {
                    $fldFailThresh.Text = $ft.ToString()
                    $App.LastValidFail = $ft.ToString()
                }
            }
            if ($c.ContainsKey('CooldownMinutes')) {
                $cd = 0
                if ([int]::TryParse($c['CooldownMinutes'], [ref]$cd) -and $cd -ge 1 -and $cd -le 1440) {
                    $fldCooldown.Text = $cd.ToString()
                    $App.LastValidCool = $cd.ToString()
                }
            }
            if ($c.ContainsKey('CheckSsl')) {
                $tgSslWarn.Checked = ($c['CheckSsl'] -ne '0')
            }
            if ($c.ContainsKey('SslWarnDays')) {
                $sd = 0
                if ([int]::TryParse($c['SslWarnDays'], [ref]$sd) -and $sd -ge 1 -and $sd -le 90) {
                    $fldSslDays.Text = $sd.ToString()
                    $App.LastValidSsl = $sd.ToString()
                }
            }
            if ($c.ContainsKey('QuietEnabled')) { $App.QuietEnabled = ($c['QuietEnabled'] -eq '1') }
            if ($c.ContainsKey('QuietStart') -and $c['QuietStart'] -match '^\d{2}:\d{2}$') { $App.QuietStart = $c['QuietStart'] }
            if ($c.ContainsKey('QuietEnd') -and $c['QuietEnd'] -match '^\d{2}:\d{2}$') { $App.QuietEnd = $c['QuietEnd'] }
            if ($c.ContainsKey('DailySummary')) { $App.DailySummary = ($c['DailySummary'] -eq '1') }
            if ($c.ContainsKey('SummaryTime') -and $c['SummaryTime'] -match '^\d{2}:\d{2}$') { $App.SummaryTime = $c['SummaryTime'] }
            if ($c.ContainsKey('Language')) {
                $rc = Resolve-LangCode $c['Language']
                if ($rc) { $App.Lang = $rc }
            }
        }
        $App.Dirty = $false
    } catch {
        # Keep defaults on malformed config
    } finally {
        $App.SuppressDirty = $false
        $App.ConfigLoaded  = $true
    }
}

function Save-ConfigSilent([bool]$Force = $false) {
    if (-not $Force -and ($App.SuppressDirty -or (-not $App.ConfigLoaded))) { return $false }
    $App.LastSaveError = ''
    try {
        $autoSaveTimer.Stop()
        $targets    = Get-TargetEntries
        $targetLine = ($targets | ForEach-Object { $_.RawConfig }) -join ';'
        $rcptList   = @($fldRecipients.Text -split '\r?\n|;' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        $rcptLine   = $rcptList -join ';'
        $senderText = $fldSender.Text.Trim()
        $passPlain  = $fldSmtpPass.Text.Trim()
        if (-not $passPlain -and $App.PassDecryptFailed -and $App.FailedRawSmtpPass) {
            # Preserve undecryptable DPAPI entry until user explicitly enters a new password
            $encPass = $App.FailedRawSmtpPass
        } else {
            $encPass = Protect-Secret $passPlain
            if ($passPlain) {
                $App.PassDecryptFailed = $false
                $App.FailedRawSmtpPass = ''
            }
        }

        $iv = 0; if ([int]::TryParse($fldInterval.Text.Trim(), [ref]$iv) -and $iv -ge 5) { $App.LastValidInt = $iv.ToString() } else { $iv = [int]$App.LastValidInt }
        $ft = 0; if ([int]::TryParse($fldFailThresh.Text.Trim(), [ref]$ft) -and $ft -ge 1 -and $ft -le 100) { $App.LastValidFail = $ft.ToString() } else { $ft = [int]$App.LastValidFail }
        $cd = 0; if ([int]::TryParse($fldCooldown.Text.Trim(), [ref]$cd) -and $cd -ge 1 -and $cd -le 1440) { $App.LastValidCool = $cd.ToString() } else { $cd = [int]$App.LastValidCool }
        $sd = 0; if ([int]::TryParse($fldSslDays.Text.Trim(), [ref]$sd) -and $sd -ge 1 -and $sd -le 90) { $App.LastValidSsl = $sd.ToString() } else { $sd = [int]$App.LastValidSsl }
        $pt = $fldSmtpPort.Text.Trim(); $p = 0
        if (-not $pt) { $portText = '' }
        elseif ([int]::TryParse($pt, [ref]$p) -and $p -ge 1 -and $p -le 65535) { $portText = $p.ToString(); $App.LastValidPort = $portText }
        else { $portText = $App.LastValidPort }

        $sslFlag   = if ($tgSslWarn.Checked) { '1' } else { '0' }
        $quietFlag = if ($App.QuietEnabled) { '1' } else { '0' }
        $sumFlag   = if ($App.DailySummary) { '1' } else { '0' }

        $cfg = @(
            '[Config]'
            "Target=$targetLine"
            "Recipients=$rcptLine"
            "Sender=$senderText"
            "SmtpServer=$($fldSmtpServer.Text.Trim())"
            "SmtpPort=$portText"
            "SmtpUser=$($fldSmtpUser.Text.Trim())"
            "SmtpPass=$encPass"
            "Language=$($App.Lang)"
            "PingInterval=$($iv)"
            "FailThreshold=$($ft)"
            "CooldownMinutes=$($cd)"
            "CheckSsl=$($sslFlag)"
            "SslWarnDays=$($sd)"
            "QuietEnabled=$($quietFlag)"
            "QuietStart=$($App.QuietStart)"
            "QuietEnd=$($App.QuietEnd)"
            "DailySummary=$($sumFlag)"
            "SummaryTime=$($App.SummaryTime)"
        ) -join "`r`n"

        Write-TextShared $ConfigFile $cfg
        Protect-ConfigAcl $ConfigFile
        Set-Setting 'Language' $App.Lang
        $App.Dirty = $false
        return $true
    } catch {
        $App.LastSaveError = $_.Exception.Message
        return $false
    }
}

function Save-Config {
    if ($autoSaveTimer.Enabled) { $autoSaveTimer.Stop() }
    $targets = Get-TargetEntries
    if ($targets.Count -eq 0) {
        Show-Msg (T 'capWarning') (T 'msgInvalidTarget') 1
        return $false
    }

    $iv = 0
    if (-not [int]::TryParse($fldInterval.Text.Trim(), [ref]$iv) -or $iv -lt 5) {
        Show-Msg (T 'capWarning') (T 'msgInvalidInterval') 1
        $fldInterval.Text = $App.LastValidInt
        return $false
    }

    $ft = 0
    if (-not [int]::TryParse($fldFailThresh.Text.Trim(), [ref]$ft) -or $ft -lt 1 -or $ft -gt 100) {
        Show-Msg (T 'capWarning') (T 'msgInvalidFailThresh') 1
        return $false
    }

    $cd = 0
    if (-not [int]::TryParse($fldCooldown.Text.Trim(), [ref]$cd) -or $cd -lt 1 -or $cd -gt 1440) {
        Show-Msg (T 'capWarning') (T 'msgInvalidCooldown') 1
        return $false
    }

    $sd = 14
    if ($tgSslWarn.Checked) {
        if (-not [int]::TryParse($fldSslDays.Text.Trim(), [ref]$sd) -or $sd -lt 1 -or $sd -gt 90) {
            Show-Msg (T 'capWarning') (T 'msgInvalidSslDays') 1
            return $false
        }
    }

    $portText = $fldSmtpPort.Text.Trim()
    if ($portText) {
        $p = 0
        if (-not [int]::TryParse($portText, [ref]$p) -or $p -lt 1 -or $p -gt 65535) {
            Show-Msg (T 'capWarning') (T 'msgInvalidPort') 1
            return $false
        }
        $portText = $p.ToString()
    }

    $senderText = $fldSender.Text.Trim()
    if ($senderText -and -not (Test-EmailAddress $senderText)) {
        Show-Msg (T 'capWarning') (T 'msgInvalidSender') 1
        return $false
    }

    $rcptList = @($fldRecipients.Text -split '\r?\n|;' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $badRcpts = @($rcptList | Where-Object { -not (Test-EmailAddress $_) })
    if ($badRcpts.Count -gt 0) {
        Show-Msg (T 'capWarning') (T 'msgInvalidRecipient' ($badRcpts -join ', ')) 1
        return $false
    }

    $App.LastValidInt  = $iv.ToString()
    $App.LastValidFail = $ft.ToString()
    $App.LastValidCool = $cd.ToString()
    $App.LastValidSsl  = $sd.ToString()
    if ($portText) { $App.LastValidPort = $portText }

    try {
        if (-not (Save-ConfigSilent $true)) {
            $err = if ($App.LastSaveError) { $App.LastSaveError } else { 'Could not write config.ini.' }
            Show-Msg (T 'capError') (T 'msgConfigSaveFail' $err) 2
            return $false
        }
        $App.SuppressDirty = $true
        Set-TargetEntries $targets
        $fldRecipients.Text = $rcptList -join "`r`n"
        $fldInterval.Text   = $iv.ToString()
        $fldFailThresh.Text = $ft.ToString()
        $fldCooldown.Text   = $cd.ToString()
        $fldSslDays.Text    = $sd.ToString()
        $App.SuppressDirty = $false
        $App.Dirty = $false
        $App.IsMonitoring = $true
        Set-EditMode $false
        $lblDetail.Text = T 'msgConfigSaved'
        Start-LivePingCycle $true $false
        return $true
    } catch {
        Show-Msg (T 'capError') $_.Exception.Message 2
        return $false
    }
}
#endregion

#region ---------------------------------------------------------------- Service Status & Live Ping
function Refresh-ServiceStatus {
    $prev = $App.SvcState
    try {
        $svc = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
        if (-not $svc) {
            $App.SvcState = 'NotInstalled'
        } elseif ($svc.Status -eq 'Running') {
            $App.SvcState = 'Running'
            if ($prev -ne 'Running') {
                $App.IsMonitoring = $true
                Set-EditMode $false
            }
        } else {
            $App.SvcState = 'Stopped'
            if ($prev -eq 'Running' -and $App.IsMonitoring) {
                $App.IsMonitoring = $false
                Set-EditMode $true
            }
        }
    } catch {
        $App.SvcState = 'NotInstalled'
    }

    Update-ServiceLabel
    if (-not $App.Busy) {
        if ($App.SvcState -eq 'Running' -and (-not $LiveForm.Visible)) {
            $targets = Get-TargetEntries
            $statRows = @(Read-UptimeStats)
            $statMap = @{}
            foreach ($sr in $statRows) { $statMap[$sr.Host.ToLowerInvariant()] = $sr }
            $upCnt = 0; $downList = New-Object System.Collections.Generic.List[string]; $activeCnt = 0; $matched = 0
            foreach ($tg in $targets) {
                $k = $tg.Host.ToLowerInvariant()
                if ($tg.Paused) { $App.TargetStatus[$k] = 'PAUSED'; continue }
                $activeCnt++
                $sr = $statMap[$k]
                $stNow = $null
                if ($sr -and ($sr.LastStatus -eq 'UP' -or $sr.LastStatus -eq 'DOWN')) {
                    $stNow = $sr.LastStatus
                    $App.TargetStatus[$k] = $stNow
                } elseif ($App.TargetStatus[$k] -eq 'UP' -or $App.TargetStatus[$k] -eq 'DOWN') {
                    $stNow = $App.TargetStatus[$k]
                }
                if ($stNow) {
                    $matched++
                    if ($stNow -eq 'UP') { $upCnt++ }
                    else { $downList.Add($tg.Display) }
                }
            }
            Update-TargetStatusDots
            if ($matched -gt 0 -and $activeCnt -gt 0) {
                $bar.SplitMode = $true
                $bar.Value     = [math]::Round(($upCnt * 100.0) / $activeCnt)
                $bar.Error     = ($downList.Count -gt 0)
                $bar.OkMode    = ($downList.Count -eq 0)
                if ($downList.Count -gt 0) {
                    $dn = ($downList | Select-Object -First 3) -join ', '
                    if ($downList.Count -gt 3) { $dn += " (+$($downList.Count - 3))" }
                    $lblDetail.Text = T 'statusSvcDown' $upCnt $activeCnt $dn
                } else {
                    $lblDetail.Text = T 'statusSvcOk' $upCnt $activeCnt
                }
                try {
                    if (Test-Path -LiteralPath $StatsFile) {
                        $stTime = (Get-Item -LiteralPath $StatsFile -ErrorAction Stop).LastWriteTime
                        $lblLastCheck.Text = T 'statusLastCheck' ($stTime.ToString('HH:mm:ss'))
                    }
                } catch {}
            } elseif ($App.LastResults.Count -gt 0) {
                Update-PingSummary $App.LastResults
            } else {
                $bar.SplitMode = $false; $bar.Value = 100; $bar.Error = $false; $bar.OkMode = $true
                $lblDetail.Text = T 'statusSvcActive' $targets.Count
            }
        } elseif ($prev -eq 'Running' -and $App.SvcState -ne 'Running') {
            $bar.SplitMode = $false; $bar.Value = 0; $bar.Error = $false; $bar.OkMode = $false
            $lblDetail.Text = T 'statusIdle'
        }
    }
    return ($App.SvcState -eq 'Running')
}

function Invoke-QuickProbeTargets($TargetsToProbe) {
    $list = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
    foreach ($t in @($TargetsToProbe)) {
        if ($t -is [PMUI.TargetEntry] -and (-not $t.Paused)) { $list.Add($t) }
    }
    if ($list.Count -eq 0) { return }
    $cbQ = [Action[PMUI.PingCheckResult[]]]{
        param($res)
        foreach ($r in @($res)) {
            $k = $r.Host.ToLowerInvariant()
            $App.TargetStatus[$k] = if ($r.Paused) { 'PAUSED' } elseif ($r.Success) { 'UP' } else { 'DOWN' }
        }
        Update-TargetStatusDots
        if ($App.SvcState -eq 'Running' -and (-not $LiveForm.Visible)) {
            [void](Refresh-ServiceStatus)
        }
    }
    [PMUI.NetHelper]::PingBatchAsync($Form, $list.ToArray(), 1500, $cbQ)
}

function Start-LivePingCycle([bool]$Manual = $false, [bool]$ShowPopup = $false) {
    if ($App.PingInFlight) { return }
    $targets = Get-TargetEntries
    if ($targets.Count -eq 0) {
        $App.LastResults = @()
        if ($LiveForm.Visible) {
            Set-LiveCheckingState $false
            Update-LiveList @()
            if ($ShowPopup) { Show-Msg (T 'capInfo') (T 'statusNoTargets') 0 $LiveForm }
        }
        if (-not $App.Busy -and $App.SvcState -ne 'Running') {
            $bar.SplitMode = $false; $bar.Value = 0; $bar.Error = $false; $bar.OkMode = $false
            $lblDetail.Text = T 'statusNoTargets'
        }
        return
    }
    $App.PingInFlight = $true
    $App.ActivePingEpoch = $App.PingEpoch
    if ($LiveForm.Visible -and ($Manual -or $lvTargets.Items.Count -eq 0)) {
        Set-LiveCheckingState $true $targets
    }
    if (-not $App.Busy -and $App.SvcState -ne 'Running' -and ($Manual -or $App.LastResults.Count -eq 0)) {
        $lblDetail.Text = T 'statusChecking' $targets.Count
    }
    $App.LivePopup = $ShowPopup
    $cb = [Action[PMUI.PingCheckResult[]]]{
        param($res)
        $App.PingInFlight = $false
        $App.LastResults = @($res)
        $App.LastCheckTime = Get-Date
        foreach ($r in $App.LastResults) {
            $k = $r.Host.ToLowerInvariant()
            $App.TargetStatus[$k] = if ($r.Paused) { 'PAUSED' } elseif ($r.Success) { 'UP' } else { 'DOWN' }
        }
        if ($LiveForm.Visible) {
            Set-LiveCheckingState $false
            Update-LiveList $App.LastResults
        }
        if ($App.ActivePingEpoch -eq $App.PingEpoch) {
            if ($App.SvcState -ne 'Running' -and ($App.IsMonitoring -or $LiveForm.Visible)) {
                Update-UptimeStatsFromGui $App.LastResults
            }
            Update-TargetStatusDots
            if ($App.IsMonitoring -or ($LiveForm.Visible -and $App.SvcState -ne 'Running')) {
                Update-PingSummary $App.LastResults
            } elseif ($App.SvcState -eq 'Running' -and (-not $App.EditMode)) {
                $lblLastCheck.Text = T 'statusLastCheck' ($App.LastCheckTime.ToString('HH:mm:ss'))
            }
        }
        if ($App.LivePopup -and $LiveForm.Visible) {
            $App.LivePopup = $false
            $active = @($App.LastResults | Where-Object { -not $_.Paused })
            $paused = @($App.LastResults | Where-Object { $_.Paused })
            $up     = @($active | Where-Object { $_.Success })
            $down   = @($active | Where-Object { -not $_.Success })
            $lines  = New-Object System.Collections.Generic.List[string]
            if ($active.Count -eq 0 -and $paused.Count -gt 0) {
                $lines.Add((T 'statusAllPaused'))
            } elseif ($down.Count -eq 0) {
                $lines.Add((T 'msgLiveAllOk' $up.Count $active.Count))
            } else {
                $lines.Add((T 'msgLiveSomeDown' $up.Count $active.Count $down.Count))
            }
            $lines.Add('')
            $ordered = @($down) + @($up) + @($paused)
            $shown = 0
            foreach ($r in $ordered) {
                if ($shown -ge 12) { $lines.Add((T 'msgLiveMore' ($ordered.Count - 12))); break }
                if ($r.Paused) {
                    $lines.Add(('⏸  {0}  [{1}]  —  {2}' -f $r.Display, $r.Kind, (T 'livePaused')))
                } elseif ($r.Success) {
                    $extra = if ($r.SslDaysLeft -ne -999) { (' · SSL ' + (T 'sslDaysShort' $r.SslDaysLeft)) } elseif ($r.Kind -eq 'AUTO' -and $r.StatusText) { (' (' + $r.StatusText + ')') } else { '' }
                    $lines.Add(('✓  {0}  [{1}]  —  {2} ms{3}' -f $r.Display, $r.Kind, $r.RoundtripMs, $extra))
                } else {
                    $reason = if ($r.StatusText) { $r.StatusText } else { T 'liveDown' }
                    $lines.Add(('✗  {0}  [{1}]  —  {2}' -f $r.Display, $r.Kind, $reason))
                }
                $shown++
            }
            $kind = if ($active.Count -eq 0) { 0 } elseif ($down.Count -eq 0) { 4 } elseif ($up.Count -eq 0) { 2 } else { 1 }
            $cap  = if ($active.Count -eq 0) { T 'capInfo' } elseif ($down.Count -eq 0) { T 'capSuccess' } elseif ($up.Count -eq 0) { T 'capError' } else { T 'capWarning' }
            Show-Msg $cap ($lines -join "`n") $kind $LiveForm
        }
    }
    [PMUI.NetHelper]::PingBatchAsync($Form, $targets, 1500, $cb)
}

$mainTimer = New-Object System.Windows.Forms.Timer
$mainTimer.Interval = 5000
$mainTimer.Add_Tick({
    if ($App.Busy) { return }
    $running = Refresh-ServiceStatus
    if (($App.IsMonitoring -and -not $running) -or ($running -and $LiveForm.Visible)) {
        Start-LivePingCycle
    }
})
#endregion

#region ---------------------------------------------------------------- Background Service Worker (Install / Uninstall)
$bgTimer = New-Object System.Windows.Forms.Timer
$bgTimer.Interval = 120
$bgTimer.Add_Tick({
    $job = $App.BgJob
    if (-not $job) { $bgTimer.Stop(); return }
    if (-not $job.Async.IsCompleted) { return }
    $bgTimer.Stop()
    $App.BgJob = $null
    $errMsg = $null
    try {
        [void]$job.PS.EndInvoke($job.Async)
        if ($job.PS.Streams.Error.Count -gt 0) {
            $errMsg = ($job.PS.Streams.Error | ForEach-Object { $_.ToString() }) -join "`n"
        }
    } catch {
        $errMsg = if ($_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }
    } finally {
        try { $job.PS.Dispose() } catch {}
    }
    Set-Busy $false
    [void](Refresh-ServiceStatus)
    if ($errMsg) {
        $bar.Error = $true; $bar.Value = 100
        Show-Msg (T 'capError') (T 'msgSvcError' $errMsg) 2
    } else {
        Show-Msg (T 'capSuccess') $job.SuccessMsg 4
    }
})

function Start-BgServiceAction([scriptblock]$Script, [object[]]$ArgsList, [string]$BusyText, [string]$SuccessMsg) {
    Set-Busy $true $BusyText
    $ps = [powershell]::Create()
    [void]$ps.AddScript($Script)
    foreach ($a in $ArgsList) { [void]$ps.AddArgument($a) }
    $async = $ps.BeginInvoke()
    $App.BgJob = @{ PS = $ps; Async = $async; SuccessMsg = $SuccessMsg }
    $bgTimer.Start()
}
#endregion

#region ---------------------------------------------------------------- Log & About Dialogs
function Test-ValidTargetEntry($Entry) {
    if (-not $Entry -or [string]::IsNullOrWhiteSpace($Entry.ProbeHost)) { return $false }
    $h = $Entry.ProbeHost.Trim()
    if ($Entry.Kind -eq 'HTTP' -or $Entry.Kind -eq 'HTTPS') {
        $uri = $null
        return ([System.Uri]::TryCreate($h, [System.UriKind]::Absolute, [ref]$uri) -and $uri.Host -and ($uri.Host -eq 'localhost' -or $uri.Host.Contains('.') -or $uri.Host.Contains(':')))
    }
    $ip = $null
    if ([System.Net.IPAddress]::TryParse($h, [ref]$ip)) {
        # Reject partial integers like "12345" that IPAddress.TryParse accepts as 0.0.48.57
        if ($ip.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork -and ($h -notmatch '^\d{1,3}(\.\d{1,3}){3}$')) { return $false }
        return $true
    }
    if ($h -ieq 'localhost') { return $true }
    # Reject all-numeric dotted strings that failed IPAddress.TryParse (e.g. 999.999.1.1)
    if ($h -match '^[\d.]+$') { return $false }
    # Must look like a valid hostname (has a dot with valid labels, TLD not all digits)
    if ($h -match '^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$' -and ($h -notmatch '\.\d+$')) { return $true }
    # Allow single-label internal hostname only if TCP port was explicitly given
    if ($Entry.Kind -eq 'TCP' -and $Entry.Port -ge 1 -and $Entry.Port -le 65535 -and $h -match '^[A-Za-z0-9][A-Za-z0-9-]{0,62}$') { return $true }
    return $false
}

function Try-ExtractSmartTarget([string]$Line) {
    # Handles reversed or free-form lines like:
    #   "DNS Sunucu - 192.168.1.10"
    #   "Web Portal: https://ardahan.edu.tr"
    #   "Muhasebe (192.168.75.30:3389)"
    $m = [regex]::Match($Line, '(?i)\b((?:https?|auto|tcp|dns|ping)://[^\s,;()\[\]]+|\d{1,3}(?:\.\d{1,3}){3}(?::\d{1,5})?)')
    if (-not $m.Success) { return $null }
    $spec = $m.Groups[1].Value.TrimEnd('.', ',', ';', ':', ')')
    $rest = ($Line.Substring(0, $m.Index) + ' ' + $Line.Substring($m.Index + $m.Length)).Trim()
    $rest = ($rest -replace '[\s\-–—|#=:,/()\[\]]+', ' ').Trim()
    $candidate = if ($rest) { "$spec - $($rest.Replace(';', ','))" } else { $spec }
    $e = [PMUI.TargetEntry]::Parse($candidate)
    if (Test-ValidTargetEntry $e) { return $e }
    return $null
}

function Import-TargetsFromFile([string]$Path) {
    $raw = Read-TextShared $Path
    $ext = [IO.Path]::GetExtension($Path).ToLowerInvariant()
    $list = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
    $invalid = 0

    # 1. NetPulse / Ping Monitor config.ini format (Target=...)
    if ($ext -eq '.ini' -and $raw -match '(?m)^\s*Target\s*=\s*(.+)$') {
        foreach ($part in ($Matches[1].Trim() -split ';')) {
            $e = [PMUI.TargetEntry]::Parse($part)
            if (Test-ValidTargetEntry $e) { $list.Add($e) } elseif ($part.Trim()) { $invalid++ }
        }
        return @{ Targets = @($list); Invalid = $invalid }
    }

    $lines = @($raw -split '\r?\n')
    $isCsv = ($ext -eq '.csv')
    $lineIdx = 0
    foreach ($ln in $lines) {
        $lineIdx++
        $t = $ln.Trim().Trim([char]0xFEFF)
        if (-not $t -or $t.StartsWith('#') -or $t.StartsWith(';') -or ($t.StartsWith('[') -and $t.EndsWith(']'))) { continue }

        # Detect delimited columns (quote-aware for CSV, semicolon, or tab-separated)
        $cols = $null
        if ($isCsv -or $t.Contains("`t") -or ($t.Contains(';') -and ($t -notmatch ' - ')) -or ($t.Contains(',') -and ($t -notmatch ' - '))) {
            $delim = if ($t.Contains("`t")) { "`t" } elseif ($t.Contains(';') -and (-not $isCsv -or (-not $t.Contains(',')))) { ';' } else { ',' }
            $rawCols = New-Object System.Collections.ArrayList
            $curCol = New-Object System.Text.StringBuilder
            $inQ = $false
            for ($ci = 0; $ci -lt $t.Length; $ci++) {
                $ch = $t[$ci]
                if ($ch -eq '"') {
                    if ($inQ -and ($ci + 1) -lt $t.Length -and $t[$ci + 1] -eq '"') {
                        [void]$curCol.Append('"'); $ci++
                    } else {
                        $inQ = -not $inQ
                    }
                } elseif ($ch -eq [char]$delim -and (-not $inQ)) {
                    [void]$rawCols.Add($curCol.ToString().Trim())
                    $curCol.Length = 0
                } else {
                    [void]$curCol.Append($ch)
                }
            }
            [void]$rawCols.Add($curCol.ToString().Trim())
            if ($rawCols.Count -ge 2) { $cols = [string[]]$rawCols.ToArray([string]) }
        }

        $parsed = $null
        if ($cols) {
            $c0 = $cols[0].ToLowerInvariant()
            if ($lineIdx -le 2 -and $c0 -in @('ip', 'host', 'hostname', 'target', 'address', 'adres', 'hedef', 'ip address', 'ip adresi', 'url', 'server', 'sunucu', 'alias', 'ad', 'name', 'isim')) {
                continue
            }
            $h = $cols[0]
            if ($h) {
                $spec = $h; $al = ''; $rowPaused = $false
                if ($cols.Count -eq 2) {
                    $c1 = $cols[1]; $pn = 0
                    if ([int]::TryParse($c1, [ref]$pn) -and $pn -ge 1 -and $pn -le 65535 -and ($h -notmatch ':\d+$')) {
                        $spec = "${h}:${pn}"
                    } else {
                        $al = $c1
                    }
                } else {
                    $c1 = $cols[1]; $c2 = $cols[2]; $pn1 = 0; $pn2 = 0
                    if ([int]::TryParse($c1, [ref]$pn1) -and $pn1 -ge 1 -and $pn1 -le 65535) {
                        $spec = "${h}:${pn1}"; $al = $c2
                    } elseif ([int]::TryParse($c2, [ref]$pn2) -and $pn2 -ge 1 -and $pn2 -le 65535) {
                        $spec = "${h}:${pn2}"; $al = $c1
                    } elseif ($c1.ToLowerInvariant() -in @('auto', 'ping', 'tcp', 'http', 'https', 'dns')) {
                        $m = $c1.ToLowerInvariant()
                        $hasScheme = ($h -match '^(?i)(?:pause:)?(?:auto|ping|tcp|http|https|dns)://')
                        if ($hasScheme) {
                            $spec = $h
                        } elseif ($m -eq 'ping') {
                            $spec = $h
                        } elseif ($m -eq 'tcp' -and $h -match ':\d+$') {
                            $spec = $h
                        } else {
                            $spec = "${m}://${h}"
                        }
                        $al = $c2
                        if ($cols.Count -ge 4 -and $cols[3].ToLowerInvariant() -in @('1', 'true', 'yes', 'paused', 'evet')) {
                            $rowPaused = $true
                        }
                    } else {
                        $al = $c1
                    }
                }
                if ($rowPaused -and (-not $spec.StartsWith('pause:', [StringComparison]::OrdinalIgnoreCase))) {
                    $spec = "pause:$spec"
                }
                $entryStr = if ($al) { "$spec - $($al.Replace(';', ','))" } else { $spec }
                $e = [PMUI.TargetEntry]::Parse($entryStr)
                if (Test-ValidTargetEntry $e) { $parsed = $e }
            }
        }

        if (-not $parsed) {
            # Standard direct parse (handles "IP - Alias", "IP Alias", "IP:Port Alias", "auto://IP Alias", etc.)
            $e = [PMUI.TargetEntry]::Parse($t)
            if (Test-ValidTargetEntry $e) { $parsed = $e }
        }

        if (-not $parsed) {
            # Fallback smart extraction (handles reversed lines like "DNS Server - 192.168.1.10" or "Web: https://...")
            $parsed = Try-ExtractSmartTarget $t
        }

        if ($parsed) {
            # Default unspecified plain targets to Smart Auto (auto://) unless explicit scheme/port/method was given
            $explicitPing = ($t -match '(?i)\bping://') -or ($cols -and $cols.Count -ge 2 -and $cols[1].ToLowerInvariant() -eq 'ping')
            if ($parsed.Kind -eq 'PING' -and (-not $explicitPing)) {
                $autoRaw = 'auto://' + $parsed.Host
                if ($parsed.Alias) { $autoRaw += ' - ' + $parsed.Alias }
                if ($parsed.Paused) { $autoRaw = 'pause:' + $autoRaw }
                $ae = [PMUI.TargetEntry]::Parse($autoRaw)
                if ($ae) { $parsed = $ae }
            }
            $list.Add($parsed)
        } else { $invalid++ }
    }
    return @{ Targets = @($list); Invalid = $invalid }
}

function Strip-MethodSuffix([string]$Alias) {
    if (-not $Alias) { return '' }
    return ($Alias -replace '(\s*\((?:Ping|DNS|HTTP|HTTPS|TCP:\d+)\))+\s*$', '').Trim()
}

function Get-BareHost([PMUI.TargetEntry]$Entry) {
    if (-not $Entry) { return '' }
    $s = ($Entry.ProbeHost -replace '^(?:https?|auto|ping|tcp|dns)://', '')
    $s = ($s -split '/')[0].Trim()
    return ($s -replace ':\d+$', '').Trim('[', ']')
}

function Export-TargetsToFile {
    $targets = Get-TargetEntries
    if ($targets.Count -eq 0) {
        Show-Msg (T 'capInfo') (T 'statusNoTargets') 0
        return
    }
    $sfd = New-Object System.Windows.Forms.SaveFileDialog
    $sfd.Title    = T 'exportTitle'
    $sfd.Filter   = T 'exportFilter'
    $sfd.FileName = ('NetPulse_Targets_{0:yyyyMMdd}' -f (Get-Date))
    if ($sfd.ShowDialog($Form) -eq 'OK') {
        try {
            $ext = [IO.Path]::GetExtension($sfd.FileName).ToLowerInvariant()
            if ($ext -eq '.csv') {
                $sb = New-Object System.Text.StringBuilder
                [void]$sb.AppendLine('Target,Method,Alias,Paused')
                foreach ($t in $targets) {
                    $escH = '"' + $t.Host.Replace('"', '""') + '"'
                    $escA = '"' + ($t.Alias -replace '"', '""') + '"'
                    $pTxt = if ($t.Paused) { '1' } else { '0' }
                    [void]$sb.AppendLine("$escH,$($t.Kind),$escA,$pTxt")
                }
                [IO.File]::WriteAllText($sfd.FileName, $sb.ToString(), (New-Object System.Text.UTF8Encoding $true))
            } else {
                $lines = @($targets | ForEach-Object { $_.RawConfig })
                [IO.File]::WriteAllText($sfd.FileName, ($lines -join "`r`n"), (New-Object System.Text.UTF8Encoding $false))
            }
            Show-Msg (T 'capSuccess') (T 'msgExportDone' $targets.Count $sfd.FileName) 4
        } catch {
            Show-Msg (T 'capError') $_.Exception.Message 2
        }
    }
    $sfd.Dispose()
}

function Show-ScheduleSettings {
    $d = New-Dialog (T 'schedTitle') (T 'schedSub') 540 420
    $card = New-Ctl 'Card' $d 20 80 500 266

    # Section 1: Maintenance Window (Quiet Hours)
    $tgQuiet   = New-Ctl 'Toggle' $card 18 18 464 26; $tgQuiet.Text = T 'schedQuietToggle'; $tgQuiet.Checked = [bool]$App.QuietEnabled
    $capQStart = New-Caption $card 18 52 150; $capQStart.Text = T 'schedStart'
    $fldQStart = New-Ctl 'Field' $card 18 72 150 32; $fldQStart.Text = $App.QuietStart
    $capQEnd   = New-Caption $card 184 52 150; $capQEnd.Text = T 'schedEnd'
    $fldQEnd   = New-Ctl 'Field' $card 184 72 150 32; $fldQEnd.Text = $App.QuietEnd
    $lblQHint  = New-Text $card 18 108 464 22 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim); $lblQHint.Text = T 'schedQuietHint'

    # Section 2: Daily Summary E-Mail
    $tgSum     = New-Ctl 'Toggle' $card 18 148 464 26; $tgSum.Text = T 'schedSumToggle'; $tgSum.Checked = [bool]$App.DailySummary
    $capSTime  = New-Caption $card 18 182 150; $capSTime.Text = T 'schedSumTime'
    $fldSTime  = New-Ctl 'Field' $card 18 202 150 32; $fldSTime.Text = $App.SummaryTime
    $lblSHint  = New-Text $card 184 204 298 32 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim); $lblSHint.Text = T 'schedSumHint'

    $btnCancel = New-Ctl 'FlatButton' $d 256 362 124 38; $btnCancel.Text = T 'btnCancel'
    $btnOk     = New-Ctl 'FlatButton' $d 390 362 130 38; $btnOk.Text = T 'btnApply'; $btnOk.Primary = $true

    $ctx = @{ d = $d; tgQ = $tgQuiet; fldQS = $fldQStart; fldQE = $fldQEnd; tgS = $tgSum; fldST = $fldSTime }
    $syncEn = {
        $ctx.fldQS.Enabled = $ctx.tgQ.Checked
        $ctx.fldQE.Enabled = $ctx.tgQ.Checked
        $ctx.fldST.Enabled = $ctx.tgS.Checked
    }.GetNewClosure()
    $tgQuiet.Add_CheckedChanged($syncEn)
    $tgSum.Add_CheckedChanged($syncEn)
    & $syncEn

    $btnCancel.Add_Click({ $ctx.d.Close() }.GetNewClosure())
    $btnOk.Add_Click({
        $rx = '^([01]\d|2[0-3]):[0-5]\d$'
        if ($ctx.tgQ.Checked -and (($ctx.fldQS.Text.Trim() -notmatch $rx) -or ($ctx.fldQE.Text.Trim() -notmatch $rx))) {
            Show-Msg (T 'capWarning') (T 'msgInvalidTime') 1 $ctx.d; return
        }
        if ($ctx.tgS.Checked -and ($ctx.fldST.Text.Trim() -notmatch $rx)) {
            Show-Msg (T 'capWarning') (T 'msgInvalidTime') 1 $ctx.d; return
        }
        $App.QuietEnabled = $ctx.tgQ.Checked
        $App.QuietStart   = $ctx.fldQS.Text.Trim()
        $App.QuietEnd     = $ctx.fldQE.Text.Trim()
        $App.DailySummary = $ctx.tgS.Checked
        $App.SummaryTime  = $ctx.fldST.Text.Trim()
        Save-ConfigSilent
        $ctx.d.Close()
        Show-Msg (T 'capSuccess') (T 'msgSchedUpdated') 4
    }.GetNewClosure())
    $d.Add_KeyDown({ param($o, $e) if ($e.KeyCode -eq 'Escape') { $ctx.d.Close() } }.GetNewClosure())
    [void]$d.ShowDialog($Form)
    $d.Dispose()
}

function Show-NetworkScan {
    $d = New-Dialog (T 'scanTitle') (T 'scanSub') 780 582
    $topCard = New-Ctl 'Card' $d 20 80 740 134

    # Adapter / Subnet quick picker (active route NIC first + any VLANs from target list)
    $capAdap = New-Caption $topCard 18 12 326; $capAdap.Text = T 'scanAdapter'
    $drpAdap = New-Ctl 'DropField' $topCard 18 32 326 30
    $adapLabels = New-Object System.Collections.Generic.List[string]
    $adapPfx    = New-Object System.Collections.Generic.List[string]
    $seenPfx    = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($rawSub in ([PMUI.NetHelper]::GetLocalSubnets())) {
        $sp = $rawSub.IndexOf('|')
        if ($sp -gt 0) {
            $p = $rawSub.Substring(0, $sp)
            $l = $rawSub.Substring($sp + 1)
            if ($seenPfx.Add($p)) { $adapPfx.Add($p); $adapLabels.Add($l) }
        }
    }
    foreach ($te in (Get-TargetEntries)) {
        $bh = Get-BareHost $te
        if ($bh -match '^(\d{1,3}\.\d{1,3}\.\d{1,3})\.\d{1,3}$') {
            $tp = $Matches[1]
            if ($seenPfx.Add($tp)) { $adapPfx.Add($tp); $adapLabels.Add((T 'scanTargetVlan' $tp)) }
        }
    }
    if ($adapLabels.Count -gt 0) { $drpAdap.SetItems([string[]]@($adapLabels), 0) }
    $defPfx = if ($adapPfx.Count -gt 0) { $adapPfx[0] } else { [PMUI.NetHelper]::GetDefaultSubnetPrefix() }

    $tgPorts = New-Ctl 'Toggle' $topCard 362 18 360 24; $tgPorts.Text = T 'scanPorts'; $tgPorts.Checked = $true
    $tgDns   = New-Ctl 'Toggle' $topCard 362 44 360 24; $tgDns.Text = T 'scanDns'; $tgDns.Checked = $true

    $capPfx = New-Caption $topCard 18 70 148; $capPfx.Text = T 'scanPrefix'
    $fldPfx = New-Ctl 'Field' $topCard 18 90 148 32; $fldPfx.Text = $defPfx
    $capS   = New-Caption $topCard 174 70 60; $capS.Text = T 'scanStart'
    $fldS   = New-Ctl 'Field' $topCard 174 90 60 32; $fldS.Text = '1'
    $capE   = New-Caption $topCard 242 70 60; $capE.Text = T 'scanEnd'
    $fldE   = New-Ctl 'Field' $topCard 242 90 60 32; $fldE.Text = '254'

    $btnScan = New-Ctl 'FlatButton' $topCard 314 90 142 32; $btnScan.Text = T 'btnScanStart'; $btnScan.Primary = $true
    $scanBar = New-Ctl 'GlowBar' $topCard 468 101 146 10
    $lblScan = New-Text $topCard 618 95 104 22 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim); $lblScan.TextAlign = 'MiddleRight'

    $resCard = New-Ctl 'Card' $d 20 224 740 282
    $lvScan  = New-Object PMUI.TargetListView
    $lvScan.MultiSelect = $true
    Place $lvScan 12 12 716 258
    [void]$lvScan.Columns.Add((T 'scanColIp'), [PMUI.Theme]::Px(132))
    [void]$lvScan.Columns.Add((T 'colMethod'), [PMUI.Theme]::Px(74))
    [void]$lvScan.Columns.Add((T 'scanColHost'), [PMUI.Theme]::Px(188))
    [void]$lvScan.Columns.Add((T 'scanColPorts'), [PMUI.Theme]::Px(168))
    [void]$lvScan.Columns.Add((T 'colLatency'), [PMUI.Theme]::Px(76))
    [void]$lvScan.Columns.Add((T 'scanColRec'), [PMUI.Theme]::Px(74))
    $resCard.Controls.Add($lvScan)

    $btnSelAll = New-Ctl 'FlatButton' $d 20 522 112 38; $btnSelAll.Text = T 'ctxSelectAll'
    $segAddAs  = New-Ctl 'Segmented' $d 142 524 296 34
    $segAddAs.SetOptions([string[]]@((T 'scanAddAuto'), (T 'scanAddRec')))
    $btnAddSel = New-Ctl 'FlatButton' $d 448 522 182 38; $btnAddSel.Text = T 'scanAddBtn'; $btnAddSel.Primary = $true; $btnAddSel.Enabled = $false
    $btnClose  = New-Ctl 'FlatButton' $d 640 522 120 38; $btnClose.Text = T 'btnClose'

    $scanTimer = New-Object System.Windows.Forms.Timer
    $scanTimer.Interval = 100

    $ctx = @{
        d = $d; fldPfx = $fldPfx; fldS = $fldS; fldE = $fldE; tgPorts = $tgPorts; tgDns = $tgDns
        drpAdap = $drpAdap; adapPfx = @($adapPfx)
        btnScan = $btnScan; scanBar = $scanBar; lblScan = $lblScan; lv = $lvScan
        segAddAs = $segAddAs; btnAddSel = $btnAddSel; session = $null; timer = $scanTimer
        scanning = $false; results = @(); lastRendered = -1
    }

    $drpAdap.Add_Changed({
        $i = $ctx.drpAdap.SelectedIndex
        if ($i -ge 0 -and $i -lt $ctx.adapPfx.Count) { $ctx.fldPfx.Text = $ctx.adapPfx[$i] }
    }.GetNewClosure())

    $renderRows = {
        param($arr)
        $ctx.results = @($arr)
        $ctx.lv.BeginUpdate()
        try {
            $ctx.lv.Items.Clear()
            foreach ($r in $ctx.results) {
                $it = New-Object System.Windows.Forms.ListViewItem($r.Ip)
                $it.Tag = 'UP'
                $kindTxt = if ($r.PingOk) { 'PING' } else { 'TCP' }
                [void]$it.SubItems.Add($kindTxt)
                [void]$it.SubItems.Add($(if ($r.Hostname) { $r.Hostname } else { '—' }))
                $portsTxt = if ($r.OpenPorts.Count -gt 0) { ($r.OpenPorts -join ', ') } else { '—' }
                [void]$it.SubItems.Add($portsTxt)
                [void]$it.SubItems.Add($(if ($r.PingOk) { "$($r.PingMs) ms" } else { '—' }))
                [void]$it.SubItems.Add($r.RecommendedKind)
                [void]$ctx.lv.Items.Add($it)
            }
            $ctx.lv.StretchLastColumn()
        } finally {
            $ctx.lv.EndUpdate()
        }
        $ctx.btnAddSel.Enabled = ($ctx.results.Count -gt 0)
    }.GetNewClosure()

    $scanTimer.Add_Tick({
        $sess = $ctx.session
        if (-not $sess) { $ctx.timer.Stop(); return }
        $pct = $sess.Percent
        $ctx.scanBar.Value = $pct
        $fc = $sess.FoundCount
        if ($sess.IsFinished) {
            $ctx.timer.Stop()
            $ctx.scanning = $false
            $finalArr = $sess.GetResultsSorted()
            $sess.Dispose()
            $ctx.session = $null
            $ctx.btnScan.Text = T 'btnScanStart'
            $ctx.btnScan.Danger = $false; $ctx.btnScan.Primary = $true
            $ctx.scanBar.Value = 100; $ctx.scanBar.OkMode = $true
            & $renderRows $finalArr
            $ctx.lblScan.Text = T 'scanFoundCount' $ctx.results.Count
        } else {
            $ctx.lblScan.Text = if ($fc -gt 0) { "$pct% ($fc)" } else { "$pct%" }
            if ($fc -ne $ctx.lastRendered -and $fc -gt 0) {
                $ctx.lastRendered = $fc
                & $renderRows ($sess.GetResultsSorted())
            }
        }
    }.GetNewClosure())

    $btnScan.Add_Click({
        if ($ctx.scanning) {
            if ($ctx.session) { $ctx.session.Cancel() }
            return
        }
        $pfx = $ctx.fldPfx.Text.Trim().TrimEnd('.')
        if ($pfx -notmatch '^\d{1,3}\.\d{1,3}\.\d{1,3}$') {
            Show-Msg (T 'capWarning') (T 'msgInvalidSubnet') 1 $ctx.d; return
        }
        $s = 0; $e = 0
        if (-not [int]::TryParse($ctx.fldS.Text.Trim(), [ref]$s) -or -not [int]::TryParse($ctx.fldE.Text.Trim(), [ref]$e) -or $s -lt 1 -or $e -gt 254 -or $s -gt $e) {
            Show-Msg (T 'capWarning') (T 'msgInvalidRange') 1 $ctx.d; return
        }
        $ctx.scanning = $true
        $ctx.lastRendered = -1
        $ctx.lv.Items.Clear()
        $ctx.results = @()
        $ctx.btnAddSel.Enabled = $false
        $ctx.btnScan.Text = T 'btnScanStop'
        $ctx.btnScan.Primary = $false; $ctx.btnScan.Danger = $true
        $ctx.scanBar.Value = 0; $ctx.scanBar.Error = $false; $ctx.scanBar.OkMode = $false; $ctx.scanBar.SplitMode = $false
        $ctx.lblScan.Text = '0%'
        $ctx.session = [PMUI.NetHelper]::StartSubnetScan($pfx, $s, $e, $ctx.tgPorts.Checked, $ctx.tgDns.Checked)
        $ctx.timer.Start()
    }.GetNewClosure())

    $btnSelAll.Add_Click({ foreach ($it in $ctx.lv.Items) { $it.Selected = $true } }.GetNewClosure())

    $btnAddSel.Add_Click({
        $idxs = @($ctx.lv.SelectedIndices | ForEach-Object { [int]$_ })
        if ($idxs.Count -eq 0) {
            Show-Msg (T 'capInfo') (T 'msgScanSelectOne') 0 $ctx.d; return
        }
        $useAuto = ($ctx.segAddAs.SelectedIndex -eq 0)
        if (-not $App.EditMode) { $App.IsMonitoring = $false; Set-EditMode $true }
        $cur  = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        foreach ($e in (Get-TargetEntries)) { [void]$seen.Add($e.Host); $cur.Add($e) }
        $added = 0; $dups = 0
        $newlyAdded = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        foreach ($i in $idxs) {
            $r = $ctx.results[$i]
            $spec = if ($useAuto) { "auto://$($r.Ip)" } else { $r.RecommendedSpec }
            $raw  = if ($r.Hostname) { "$spec - $($r.Hostname)" } else { $spec }
            $pe   = [PMUI.TargetEntry]::Parse($raw)
            if ($pe) {
                if ($seen.Add($pe.Host)) { $cur.Add($pe); $newlyAdded.Add($pe); $added++ } else { $dups++ }
            }
        }
        Set-TargetEntries @($cur)
        [void](Save-ConfigSilent)
        Invoke-QuickProbeTargets @($newlyAdded)
        Show-Msg (T 'capSuccess') (T 'msgScanAdded' $added $dups) 4 $ctx.d
    }.GetNewClosure())

    $btnClose.Add_Click({ $ctx.d.Close() }.GetNewClosure())
    $d.Add_FormClosing({
        $ctx.timer.Stop()
        if ($ctx.session) { try { $ctx.session.Dispose() } catch {}; $ctx.session = $null }
    }.GetNewClosure())
    $d.Add_KeyDown({ param($o, $e) if ($e.KeyCode -eq 'Escape') { $ctx.d.Close() } }.GetNewClosure())
    [void]$d.ShowDialog($Form)
    $scanTimer.Dispose()
    $d.Dispose()
}

function Update-UptimeStatsFromGui($Results) {
    $arr = @($Results)
    if ($arr.Count -eq 0) { return }
    try {
        $lastSum = ''
        $map = [ordered]@{}
        if (Test-Path -LiteralPath $StatsFile) {
            $raw = Read-TextShared $StatsFile
            foreach ($ln in ($raw -split '\r?\n')) {
                $t = $ln.Trim()
                if (-not $t) { continue }
                if ($t.StartsWith('#LastSummaryDate=')) { $lastSum = $t.Substring(17).Trim(); continue }
                if ($t.StartsWith('#')) { continue }
                $p = $t.Split('|')
                if ($p.Length -lt 9) { continue }
                [long]$tot = 0; [long]$ok = 0; [long]$out = 0; [long]$sum = 0; [long]$cnt = 0
                [void][long]::TryParse($p[3], [ref]$tot)
                [void][long]::TryParse($p[4], [ref]$ok)
                [void][long]::TryParse($p[5], [ref]$out)
                [void][long]::TryParse($p[6], [ref]$sum)
                [void][long]::TryParse($p[7], [ref]$cnt)
                $map[$p[0].ToLowerInvariant()] = @{
                    Host = $p[0]; Kind = $p[1]; Alias = $p[2]; Total = $tot; Ok = $ok
                    Outages = $out; Sum = $sum; Cnt = $cnt; LastStatus = $p[8]
                }
            }
        }
        foreach ($r in $arr) {
            $k = $r.Host.ToLowerInvariant()
            if (-not $map.Contains($k)) {
                $map[$k] = @{ Host = $r.Host; Kind = $r.Kind; Alias = $r.Alias; Total = [long]0; Ok = [long]0; Outages = [long]0; Sum = [long]0; Cnt = [long]0; LastStatus = '' }
            }
            $st = $map[$k]
            $st.Kind  = $r.Kind
            $st.Alias = ($r.Alias -replace '\|', '/')
            if ($r.Paused) {
                $st.LastStatus = 'PAUSED'
            } else {
                $prevSt = $st.LastStatus
                $st.Total++
                if ($r.Success) {
                    $st.Ok++
                    $st.LastStatus = 'UP'
                    if ($r.RoundtripMs -ge 0) { $st.Sum += [long]$r.RoundtripMs; $st.Cnt++ }
                } else {
                    if ($prevSt -ne 'DOWN') { $st.Outages++ }
                    $st.LastStatus = 'DOWN'
                }
            }
        }
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("#LastSummaryDate=$lastSum")
        foreach ($v in $map.Values) {
            [void]$sb.AppendLine(('{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}|{8}' -f $v.Host, $v.Kind, $v.Alias, $v.Total, $v.Ok, $v.Outages, $v.Sum, $v.Cnt, $v.LastStatus))
        }
        Write-TextShared $StatsFile $sb.ToString()
    } catch {}
}

function Read-UptimeStats {
    $rows = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $StatsFile)) { return @() }
    try {
        $raw = Read-TextShared $StatsFile
        foreach ($ln in ($raw -split '\r?\n')) {
            $t = $ln.Trim()
            if (-not $t -or $t.StartsWith('#')) { continue }
            $p = $t.Split('|')
            if ($p.Length -lt 9) { continue }
            [long]$tot = 0; [long]$ok = 0; [long]$out = 0; [long]$sum = 0; [long]$cnt = 0
            [void][long]::TryParse($p[3], [ref]$tot)
            [void][long]::TryParse($p[4], [ref]$ok)
            [void][long]::TryParse($p[5], [ref]$out)
            [void][long]::TryParse($p[6], [ref]$sum)
            [void][long]::TryParse($p[7], [ref]$cnt)
            $pct = if ($tot -gt 0) { [math]::Round(($ok * 100.0) / $tot, 2) } else { -1.0 }
            $avg = if ($cnt -gt 0) { [math]::Round([double]$sum / $cnt) } else { -1 }
            [void]$rows.Add([pscustomobject]@{
                Host = $p[0]; Kind = $p[1]; Alias = $p[2]; Total = $tot; Ok = $ok
                Outages = $out; AvgMs = $avg; Uptime = $pct; LastStatus = $p[8]
            })
        }
    } catch {}
    return $rows.ToArray()
}

function Show-UptimeStats {
    $d = New-Dialog (T 'statsTitle') (T 'statsSub') 820 510
    $card = New-Ctl 'Card' $d 20 80 780 340
    $lv = New-Object PMUI.TargetListView
    Place $lv 12 12 756 316
    [void]$lv.Columns.Add((T 'colAlias'), [PMUI.Theme]::Px(148))
    [void]$lv.Columns.Add((T 'colMethod'), [PMUI.Theme]::Px(66))
    [void]$lv.Columns.Add((T 'colHost'), [PMUI.Theme]::Px(198))
    [void]$lv.Columns.Add((T 'statsColUptime'), [PMUI.Theme]::Px(112))
    [void]$lv.Columns.Add((T 'statsColOutages'), [PMUI.Theme]::Px(74))
    [void]$lv.Columns.Add((T 'statsColAvgMs'), [PMUI.Theme]::Px(78))
    [void]$lv.Columns.Add((T 'statsColChecks'), [PMUI.Theme]::Px(74))
    $card.Controls.Add($lv)

    $lblSum    = New-Text $d 22 428 776 20 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim)
    $btnRef    = New-Ctl 'FlatButton' $d 20 456 106 36; $btnRef.Text = T 'btnRefresh'
    $btnSend   = New-Ctl 'FlatButton' $d 134 456 184 36; $btnSend.Text = T 'btnSendSummary'; $btnSend.Primary = $true
    $btnExpCsv = New-Ctl 'FlatButton' $d 326 456 176 36; $btnExpCsv.Text = T 'btnExportCsv'
    $btnReset  = New-Ctl 'FlatButton' $d 510 456 120 36; $btnReset.Text = T 'btnResetStats'; $btnReset.Danger = $true
    $btnClose  = New-Ctl 'FlatButton' $d 680 456 120 36; $btnClose.Text = T 'btnClose'

    $ctx = @{ d = $d; lv = $lv; lblSum = $lblSum; btnRef = $btnRef; btnSend = $btnSend; rows = @() }

    $load = {
        $rawRows = @(Read-UptimeStats)
        $gDown = New-Object System.Collections.ArrayList
        $gAct  = New-Object System.Collections.ArrayList
        $gPau  = New-Object System.Collections.ArrayList
        foreach ($r in $rawRows) {
            if ($r.LastStatus -eq 'PAUSED') { [void]$gPau.Add($r) }
            elseif ($r.LastStatus -eq 'DOWN') { [void]$gDown.Add($r) }
            else { [void]$gAct.Add($r) }
        }
        $ordered = New-Object System.Collections.ArrayList
        foreach ($r in $gDown) { [void]$ordered.Add($r) }
        foreach ($r in $gAct)  { [void]$ordered.Add($r) }
        foreach ($r in $gPau)  { [void]$ordered.Add($r) }
        $ctx.rows = [object[]]$ordered.ToArray()

        $savedTop = -1
        try { if ($ctx.lv.TopItem) { $savedTop = $ctx.lv.TopItem.Index } } catch {}
        $ctx.lv.BeginUpdate()
        try {
            $ctx.lv.Items.Clear()
            $sumU = 0.0; $cntU = 0; $totOut = [long]0
            foreach ($r in $ctx.rows) {
                $it = New-Object System.Windows.Forms.ListViewItem($(if ($r.Alias) { $r.Alias } else { '—' }))
                [void]$it.SubItems.Add($r.Kind)
                [void]$it.SubItems.Add($r.Host)
                if ($r.LastStatus -eq 'PAUSED') {
                    $it.Tag = 'PAUSED'
                    [void]$it.SubItems.Add((T 'livePaused'))
                } elseif ($r.Uptime -ge 0) {
                    $sumU += $r.Uptime; $cntU++
                    $it.Tag = if ($r.LastStatus -eq 'DOWN') { 'DOWN' } elseif ($r.Uptime -ge 99.0) { 'UP' } elseif ($r.Uptime -ge 95.0) { 'WAIT' } else { 'DOWN' }
                    [void]$it.SubItems.Add(('{0:F2}%' -f $r.Uptime))
                } else {
                    $it.Tag = if ($r.LastStatus -eq 'DOWN') { 'DOWN' } else { 'WAIT' }
                    [void]$it.SubItems.Add('—')
                }
                $totOut += $r.Outages
                [void]$it.SubItems.Add($r.Outages.ToString())
                [void]$it.SubItems.Add($(if ($r.AvgMs -ge 0) { "$($r.AvgMs) ms" } else { '—' }))
                [void]$it.SubItems.Add($r.Total.ToString())
                [void]$ctx.lv.Items.Add($it)
            }
            $ctx.lv.StretchLastColumn()
            if ($ctx.rows.Count -eq 0) {
                $ctx.lblSum.Text = T 'statsEmpty'
            } else {
                $avgAll = if ($cntU -gt 0) { [math]::Round($sumU / $cntU, 2) } else { 100.0 }
                $ctx.lblSum.Text = T 'statsSummary' $ctx.rows.Count ('{0:F2}%' -f $avgAll) $totOut
            }
        } finally {
            $ctx.lv.EndUpdate()
        }
        if ($savedTop -gt 0 -and $ctx.lv.Items.Count -gt 0) {
            try { $ctx.lv.TopItem = $ctx.lv.Items[[Math]::Min($savedTop, $ctx.lv.Items.Count - 1)] } catch {}
        }
    }.GetNewClosure()

    $btnRef.Add_Click({
        $curRows = @(Read-UptimeStats)
        if ($curRows.Count -gt 0 -or $App.SvcState -eq 'Running') {
            & $load
            return
        }
        $tgs = Get-TargetEntries
        if ($tgs.Count -eq 0) { & $load; return }
        $ctx.btnRef.Enabled = $false
        $ctx.lblSum.Text = T 'statusChecking' $tgs.Count
        $cbRef = [Action[PMUI.PingCheckResult[]]]({
            param($res)
            $ctx.btnRef.Enabled = $true
            Update-UptimeStatsFromGui $res
            foreach ($r in @($res)) {
                $k = $r.Host.ToLowerInvariant()
                $App.TargetStatus[$k] = if ($r.Paused) { 'PAUSED' } elseif ($r.Success) { 'UP' } else { 'DOWN' }
            }
            Update-TargetStatusDots
            & $load
        }.GetNewClosure())
        [PMUI.NetHelper]::PingBatchAsync($ctx.d, $tgs, 1500, $cbRef)
    }.GetNewClosure())
    $btnReset.Add_Click({
        if (Show-Confirm (T 'capConfirm') (T 'msgResetStatsConfirm') $ctx.d) {
            try {
                if (Test-Path -LiteralPath $StatsFile) { Remove-Item -LiteralPath $StatsFile -Force }
                & $load
                Show-Msg (T 'capSuccess') (T 'msgStatsCleared') 4 $ctx.d
            } catch {
                Show-Msg (T 'capError') $_.Exception.Message 2 $ctx.d
            }
        }
    }.GetNewClosure())

    $btnExpCsv.Add_Click({
        if ($ctx.rows.Count -eq 0) { Show-Msg (T 'capInfo') (T 'statsEmpty') 0 $ctx.d; return }
        $sfd = New-Object System.Windows.Forms.SaveFileDialog
        $sfd.Filter = 'CSV (*.csv)|*.csv|TXT (*.txt)|*.txt'
        $sfd.FileName = ('NetPulse_Uptime_{0:yyyyMMdd}' -f (Get-Date))
        if ($sfd.ShowDialog($ctx.d) -eq 'OK') {
            try {
                $ext = [IO.Path]::GetExtension($sfd.FileName).ToLowerInvariant()
                $sb = New-Object System.Text.StringBuilder
                if ($ext -eq '.txt') {
                    [void]$sb.AppendLine("$AppName $AppVerText - $(T 'statsTitle') ($(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))")
                    [void]$sb.AppendLine($ctx.lblSum.Text)
                    [void]$sb.AppendLine(('-' * 108))
                    [void]$sb.AppendLine(('{0,-8} {1,-6} {2,-32} {3,-26} {4,10} {5,7} {6,8} {7,7}' -f 'STATUS', 'METHOD', 'TARGET', 'ALIAS', 'UPTIME', 'OUTAGE', 'AVG MS', 'CHECKS'))
                    [void]$sb.AppendLine(('-' * 108))
                    foreach ($r in $ctx.rows) {
                        $al = if ($r.Alias) { $r.Alias } else { '—' }
                        $up = if ($r.LastStatus -eq 'PAUSED') { T 'livePaused' } elseif ($r.Uptime -ge 0) { '{0:F2}%' -f $r.Uptime } else { '—' }
                        $ms = if ($r.AvgMs -ge 0) { "$($r.AvgMs) ms" } else { '—' }
                        [void]$sb.AppendLine(('{0,-8} {1,-6} {2,-32} {3,-26} {4,10} {5,7} {6,8} {7,7}' -f $r.LastStatus, $r.Kind, $r.Host, $al, $up, $r.Outages, $ms, $r.Total))
                    }
                    [IO.File]::WriteAllText($sfd.FileName, $sb.ToString(), (New-Object System.Text.UTF8Encoding $false))
                } else {
                    [void]$sb.AppendLine('Alias,Method,Target,UptimePct,Outages,AvgMs,TotalChecks,Status')
                    foreach ($r in $ctx.rows) {
                        $al = '"' + ($r.Alias -replace '"', '""') + '"'
                        $up = if ($r.Uptime -ge 0) { '{0:F2}' -f $r.Uptime } else { '' }
                        $ms = if ($r.AvgMs -ge 0) { $r.AvgMs.ToString() } else { '' }
                        [void]$sb.AppendLine("$al,$($r.Kind),`"$($r.Host)`",$up,$($r.Outages),$ms,$($r.Total),$($r.LastStatus)")
                    }
                    [IO.File]::WriteAllText($sfd.FileName, $sb.ToString(), (New-Object System.Text.UTF8Encoding $true))
                }
                Show-Msg (T 'capSuccess') (T 'msgExportDone' $ctx.rows.Count $sfd.FileName) 4 $ctx.d
            } catch {
                Show-Msg (T 'capError') $_.Exception.Message 2 $ctx.d
            }
        }
        $sfd.Dispose()
    }.GetNewClosure())

    $btnSend.Add_Click({
        $server = $fldSmtpServer.Text.Trim(); $portRaw = $fldSmtpPort.Text.Trim()
        $sender = $fldSender.Text.Trim(); $user = $fldSmtpUser.Text.Trim(); $pass = $fldSmtpPass.Text.Trim()
        $rcpts  = @($fldRecipients.Text -split '\r?\n|;' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        $port = 0
        if (-not $server -or -not [int]::TryParse($portRaw, [ref]$port) -or -not $sender -or -not $user -or $rcpts.Count -eq 0) {
            Show-Msg (T 'capWarning') (T 'msgInvalidSmtp') 1 $ctx.d; return
        }
        $sb = New-Object System.Text.StringBuilder
        $sumU = 0.0; $cntU = 0
        $srcRows = if ($ctx.rows.Count -gt 0) { $ctx.rows } else {
            @(Get-TargetEntries | ForEach-Object { [pscustomobject]@{ Host=$_.Host; Kind=$_.Kind; Alias=$_.Alias; Uptime=-1.0; Outages=0; AvgMs=-1; Total=0; LastStatus=$(if($_.Paused){'PAUSED'}else{'UNKNOWN'}) } })
        }
        $rm = [PMUI.NetHelper]::LoadReportStrings($App.Lang, $ScriptDir)
        $gDown = New-Object System.Collections.ArrayList
        $gUp   = New-Object System.Collections.ArrayList
        $gPau  = New-Object System.Collections.ArrayList
        $gUnk  = New-Object System.Collections.ArrayList
        foreach ($r in $srcRows) {
            if ($r.LastStatus -eq 'PAUSED') { [void]$gPau.Add($r) }
            elseif ($r.LastStatus -eq 'DOWN') { [void]$gDown.Add($r) }
            elseif ($r.LastStatus -eq 'UP' -or $r.Uptime -ge 0) { [void]$gUp.Add($r) }
            else { [void]$gUnk.Add($r) }
        }
        $pausedLbl = if ($rm.ContainsKey('sumPaused')) { $rm['sumPaused'] } else { T 'livePaused' }
        $groups = @(
            @{ List=$gDown; Key='grpDown';    Bg='#fef2f2'; Fg='#991b1b'; Icon='&#9679;' },
            @{ List=$gUp;   Key='grpUp';      Bg='#f0fdf4'; Fg='#166534'; Icon='&#9679;' },
            @{ List=$gPau;  Key='grpPaused';  Bg='#f1f5f9'; Fg='#475569'; Icon='&#10074;&#10074;' },
            @{ List=$gUnk;  Key='grpUnknown'; Bg='#f8fafc'; Fg='#475569'; Icon='&#9675;' }
        )
        foreach ($g in $groups) {
            if ($g.List.Count -eq 0) { continue }
            $hdrFmt = if ($rm.ContainsKey($g.Key)) { $rm[$g.Key] } else { '{0}' }
            $hdrTxt = [string]::Format($hdrFmt, $g.List.Count)
            [void]$sb.AppendFormat("<tr style='background:{0};border-top:2px solid #e2e8f0;border-bottom:1px solid #e2e8f0;'><td colspan='5' style='padding:7px 10px;font-weight:700;font-size:12px;color:{1};'>{2} {3}</td></tr>",
                $g.Bg, $g.Fg, $g.Icon, [System.Net.WebUtility]::HtmlEncode($hdrTxt))
            foreach ($r in $g.List) {
                $disp = if ($r.Alias) { "$($r.Alias) ($($r.Host))" } else { $r.Host }
                $isP = ($r.LastStatus -eq 'PAUSED')
                if ($r.Uptime -ge 0 -and -not $isP) { $sumU += $r.Uptime; $cntU++ }
                $pctTxt = if ($isP) { $pausedLbl } elseif ($r.Uptime -ge 0) { '{0:F2}%' -f $r.Uptime } else { '—' }
                $pCol = if ($isP -or $r.Uptime -lt 0) { '#64748b' } elseif ($r.Uptime -ge 99.0) { '#16a34a' } elseif ($r.Uptime -ge 95.0) { '#d97706' } else { '#dc2626' }
                $nCol = if ($isP) { '#64748b' } else { '#1e293b' }
                $msTxt = if ($r.AvgMs -ge 0) { "$($r.AvgMs) ms" } else { '—' }
                [void]$sb.AppendFormat("<tr style='border-bottom:1px solid #e2e8f0;'><td style='padding:8px 10px;color:{6};'><b>{0}</b></td><td style='padding:8px 10px;color:#64748b;'>{1}</td><td style='padding:8px 10px;font-weight:600;color:{2};'>{3}</td><td style='padding:8px 10px;'>{4}</td><td style='padding:8px 10px;'>{5}</td></tr>",
                    [System.Net.WebUtility]::HtmlEncode($disp), [System.Net.WebUtility]::HtmlEncode($r.Kind), $pCol, [System.Net.WebUtility]::HtmlEncode($pctTxt), $r.Outages, [System.Net.WebUtility]::HtmlEncode($msTxt), $nCol)
            }
        }
        $avg = if ($cntU -gt 0) { $sumU / $cntU } else { 100.0 }
        $ctx.btnSend.Enabled = $false
        $cb = [Action[string]]({
            param($err)
            $ctx.btnSend.Enabled = $true
            if ($err) { Show-Msg (T 'capError') (T 'msgTestMailFail' $err) 2 $ctx.d }
            else { Show-Msg (T 'capSuccess') (T 'msgSummarySent') 4 $ctx.d }
        }.GetNewClosure())
        [PMUI.NetHelper]::SendSummaryMailAsync($ctx.d, $server, $port, $user, $pass, $sender, [string[]]$rcpts, $sb.ToString(), $avg, $srcRows.Count, $App.Lang, $ScriptDir, $cb)
    }.GetNewClosure())

    $btnClose.Add_Click({ $ctx.d.Close() }.GetNewClosure())
    $d.Add_KeyDown({ param($o, $e) if ($e.KeyCode -eq 'Escape') { $ctx.d.Close() } }.GetNewClosure())
    & $load
    [void]$d.ShowDialog($Form)
    $d.Dispose()
}

function Show-AddTarget($EditEntries = $null) {
    $editList = @($EditEntries | Where-Object { $_ })
    $isEdit = ($editList.Count -gt 0)
    $primaryEntry = if ($isEdit) { $editList[0] } else { $null }
    $dlgTitle = if ($isEdit) { T 'editTargetTitle' } else { T 'addTargetTitle' }
    $dlgSub   = if ($isEdit) { T 'editTargetSub' } else { T 'addTargetSub' }
    $d = New-Dialog $dlgTitle $dlgSub 580 512
    $card = New-Ctl 'Card' $d 20 80 540 362

    $capMode = New-Caption $card 18 14 504; $capMode.Text = T 'addTargetMethod'
    $segMode = New-Ctl 'Segmented' $card 18 34 504 34
    $segMode.SetOptions([string[]]@((T 'addModeAuto'), (T 'addModeCustom')))

    # Auto mode explanation
    $lblAutoDesc = New-Text $card 18 82 504 96 ([PMUI.Theme]::Small) ([PMUI.Theme]::SubText)
    $lblAutoDesc.Text = T 'addAutoDesc'

    # Custom / Multi-select toggles (can pick 1, 2, 3, or all 4 at once!)
    $tgPing = New-Ctl 'Toggle' $card 18 82 175 26; $tgPing.Text = 'ICMP Ping'; $tgPing.Checked = $true
    $tgDns  = New-Ctl 'Toggle' $card 210 82 280 26; $tgDns.Text = T 'addOptDns'; $tgDns.Checked = $false
    $ToolTip.SetToolTip($tgDns, (T 'tipOptDns'))

    $tgTcp  = New-Ctl 'Toggle' $card 18 118 130 26; $tgTcp.Text = 'TCP Port'; $tgTcp.Checked = $true
    $fldP   = New-Ctl 'Field' $card 152 116 84 30; $fldP.Text = '3389'
    $drpP   = New-Ctl 'DropField' $card 244 116 164 30
    $btnProbePorts = New-Ctl 'FlatButton' $card 416 116 106 30
    $btnProbePorts.Text = T 'btnPortProbe'
    $ToolTip.SetToolTip($btnProbePorts, (T 'tipPortProbe'))
    $basePresets = @('3389 · RDP', '445 · SMB', '22 · SSH', '1433 · SQL', '3306 · MySQL', '5432 · PgSQL', '554 · RTSP', '80 · HTTP', '443 · HTTPS', '587 · SMTP', '8080 · HTTP-Alt', '9100 · Printer')
    $baseNums    = @('3389', '445', '22', '1433', '3306', '5432', '554', '80', '443', '587', '8080', '9100')
    $portPresets = @($basePresets)
    $portNums    = @($baseNums)
    $drpP.SetItems([string[]]$portPresets, 0)

    $tgHttp    = New-Ctl 'Toggle' $card 18 156 134 26; $tgHttp.Text = 'HTTP / HTTPS'; $tgHttp.Checked = $false
    $segScheme = New-Ctl 'Segmented' $card 156 154 164 30
    $segScheme.SetOptions([string[]]@('HTTPS', 'HTTP'))

    # Target address + Alias
    $capA  = New-Caption $card 18 196 272; $capA.Text = T 'addTargetHost'
    $fldA  = New-Ctl 'Field' $card 18 216 272 34
    $capAl = New-Caption $card 300 196 222; $capAl.Text = T 'addTargetAlias'
    $fldAl = New-Ctl 'Field' $card 300 216 222 34

    # Pre-populate when editing an existing target (and all its active sibling methods)
    if ($isEdit) {
        $fldA.Text  = if ($editList.Count -eq 1 -and ($primaryEntry.Kind -eq 'HTTP' -or $primaryEntry.Kind -eq 'HTTPS')) { $primaryEntry.Host } else { Get-BareHost $primaryEntry }
        $fldAl.Text = Strip-MethodSuffix $primaryEntry.Alias
        if ($editList.Count -eq 1 -and $primaryEntry.Kind -eq 'AUTO') {
            $segMode.SelectedIndex = 0
        } else {
            $segMode.SelectedIndex = 1
            $tgPing.Checked = $false; $tgTcp.Checked = $false; $tgHttp.Checked = $false; $tgDns.Checked = $false
            foreach ($ee in $editList) {
                if ($ee.Kind -eq 'PING')  { $tgPing.Checked = $true }
                if ($ee.Kind -eq 'DNS')   { $tgDns.Checked  = $true }
                if ($ee.Kind -eq 'HTTPS') { $tgHttp.Checked = $true; $segScheme.SelectedIndex = 0 }
                if ($ee.Kind -eq 'HTTP')  { $tgHttp.Checked = $true; $segScheme.SelectedIndex = 1 }
                if ($ee.Kind -eq 'TCP') {
                    $tgTcp.Checked = $true
                    if ($ee.Port -gt 0) {
                        $fldP.Text = $ee.Port.ToString()
                        $pIdx = [Array]::IndexOf($portNums, $ee.Port.ToString())
                        if ($pIdx -ge 0) { $drpP.SelectedIndex = $pIdx }
                    }
                }
            }
        }
    }

    # Live multi-line preview
    $capPrev = New-Caption $card 18 258 504; $capPrev.Text = T 'addTargetPreview'
    $fldPrev = New-Ctl 'Field' $card 18 278 504 70
    $fldPrev.Multiline = $true
    $fldPrev.ReadOnly = $true
    $fldPrev.Box.Font = [PMUI.Theme]::Mono

    $btnCancel = New-Ctl 'FlatButton' $d 296 456 124 38; $btnCancel.Text = T 'btnCancel'
    $btnOk     = New-Ctl 'FlatButton' $d 430 456 130 38; $btnOk.Text = $(if ($isEdit) { T 'btnApply' } else { T 'addTargetBtn' }); $btnOk.Primary = $true

    $probeTimer = New-Object System.Windows.Forms.Timer
    $probeTimer.Interval = 60

    $ctx = @{
        d = $d; segMode = $segMode; lblAutoDesc = $lblAutoDesc
        tgPing = $tgPing; tgTcp = $tgTcp; tgHttp = $tgHttp; tgDns = $tgDns
        fldP = $fldP; drpP = $drpP; btnProbe = $btnProbePorts; segScheme = $segScheme
        fldA = $fldA; fldAl = $fldAl; fldPrev = $fldPrev
        basePresets = $basePresets; baseNums = $baseNums
        portNums = $portNums; probeSess = $null; probeTimer = $probeTimer; result = $null
    }

    $buildLines = {
        $rawAddr = $ctx.fldA.Text.Trim()
        if (-not $rawAddr) { return @() }
        # Clean host portion (strip scheme/path when constructing non-HTTP probes)
        $bareHost = $rawAddr -replace '^(auto|ping|tcp|dns|https?)://', ''
        $hostOnly = ($bareHost -split '/')[0].Trim()
        $al = Strip-MethodSuffix ($ctx.fldAl.Text.Trim().Replace(';', ','))

        if ($ctx.segMode.SelectedIndex -eq 0) {
            $spec = "auto://$hostOnly"
            return @(if ($al) { "$spec - $al" } else { $spec })
        }

        $selected = New-Object System.Collections.Generic.List[object]
        if ($ctx.tgPing.Checked) {
            $h = $hostOnly -replace ':\d+$', ''
            $selected.Add(@{ Spec = $h; Tag = 'Ping' })
        }
        if ($ctx.tgTcp.Checked) {
            $h = $hostOnly -replace ':\d+$', ''
            $rawPorts = @($ctx.fldP.Text -split '[,;\s]+' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
            if ($rawPorts.Count -eq 0) {
                $selected.Add(@{ Spec = $h; Tag = 'TCP' })
            } else {
                foreach ($pt in $rawPorts) {
                    $selected.Add(@{ Spec = "${h}:${pt}"; Tag = "TCP:$pt" })
                }
            }
        }
        if ($ctx.tgHttp.Checked) {
            $sch = if ($ctx.segScheme.SelectedIndex -eq 1) { 'http' } else { 'https' }
            $spec = if ($rawAddr -match '^https?://') { $rawAddr } else { "${sch}://${bareHost}" }
            $selected.Add(@{ Spec = $spec; Tag = $sch.ToUpperInvariant() })
        }
        if ($ctx.tgDns.Checked) {
            $h = $hostOnly -replace ':\d+$', ''
            $selected.Add(@{ Spec = "dns://$h"; Tag = 'DNS' })
        }

        $out = New-Object System.Collections.Generic.List[string]
        $multi = ($selected.Count -gt 1)
        foreach ($item in $selected) {
            if ($al) {
                $lbl = if ($multi) { "$al ($($item.Tag))" } else { $al }
                $out.Add("$($item.Spec) - $lbl")
            } else {
                $out.Add($item.Spec)
            }
        }
        return @($out)
    }.GetNewClosure()

    $refreshUi = {
        $isAuto = ($ctx.segMode.SelectedIndex -eq 0)
        $ctx.lblAutoDesc.Visible = $isAuto
        $ctx.tgPing.Visible      = (-not $isAuto)
        $ctx.tgTcp.Visible       = (-not $isAuto)
        $ctx.tgHttp.Visible      = (-not $isAuto)
        $ctx.tgDns.Visible       = (-not $isAuto)
        $ctx.fldP.Visible        = (-not $isAuto)
        $ctx.drpP.Visible        = (-not $isAuto)
        $ctx.btnProbe.Visible    = (-not $isAuto)
        $ctx.segScheme.Visible   = (-not $isAuto)

        $ctx.fldP.Enabled      = $ctx.tgTcp.Checked
        $ctx.drpP.Enabled      = $ctx.tgTcp.Checked
        $ctx.segScheme.Enabled = $ctx.tgHttp.Checked

        $lines = & $buildLines
        if ($lines.Count -gt 0) {
            $ctx.fldPrev.Box.ForeColor = [PMUI.Theme]::Text
            $ctx.fldPrev.Text = ($lines -join "`r`n")
        } else {
            # Show dynamic syntax example matching the currently selected mode/toggles
            $ctx.fldPrev.Box.ForeColor = [PMUI.Theme]::Dim
            $exHost = '192.168.1.10'
            $exName = T 'addExampleAlias'
            if ($isAuto) {
                $ctx.fldPrev.Text = (T 'addExamplePrefix') + "`r`nauto://$exHost - $exName"
            } else {
                $exSel = New-Object System.Collections.Generic.List[object]
                if ($ctx.tgPing.Checked) { $exSel.Add(@{ Spec = $exHost; Tag = 'Ping' }) }
                if ($ctx.tgTcp.Checked) {
                    $pt = $ctx.fldP.Text.Trim(); if (-not $pt) { $pt = '3389' }
                    $exSel.Add(@{ Spec = "${exHost}:${pt}"; Tag = "TCP:$pt" })
                }
                if ($ctx.tgHttp.Checked) {
                    $sch = if ($ctx.segScheme.SelectedIndex -eq 1) { 'http' } else { 'https' }
                    $exDom = if ($App.Lang -eq 'tr') { 'ornek.edu.tr' } else { 'example.edu' }
                    $exSel.Add(@{ Spec = "${sch}://${exDom}"; Tag = $sch.ToUpperInvariant() })
                }
                if ($ctx.tgDns.Checked) { $exSel.Add(@{ Spec = "dns://$exHost"; Tag = 'DNS' }) }
                if ($exSel.Count -eq 0) {
                    $ctx.fldPrev.Text = T 'msgSelectMethod'
                } else {
                    $exLines = New-Object System.Collections.Generic.List[string]
                    $exLines.Add((T 'addExamplePrefix'))
                    $m = ($exSel.Count -gt 1)
                    foreach ($it in $exSel) {
                        $lbl = if ($m) { "$exName ($($it.Tag))" } else { $exName }
                        $exLines.Add("$($it.Spec) - $lbl")
                    }
                    $ctx.fldPrev.Text = ($exLines -join "`r`n")
                }
            }
        }
    }.GetNewClosure()

    $probeTimer.Add_Tick({
        $ps = $ctx.probeSess
        if (-not $ps) { $ctx.probeTimer.Stop(); return }
        if (-not $ps.IsFinished) { return }
        $ctx.probeTimer.Stop()
        $ctx.probeSess = $null
        $ctx.btnProbe.Enabled = $true
        if ($ps.Error -eq 'DNS') {
            $ctx.btnProbe.Text = T 'btnPortProbe'
            Show-Msg (T 'capWarning') (T 'msgPortProbeDnsFail') 1 $ctx.d
            return
        }
        $openList   = New-Object System.Collections.Generic.List[object]
        $closedList = New-Object System.Collections.Generic.List[object]
        $resMap = @{}
        foreach ($r in $ps.Results) { $resMap[$r.Port.ToString()] = $r }
        for ($i = 0; $i -lt $ctx.baseNums.Count; $i++) {
            $pStr = $ctx.baseNums[$i]
            $lbl  = $ctx.basePresets[$i]
            $r = $resMap[$pStr]
            if ($r -and $r.Open) {
                $openList.Add(@{ Label = ("✓ {0} ({1} ms)" -f $lbl, $r.Ms); Val = $pStr })
            } else {
                $closedList.Add(@{ Label = $lbl; Val = $pStr })
            }
        }
        $newLabels = New-Object System.Collections.Generic.List[string]
        $newVals   = New-Object System.Collections.Generic.List[string]
        foreach ($o in $openList) { $newLabels.Add($o.Label); $newVals.Add($o.Val) }
        if ($openList.Count -ge 2) {
            $allCsv = ($openList | ForEach-Object { $_.Val }) -join ','
            $newLabels.Add((T 'optAllOpenPorts' $allCsv))
            $newVals.Add($allCsv)
        }
        foreach ($c in $closedList) { $newLabels.Add($c.Label); $newVals.Add($c.Val) }

        $ctx.portNums = @($newVals)
        $ctx.drpP.SetItems([string[]]@($newLabels), 0)

        if ($openList.Count -gt 0) {
            $ctx.tgTcp.Checked = $true
            $ctx.fldP.Text = $openList[0].Val
            $ctx.btnProbe.Text = T 'btnPortProbeFound' $openList.Count
            & $refreshUi
            $ctx.drpP.OpenMenu()
        } else {
            $ctx.btnProbe.Text = T 'btnPortProbe'
            Show-Msg (T 'capInfo') (T 'msgPortProbeNone') 0 $ctx.d
        }
    }.GetNewClosure())

    $btnProbePorts.Add_Click({
        $rawAddr = $ctx.fldA.Text.Trim()
        if (-not $rawAddr) {
            Show-Msg (T 'capWarning') (T 'msgPortProbeNeedHost') 1 $ctx.d
            $ctx.fldA.Box.Focus()
            return
        }
        $bare = ($rawAddr -replace '^(auto|ping|tcp|dns|https?)://', '' -split '/')[0].Trim() -replace ':\d+$', ''
        if (-not $bare) {
            Show-Msg (T 'capWarning') (T 'msgPortProbeNeedHost') 1 $ctx.d
            return
        }
        $ctx.btnProbe.Enabled = $false
        $ctx.btnProbe.Text = T 'btnPortProbeBusy'
        $intPorts = [int[]]@($ctx.baseNums | ForEach-Object { [int]$_ })
        $ctx.probeSess = [PMUI.NetHelper]::StartPortProbe($bare, $intPorts, 450)
        $ctx.probeTimer.Start()
    }.GetNewClosure())

    $segMode.Add_Changed($refreshUi)
    $tgPing.Add_CheckedChanged($refreshUi)
    $tgTcp.Add_CheckedChanged($refreshUi)
    $tgHttp.Add_CheckedChanged($refreshUi)
    $tgDns.Add_CheckedChanged($refreshUi)
    $segScheme.Add_Changed($refreshUi)
    $drpP.Add_Changed({
        $i = $ctx.drpP.SelectedIndex
        if ($i -ge 0 -and $i -lt $ctx.portNums.Count) { $ctx.fldP.Text = $ctx.portNums[$i] }
        & $refreshUi
    }.GetNewClosure())
    $fldA.Box.Add_TextChanged({
        if ($ctx.btnProbe.Enabled -and $ctx.btnProbe.Text -ne (T 'btnPortProbe')) {
            $ctx.btnProbe.Text = T 'btnPortProbe'
            $ctx.portNums = @($ctx.baseNums)
            $ctx.drpP.SetItems([string[]]$ctx.basePresets, 0)
        }
        & $refreshUi
    }.GetNewClosure())
    $fldP.Box.Add_TextChanged($refreshUi)
    $fldAl.Box.Add_TextChanged($refreshUi)

    $btnCancel.Add_Click({ $ctx.d.Close() }.GetNewClosure())
    $btnOk.Add_Click({
        $addr = $ctx.fldA.Text.Trim()
        if (-not $addr) { Show-Msg (T 'capWarning') (T 'msgInvalidTarget') 1 $ctx.d; return }
        if ($ctx.segMode.SelectedIndex -eq 1) {
            if (-not ($ctx.tgPing.Checked -or $ctx.tgTcp.Checked -or $ctx.tgHttp.Checked -or $ctx.tgDns.Checked)) {
                Show-Msg (T 'capWarning') (T 'msgSelectMethod') 1 $ctx.d; return
            }
            if ($ctx.tgTcp.Checked) {
                $pTokens = @($ctx.fldP.Text -split '[,;\s]+' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
                if ($pTokens.Count -eq 0) {
                    Show-Msg (T 'capWarning') (T 'msgInvalidPort') 1 $ctx.d; return
                }
                foreach ($pt in $pTokens) {
                    $p = 0
                    if (-not [int]::TryParse($pt, [ref]$p) -or $p -lt 1 -or $p -gt 65535) {
                        Show-Msg (T 'capWarning') (T 'msgInvalidPort') 1 $ctx.d; return
                    }
                }
            }
        }
        $lines = & $buildLines
        if ($lines.Count -gt 0) {
            $ctx.result = ($lines -join "`r`n")
            $ctx.d.Close()
        }
    }.GetNewClosure())
    $d.Add_FormClosing({ $ctx.probeTimer.Stop(); $ctx.probeSess = $null }.GetNewClosure())
    $d.Add_KeyDown({ param($o, $e) if ($e.KeyCode -eq 'Escape') { $ctx.d.Close() } }.GetNewClosure())
    $d.Add_Shown({ $ctx.fldA.Box.Focus() }.GetNewClosure())

    & $refreshUi
    [void]$d.ShowDialog($Form)
    $probeTimer.Dispose()
    $res = $ctx.result
    $d.Dispose()
    return $res
}

function Show-BulkEditTargets($SelectedEntries) {
    $cnt = @($SelectedEntries).Count
    $d = New-Dialog (T 'bulkEditTitle' $cnt) (T 'bulkEditSub') 580 468
    $card = New-Ctl 'Card' $d 20 80 540 318

    $capMode = New-Caption $card 18 14 504; $capMode.Text = T 'addTargetMethod'
    $segMode = New-Ctl 'Segmented' $card 18 34 504 34
    $segMode.SetOptions([string[]]@((T 'addModeAuto'), (T 'addModeCustom')))
    $segMode.SelectedIndex = 1

    $lblAutoDesc = New-Text $card 18 82 504 96 ([PMUI.Theme]::Small) ([PMUI.Theme]::SubText)
    $lblAutoDesc.Text = T 'addAutoDesc'

    $tgPing = New-Ctl 'Toggle' $card 18 82 175 26; $tgPing.Text = 'ICMP Ping'; $tgPing.Checked = $false
    $tgDns  = New-Ctl 'Toggle' $card 210 82 280 26; $tgDns.Text = T 'addOptDns'; $tgDns.Checked = $true

    $tgTcp  = New-Ctl 'Toggle' $card 18 118 134 26; $tgTcp.Text = 'TCP Port'; $tgTcp.Checked = $false
    $fldP   = New-Ctl 'Field' $card 156 116 74 30; $fldP.Text = '3389'
    $drpP   = New-Ctl 'DropField' $card 238 116 164 30
    $portPresets = @('3389 · RDP', '445 · SMB', '22 · SSH', '1433 · SQL', '3306 · MySQL', '5432 · PgSQL', '554 · RTSP', '80 · HTTP', '443 · HTTPS', '587 · SMTP', '8080 · HTTP-Alt', '9100 · Printer')
    $portNums    = @('3389', '445', '22', '1433', '3306', '5432', '554', '80', '443', '587', '8080', '9100')
    $drpP.SetItems([string[]]$portPresets, 0)

    $tgHttp    = New-Ctl 'Toggle' $card 18 156 134 26; $tgHttp.Text = 'HTTP / HTTPS'; $tgHttp.Checked = $false
    $segScheme = New-Ctl 'Segmented' $card 156 154 164 30
    $segScheme.SetOptions([string[]]@('HTTPS', 'HTTP'))

    $capAct = New-Caption $card 18 196 504; $capAct.Text = T 'bulkActionLabel'
    $segAct = New-Ctl 'Segmented' $card 18 216 504 34
    $segAct.SetOptions([string[]]@((T 'bulkActionReplace'), (T 'bulkActionAdd')))

    $lblHint = New-Text $card 18 258 504 44 ([PMUI.Theme]::Small) ([PMUI.Theme]::Dim)
    $lblHint.Text = T 'bulkActionHint'

    $btnCancel = New-Ctl 'FlatButton' $d 296 412 124 38; $btnCancel.Text = T 'btnCancel'
    $btnOk     = New-Ctl 'FlatButton' $d 430 412 130 38; $btnOk.Text = T 'btnApply'; $btnOk.Primary = $true

    $ctx = @{
        d = $d; segMode = $segMode; lblAutoDesc = $lblAutoDesc
        tgPing = $tgPing; tgTcp = $tgTcp; tgHttp = $tgHttp; tgDns = $tgDns
        fldP = $fldP; drpP = $drpP; segScheme = $segScheme; segAct = $segAct
        portNums = $portNums; result = $null
    }

    $refreshUi = {
        $isAuto = ($ctx.segMode.SelectedIndex -eq 0)
        $ctx.lblAutoDesc.Visible = $isAuto
        $ctx.tgPing.Visible      = (-not $isAuto)
        $ctx.tgTcp.Visible       = (-not $isAuto)
        $ctx.tgHttp.Visible      = (-not $isAuto)
        $ctx.tgDns.Visible       = (-not $isAuto)
        $ctx.fldP.Visible        = (-not $isAuto)
        $ctx.drpP.Visible        = (-not $isAuto)
        $ctx.segScheme.Visible   = (-not $isAuto)
        $ctx.fldP.Enabled        = $ctx.tgTcp.Checked
        $ctx.drpP.Enabled        = $ctx.tgTcp.Checked
        $ctx.segScheme.Enabled   = $ctx.tgHttp.Checked
    }.GetNewClosure()

    $segMode.Add_Changed($refreshUi)
    $tgTcp.Add_CheckedChanged($refreshUi)
    $tgHttp.Add_CheckedChanged($refreshUi)
    $drpP.Add_Changed({
        $i = $ctx.drpP.SelectedIndex
        if ($i -ge 0 -and $i -lt $ctx.portNums.Count) { $ctx.fldP.Text = $ctx.portNums[$i] }
    }.GetNewClosure())
    $btnCancel.Add_Click({ $ctx.d.Close() }.GetNewClosure())
    $btnOk.Add_Click({
        $isAuto = ($ctx.segMode.SelectedIndex -eq 0)
        if (-not $isAuto) {
            if (-not ($ctx.tgPing.Checked -or $ctx.tgTcp.Checked -or $ctx.tgHttp.Checked -or $ctx.tgDns.Checked)) {
                Show-Msg (T 'capWarning') (T 'msgSelectMethod') 1 $ctx.d; return
            }
            if ($ctx.tgTcp.Checked) {
                $p = 0
                if (-not [int]::TryParse($ctx.fldP.Text.Trim(), [ref]$p) -or $p -lt 1 -or $p -gt 65535) {
                    Show-Msg (T 'capWarning') (T 'msgInvalidPort') 1 $ctx.d; return
                }
            }
        }
        $ctx.result = @{
            IsAuto  = $isAuto
            Ping    = $ctx.tgPing.Checked
            Tcp     = $ctx.tgTcp.Checked
            Port    = $ctx.fldP.Text.Trim()
            Http    = $ctx.tgHttp.Checked
            Scheme  = if ($ctx.segScheme.SelectedIndex -eq 1) { 'http' } else { 'https' }
            Dns     = $ctx.tgDns.Checked
            Append  = ($ctx.segAct.SelectedIndex -eq 1)
        }
        $ctx.d.Close()
    }.GetNewClosure())
    $d.Add_KeyDown({ param($o, $e) if ($e.KeyCode -eq 'Escape') { $ctx.d.Close() } }.GetNewClosure())

    & $refreshUi
    [void]$d.ShowDialog($Form)
    $res = $ctx.result
    $d.Dispose()
    return $res
}

function Convert-EntryToSpecs([PMUI.TargetEntry]$Entry, $Opt) {
    $bare = ($Entry.ProbeHost -replace '^https?://', '' -split '/')[0] -replace ':\d+$', ''
    $al   = Strip-MethodSuffix $Entry.Alias
    if ($Opt.IsAuto) {
        $s = "auto://$bare"
        $ae = [PMUI.TargetEntry]::Parse($(if ($al) { "$s - $al" } else { $s }))
        if ($ae) { $ae.Paused = $Entry.Paused }
        return @($ae)
    }
    $sel = New-Object System.Collections.Generic.List[object]
    if ($Opt.Ping) { $sel.Add(@{ Spec = $bare; Tag = 'Ping' }) }
    if ($Opt.Tcp)  { $sel.Add(@{ Spec = "${bare}:$($Opt.Port)"; Tag = "TCP:$($Opt.Port)" }) }
    if ($Opt.Http) { $sel.Add(@{ Spec = "$($Opt.Scheme)://${bare}"; Tag = $Opt.Scheme.ToUpperInvariant() }) }
    if ($Opt.Dns)  { $sel.Add(@{ Spec = "dns://$bare"; Tag = 'DNS' }) }

    $out = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
    $multi = ($sel.Count -gt 1) -or $Opt.Append
    foreach ($it in $sel) {
        $lbl = if ($al) { if ($multi) { "$al ($($it.Tag))" } else { $al } } else { '' }
        $raw = if ($lbl) { "$($it.Spec) - $lbl" } else { $it.Spec }
        $pe = [PMUI.TargetEntry]::Parse($raw)
        if ($pe) { $pe.Paused = $Entry.Paused; $out.Add($pe) }
    }
    return @($out)
}

function Load-LogContent {
    if (-not (Test-Path -LiteralPath $LogFile)) {
        $LogBox.Text = ''
        $lblLogInfo.Text = T 'logNotFound'
        return
    }
    try {
        $content = Read-TextShared $LogFile
        $lines = @($content -split '\r?\n' | Where-Object { $_ -ne '' })
        if ($lines.Count -eq 0) {
            $LogBox.Text = ''
            $lblLogInfo.Text = T 'logEmpty'
        } else {
            $LogBox.Text = ($lines -join "`r`n")
            $LogBox.SelectionStart = $LogBox.TextLength
            $LogBox.ScrollToCaret()
            $lblLogInfo.Text = T 'logInfo' $lines.Count
        }
    } catch {
        $lblLogInfo.Text = $_.Exception.Message
    }
}

function Set-StyledHelpText($Box, [string]$Text) {
    if (-not $Box.IsHandleCreated) { $Box.CreateControl() }
    $Box.Clear()
    $lines = ($Text -replace "`r", '') -split "`n"
    $padIndent  = [PMUI.Theme]::Px(6)
    $rightPad   = [PMUI.Theme]::Px(8)
    $codeIndent = [PMUI.Theme]::Px(18)
    $bulIndent  = [PMUI.Theme]::Px(8)
    $bulHang    = [PMUI.Theme]::Px(14)
    $gapFont    = New-Object System.Drawing.Font 'Segoe UI', ([float](5.0 * [PMUI.Theme]::KF))

    $appendRich = {
        param([string]$segText, $baseFont, $boldFont, $baseColor)
        $parts = [regex]::Split($segText, '(\*\*[^*]+\*\*)')
        foreach ($p in $parts) {
            if (-not $p) { continue }
            if ($p.StartsWith('**') -and $p.EndsWith('**') -and $p.Length -gt 4) {
                $Box.SelectionFont  = $boldFont
                $Box.SelectionColor = [PMUI.Theme]::Text
                $Box.AppendText($p.Substring(2, $p.Length - 4))
            } else {
                $Box.SelectionFont  = $baseFont
                $Box.SelectionColor = $baseColor
                $Box.AppendText($p)
            }
        }
    }

    for ($idx = 0; $idx -lt $lines.Count; $idx++) {
        $raw = $lines[$idx]
        $trimmed = $raw.Trim()
        $Box.SelectionRightIndent = $rightPad
        if ($trimmed.Length -eq 0) {
            $Box.SelectionIndent = $padIndent
            $Box.SelectionHangingIndent = 0
            $Box.SelectionFont = $gapFont
            $Box.AppendText("`n")
            continue
        }

        if ($trimmed.StartsWith('## ')) {
            $Box.SelectionIndent = $padIndent
            $Box.SelectionHangingIndent = 0
            $Box.SelectionFont  = [PMUI.Theme]::Bold
            $Box.SelectionColor = [PMUI.Theme]::AccentHi
            $Box.AppendText($trimmed.Substring(3).Trim())
        } elseif ($raw.StartsWith('  ')) {
            $Box.SelectionIndent = $codeIndent
            $Box.SelectionHangingIndent = 0
            $Box.SelectionFont  = [PMUI.Theme]::Mono
            $Box.SelectionColor = [PMUI.Theme]::Accent2
            $Box.AppendText($trimmed)
        } elseif ($trimmed.StartsWith('• ') -or $trimmed.StartsWith('- ')) {
            $Box.SelectionIndent = $bulIndent
            $Box.SelectionHangingIndent = $bulHang
            $Box.SelectionFont  = [PMUI.Theme]::Bold
            $Box.SelectionColor = [PMUI.Theme]::Accent
            $Box.AppendText('•  ')
            & $appendRich ($trimmed.Substring(2).Trim()) ([PMUI.Theme]::Small) ([PMUI.Theme]::Bold) ([PMUI.Theme]::SubText)
        } else {
            $Box.SelectionIndent = $padIndent
            $Box.SelectionHangingIndent = 0
            & $appendRich $trimmed ([PMUI.Theme]::Small) ([PMUI.Theme]::Bold) ([PMUI.Theme]::SubText)
        }
        if ($idx -lt ($lines.Count - 1)) { $Box.AppendText("`n") }
    }
    $Box.Select(0, 0)
    $Box.ScrollToCaret()
    $gapFont.Dispose()
}

function Show-About {
    $d = New-Dialog (T 'aboutTitle') "$AppName  $AppVerText" 640 600
    $card = New-Ctl 'Card' $d 20 80 600 444

    $by = New-Text $card 18 16 380 24 ([PMUI.Theme]::Bold) ([PMUI.Theme]::Text)
    $by.Text = T 'aboutBy'

    # "Buy me a coffee" badge (same crisp style as WinBoot Studio)
    $bmc = New-Object System.Windows.Forms.PictureBox
    $bmc.BackColor = [System.Drawing.Color]::Transparent; $bmc.SizeMode = 'Zoom'
    $bmc.Cursor = [System.Windows.Forms.Cursors]::Hand; $bmc.Tag = 'https://buymeacoffee.com/abdullaherturk'
    $bw = 320; $bh = 64
    $img = New-Object System.Drawing.Bitmap $bw, $bh
    $g = [System.Drawing.Graphics]::FromImage($img)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $rr = 20; $gp.AddArc(0, 0, $rr, $rr, 180, 90); $gp.AddArc($bw - $rr - 1, 0, $rr, $rr, 270, 90)
    $gp.AddArc($bw - $rr - 1, $bh - $rr - 1, $rr, $rr, 0, 90); $gp.AddArc(0, $bh - $rr - 1, $rr, $rr, 90, 90); $gp.CloseFigure()
    $yb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 221, 0))
    $g.FillPath($yb, $gp)
    $ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(13, 12, 34))
    $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(13, 12, 34)), 4
    $g.FillPolygon($ink, [System.Drawing.PointF[]]@((New-Object System.Drawing.PointF 22, 24), (New-Object System.Drawing.PointF 50, 24), (New-Object System.Drawing.PointF 46, 50), (New-Object System.Drawing.PointF 26, 50)))
    $g.DrawArc($pen, 44, 28, 14, 14, 270, 180)
    $g.DrawBezier($pen, 30, 18, 27, 14, 33, 11, 30, 7); $g.DrawBezier($pen, 40, 18, 37, 14, 43, 11, 40, 7)
    $fnt = New-Object System.Drawing.Font 'Segoe UI Semibold', 22, ([System.Drawing.FontStyle]::Regular), ([System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat; $sf.LineAlignment = 'Center'
    $g.DrawString('Buy me a coffee', $fnt, $ink, (New-Object System.Drawing.RectangleF 70, 0, ($bw - 74), $bh), $sf)
    $g.Dispose(); $fnt.Dispose(); $pen.Dispose(); $ink.Dispose(); $yb.Dispose(); $gp.Dispose()
    $bmc.Image = $img
    $bmc.Add_Click({ param($o, $e) try { Start-Process ([string]$o.Tag) } catch {} })
    $ToolTip.SetToolTip($bmc, 'buymeacoffee.com/abdullaherturk')
    Place $bmc 422 10 160 32
    $card.Controls.Add($bmc)

    $links = @(
        @('erturk-dev.netlify.app', 'https://erturk-dev.netlify.app/'),
        @('github.com/abdullah-erturk', 'https://github.com/abdullah-erturk')
    )
    $y = 46
    foreach ($l in $links) {
        $ll = New-Object System.Windows.Forms.LinkLabel
        $ll.Text = $l[0]; $ll.Tag = $l[1]; $ll.AutoSize = $false; $ll.UseMnemonic = $false
        $ll.BackColor = [System.Drawing.Color]::Transparent; $ll.Font = [PMUI.Theme]::Body
        $ll.LinkColor = [PMUI.Theme]::AccentHi; $ll.ActiveLinkColor = [PMUI.Theme]::Accent2; $ll.VisitedLinkColor = [PMUI.Theme]::AccentHi
        $ll.LinkBehavior = 'HoverUnderline'
        $ll.Add_LinkClicked({ param($o, $e) try { Start-Process ([string]$o.Tag) } catch {} })
        Place $ll 18 $y 380 22
        $card.Controls.Add($ll)
        $y += 24
    }

    # Rounded framed panel around the styled guide box
    $helpY = $y + 12
    $helpH = 444 - $helpY - 16
    $helpFrame = New-Object System.Windows.Forms.Panel
    $helpFrame.BackColor = [System.Drawing.Color]::Transparent
    Place $helpFrame 18 $helpY 564 $helpH
    $helpFrame.Add_Paint({
        param($o, $e)
        $e.Graphics.SmoothingMode = 'AntiAlias'
        $r = New-Object System.Drawing.Rectangle 0, 0, ($o.Width - 1), ($o.Height - 1)
        $p = [PMUI.Theme]::Round($r, [PMUI.Theme]::Px(10))
        $b = New-Object System.Drawing.SolidBrush ([PMUI.Theme]::Field)
        $pen = New-Object System.Drawing.Pen ([PMUI.Theme]::FieldLine)
        $e.Graphics.FillPath($b, $p)
        $e.Graphics.DrawPath($pen, $p)
        $pen.Dispose(); $b.Dispose(); $p.Dispose()
    })
    $card.Controls.Add($helpFrame)

    $help = New-Object System.Windows.Forms.RichTextBox
    $help.ReadOnly = $true; $help.BorderStyle = 'None'; $help.DetectUrls = $false; $help.ScrollBars = 'Vertical'; $help.TabStop = $false
    $help.BackColor = [PMUI.Theme]::Field; $help.ForeColor = [PMUI.Theme]::Text; $help.Font = [PMUI.Theme]::Small
    [PMUI.Glass]::DarkScroll($help)
    Place $help 10 10 544 ($helpH - 20)
    $helpFrame.Controls.Add($help)
    Set-StyledHelpText $help (T 'aboutHelp')

    $ok = New-Ctl 'FlatButton' $d 500 540 120 38
    $ok.Text = T 'btnClose'; $ok.Primary = $true
    $ctx = @{ d = $d }
    $ok.Add_Click({ $ctx.d.Close() }.GetNewClosure())
    $d.Add_KeyDown({ param($o, $e) if ($e.KeyCode -eq 'Escape') { $ctx.d.Close() } }.GetNewClosure())
    [void]$d.ShowDialog($Form)
    $img.Dispose()
    $d.Dispose()
}
#endregion

#region ---------------------------------------------------------------- Event Handlers
$btnLang.Add_Click({
    $LangMenu.Show($btnLang, (New-Object System.Drawing.Point 0, ($btnLang.Height + [PMUI.Theme]::Px(2))))
})

$btnAbout.Add_Click({ Show-About })

$btnTheme.Add_Click({
    $light = (-not [PMUI.Theme]::Light)
    Set-Setting 'Theme' $(if ($light) { 'light' } else { 'dark' })
    [PMUI.Theme]::Switch($light, [System.Windows.Forms.Control[]]@($Form, $LogForm, $LiveForm, $LangMenu, $TargetCtxMenu, $ToolsMenu))
    Set-ThemeGlyph
    Update-ServiceLabel
})

$btnTools.Add_Click({
    $ToolsMenu.Show($btnTools, (New-Object System.Drawing.Point 0, ($btnTools.Height + [PMUI.Theme]::Px(2))))
})
$mnuToolScan.Add_Click({ Show-NetworkScan })
$mnuToolStats.Add_Click({ Show-UptimeStats })
$mnuToolSched.Add_Click({ Show-ScheduleSettings })
$mnuToolImport.Add_Click({ Invoke-ImportTargets })
$mnuToolExport.Add_Click({ Export-TargetsToFile })

$btnShowPass.Add_Click({
    if ($fldSmtpPass.PasswordChar -eq [char]0) {
        $fldSmtpPass.PasswordChar = [char]0x25CF
    } else {
        $fldSmtpPass.PasswordChar = [char]0
    }
})

function Invoke-ImportTargets {
    if ($App.Busy) { return }
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Title  = T 'importTitle'
    $ofd.Filter = T 'importFilter'
    if ($ofd.ShowDialog($Form) -eq 'OK') {
        try {
            $impRes   = Import-TargetsFromFile $ofd.FileName
            $imported = @($impRes.Targets)
            $invalid  = [int]$impRes.Invalid
            if ($imported.Count -eq 0) {
                Show-Msg (T 'capWarning') (T 'msgImportEmpty') 1
                $ofd.Dispose()
                return
            }

            $existing = Get-TargetEntries
            $replaceMode = $false
            if ($existing.Count -gt 0) {
                $choice = [PMUI.Dialogs]::Msg($Form, (T 'importTitle'), (T 'msgImportMode' $imported.Count $existing.Count),
                    [string[]]@((T 'btnImportAppend'), (T 'btnImportReplace'), (T 'btnCancel')), 0, 3, 2)
                if ($choice -eq 2) { $ofd.Dispose(); return }
                $replaceMode = ($choice -eq 1)
            }

            if (-not $App.EditMode) {
                $App.IsMonitoring = $false
                Set-EditMode $true
            }

            $final = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
            $seen  = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
            if (-not $replaceMode) {
                foreach ($e in $existing) {
                    [void]$seen.Add($e.Host)
                    $final.Add($e)
                }
            }
            $added = 0; $skipped = 0
            $newlyImp = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
            foreach ($e in $imported) {
                if ($seen.Add($e.Host)) {
                    $final.Add($e)
                    $newlyImp.Add($e)
                    $added++
                } else {
                    $skipped++
                }
            }
            Set-TargetEntries @($final)
            [void](Save-ConfigSilent)
            Invoke-QuickProbeTargets @($newlyImp)
            $notes = New-Object System.Collections.Generic.List[string]
            if ($skipped -gt 0) { $notes.Add((T 'msgImportDupPart' $skipped)) }
            if ($invalid -gt 0) { $notes.Add((T 'msgImportInvPart' $invalid)) }
            if ($notes.Count -gt 0) {
                Show-Msg (T 'capSuccess') (T 'msgImportDoneNotes' $added ($notes -join ', ')) 4
            } else {
                Show-Msg (T 'capSuccess') (T 'msgImportDone' $added) 4
            }
        } catch {
            Show-Msg (T 'capError') (T 'msgImportFail' $_.Exception.Message) 2
        }
    }
    $ofd.Dispose()
}

$btnImport.Add_Click({ Invoke-ImportTargets })

function Invoke-EditSelectedTargets {
    if ($App.Busy) { return }
    $selIdx = @($tvTargets.List.SelectedIndices | ForEach-Object { [int]$_ } | Sort-Object)
    if ($selIdx.Count -eq 0) { return }
    $all = Get-TargetEntries

    if ($selIdx.Count -eq 1) {
        $idx = $selIdx[0]
        $clicked = $all[$idx]
        $bare = Get-BareHost $clicked
        # Collect sibling rows for the same host (preserving any extra distinct TCP ports untouched)
        $groupIdx = New-Object 'System.Collections.Generic.HashSet[int]'
        $groupEntries = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        [void]$groupIdx.Add($idx)
        $groupEntries.Add($clicked)
        $tcpSeen = ($clicked.Kind -eq 'TCP')
        for ($i = 0; $i -lt $all.Count; $i++) {
            if ($i -eq $idx) { continue }
            $cand = $all[$i]
            if ((Get-BareHost $cand) -ieq $bare -and $cand.Kind -ne 'AUTO' -and $clicked.Kind -ne 'AUTO') {
                if ($cand.Kind -eq 'TCP') {
                    if ($tcpSeen) { continue }
                    $tcpSeen = $true
                }
                [void]$groupIdx.Add($i)
                $groupEntries.Add($cand)
            }
        }
        $line = Show-AddTarget @($groupEntries)
        if (-not $line) { return }
        $newEntries = @([PMUI.TargetEntry]::ParseLines($line))
        if ($newEntries.Count -eq 0) { return }
        if ($clicked.Paused) { foreach ($ne in $newEntries) { $ne.Paused = $true } }
        if (-not $App.EditMode) { $App.IsMonitoring = $false; Set-EditMode $true }
        $firstPos = ($groupIdx | Measure-Object -Minimum).Minimum
        $final = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        $seen  = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        for ($i = 0; $i -lt $all.Count; $i++) {
            if ($i -eq $firstPos) {
                foreach ($ne in $newEntries) { if ($seen.Add($ne.Host)) { $final.Add($ne) } }
            }
            if (-not $groupIdx.Contains($i)) {
                if ($seen.Add($all[$i].Host)) { $final.Add($all[$i]) }
            }
        }
        Set-TargetEntries @($final)
        [void](Save-ConfigSilent)
        Invoke-QuickProbeTargets $newEntries
    } else {
        $selEntries = @($selIdx | ForEach-Object { $all[$_] })
        $opt = Show-BulkEditTargets $selEntries
        if (-not $opt) { return }
        if (-not $App.EditMode) { $App.IsMonitoring = $false; Set-EditMode $true }
        $selSet = New-Object 'System.Collections.Generic.HashSet[int]'
        foreach ($si in $selIdx) { [void]$selSet.Add($si) }
        $final = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        $seen  = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        $probed = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        for ($i = 0; $i -lt $all.Count; $i++) {
            if ($selSet.Contains($i)) {
                if ($opt.Append) {
                    if ($seen.Add($all[$i].Host)) { $final.Add($all[$i]) }
                }
                foreach ($ne in (Convert-EntryToSpecs $all[$i] $opt)) {
                    if ($seen.Add($ne.Host)) { $final.Add($ne); $probed.Add($ne) }
                }
            } else {
                if ($seen.Add($all[$i].Host)) { $final.Add($all[$i]) }
            }
        }
        Set-TargetEntries @($final)
        [void](Save-ConfigSilent)
        Invoke-QuickProbeTargets @($probed)
    }
}

function Invoke-QuickSwitchMethod($Opt) {
    if ($App.Busy) { return }
    $selIdx = @($tvTargets.List.SelectedIndices | ForEach-Object { [int]$_ })
    if ($selIdx.Count -eq 0) { return }
    if (-not $App.EditMode) { $App.IsMonitoring = $false; Set-EditMode $true }
    $selSet = New-Object 'System.Collections.Generic.HashSet[int]'
    foreach ($si in $selIdx) { [void]$selSet.Add($si) }
    $all   = Get-TargetEntries
    $final = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
    $seen  = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $probed = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
    for ($i = 0; $i -lt $all.Count; $i++) {
        if ($selSet.Contains($i)) {
            foreach ($ne in (Convert-EntryToSpecs $all[$i] $Opt)) {
                if ($seen.Add($ne.Host)) { $final.Add($ne); $probed.Add($ne) }
            }
        } else {
            if ($seen.Add($all[$i].Host)) { $final.Add($all[$i]) }
        }
    }
    Set-TargetEntries @($final)
    [void](Save-ConfigSilent)
    Invoke-QuickProbeTargets @($probed)
}

function Sync-TargetsToConfig {
    Save-ConfigSilent
}

function Invoke-DeleteSelectedTargets {
    if ($App.Busy) { return }
    $selIdx = @($tvTargets.List.SelectedIndices | ForEach-Object { [int]$_ })
    if ($selIdx.Count -eq 0) { return }
    if (-not $App.EditMode) { $App.IsMonitoring = $false; Set-EditMode $true }
    $selSet = New-Object 'System.Collections.Generic.HashSet[int]'
    foreach ($si in $selIdx) { [void]$selSet.Add($si) }
    $all   = Get-TargetEntries
    $final = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
    for ($i = 0; $i -lt $all.Count; $i++) {
        if (-not $selSet.Contains($i)) { $final.Add($all[$i]) }
    }
    Set-TargetEntries @($final)
    Sync-TargetsToConfig
    if ($final.Count -eq 0) {
        $App.LastResults = @()
        if (-not $App.Busy) {
            $bar.SplitMode = $false; $bar.Value = 0; $bar.Error = $false; $bar.OkMode = $false
            $lblDetail.Text = T 'statusNoTargets'
        }
    } elseif ($App.SvcState -eq 'Running') {
        [void](Refresh-ServiceStatus)
    }
    $App.Dirty = $false
}

$tvTargets.List.Add_SelectedIndexChanged({ Update-TargetButtons })
$tvTargets.List.Add_DoubleClick({ Invoke-EditSelectedTargets })
$tvTargets.List.Add_KeyDown({
    param($o, $e)
    if ($e.KeyCode -eq 'Delete') { Invoke-DeleteSelectedTargets; $e.Handled = $true }
    elseif ($e.KeyCode -eq 'Enter') { Invoke-EditSelectedTargets; $e.Handled = $true }
    elseif ($e.Control -and $e.KeyCode -eq 'A') {
        foreach ($it in $tvTargets.List.Items) { $it.Selected = $true }
        $e.Handled = $true
    }
})

function Invoke-TogglePauseTargets {
    if ($App.Busy) { return }
    $selIdx = @($tvTargets.List.SelectedIndices | ForEach-Object { [int]$_ })
    if ($selIdx.Count -eq 0) { return }
    if (-not $App.EditMode) { $App.IsMonitoring = $false; Set-EditMode $true }
    $all = Get-TargetEntries
    $anyActive = $false
    foreach ($si in $selIdx) { if (-not $all[$si].Paused) { $anyActive = $true; break } }
    $toggledHosts = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $resumed = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
    foreach ($si in $selIdx) {
        $all[$si].Paused = $anyActive
        [void]$toggledHosts.Add($all[$si].Host)
        if (-not $anyActive) { $resumed.Add($all[$si]) }
    }
    Set-TargetEntries $all
    foreach ($it in $tvTargets.List.Items) {
        if ($it.Tag -is [PMUI.TargetEntry] -and $toggledHosts.Contains($it.Tag.Host)) { $it.Selected = $true }
    }
    [void](Save-ConfigSilent)
    if ($resumed.Count -gt 0) { Invoke-QuickProbeTargets @($resumed) }
    elseif ($App.SvcState -eq 'Running') { [void](Refresh-ServiceStatus) }
}

$TargetCtxMenu.Add_Opening({
    param($o, $e)
    $hasSel = ($tvTargets.List.SelectedIndices.Count -gt 0)
    $hasAny = ($tvTargets.List.Items.Count -gt 0)
    $mnuTgtEdit.Enabled   = ($hasSel -and -not $App.Busy)
    $mnuTgtPause.Enabled  = ($hasSel -and -not $App.Busy)
    $mnuTgtAuto.Enabled   = ($hasSel -and -not $App.Busy)
    $mnuTgtPing.Enabled   = ($hasSel -and -not $App.Busy)
    $mnuTgtDns.Enabled    = ($hasSel -and -not $App.Busy)
    $mnuTgtHttps.Enabled  = ($hasSel -and -not $App.Busy)
    $mnuTgtRdp.Enabled    = ($hasSel -and -not $App.Busy)
    $mnuTgtDel.Enabled    = ($hasSel -and -not $App.Busy)
    $mnuTgtSelAll.Enabled = $hasAny
})
$mnuTgtEdit.Add_Click({ Invoke-EditSelectedTargets })
$mnuTgtPause.Add_Click({ Invoke-TogglePauseTargets })
$mnuTgtAuto.Add_Click({ Invoke-QuickSwitchMethod @{ IsAuto = $true; Append = $false } })
$mnuTgtPing.Add_Click({ Invoke-QuickSwitchMethod @{ IsAuto = $false; Ping = $true; Tcp = $false; Http = $false; Dns = $false; Append = $false } })
$mnuTgtDns.Add_Click({ Invoke-QuickSwitchMethod @{ IsAuto = $false; Ping = $false; Tcp = $false; Http = $false; Dns = $true; Append = $false } })
$mnuTgtHttps.Add_Click({ Invoke-QuickSwitchMethod @{ IsAuto = $false; Ping = $false; Tcp = $false; Http = $true; Scheme = 'https'; Dns = $false; Append = $false } })
$mnuTgtRdp.Add_Click({ Invoke-QuickSwitchMethod @{ IsAuto = $false; Ping = $false; Tcp = $true; Port = '3389'; Http = $false; Dns = $false; Append = $false } })
$mnuTgtSelAll.Add_Click({ foreach ($it in $tvTargets.List.Items) { $it.Selected = $true } })
$mnuTgtDel.Add_Click({ Invoke-DeleteSelectedTargets })

$btnEditTarget.Add_Click({ Invoke-EditSelectedTargets })
$btnDelTarget.Add_Click({ Invoke-DeleteSelectedTargets })

$btnAddTarget.Add_Click({
    if ($App.Busy) { return }
    $line = Show-AddTarget
    if ($line) {
        if (-not $App.EditMode) {
            $App.IsMonitoring = $false
            Set-EditMode $true
        }
        $cur = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        $newlyAdded = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        foreach ($e in (Get-TargetEntries)) { [void]$seen.Add($e.Host); $cur.Add($e) }
        foreach ($ne in ([PMUI.TargetEntry]::ParseLines($line))) {
            if ($seen.Add($ne.Host)) { $cur.Add($ne); $newlyAdded.Add($ne) }
        }
        Set-TargetEntries @($cur)
        [void](Save-ConfigSilent)
        Invoke-QuickProbeTargets @($newlyAdded)
    }
})

$btnSave.Add_Click({ [void](Save-Config) })

$btnEdit.Add_Click({
    $App.PingEpoch++
    $App.IsMonitoring = $false
    Set-EditMode $true
    if ($App.SvcState -ne 'Running') {
        $App.TargetStatus.Clear()
        Update-TargetStatusDots
    }
    if (-not $App.Busy) {
        $bar.SplitMode = $false; $bar.Value = 0; $bar.Error = $false; $bar.OkMode = $false
        $lblDetail.Text = T 'msgConfigEditing'
    }
})

$btnTestMail.Add_Click({
    if ($App.Busy) { return }
    $server = $fldSmtpServer.Text.Trim()
    $portRaw = $fldSmtpPort.Text.Trim()
    $sender = $fldSender.Text.Trim()
    $user   = $fldSmtpUser.Text.Trim()
    $pass   = $fldSmtpPass.Text.Trim()
    $rcpts  = @($fldRecipients.Text -split '\r?\n|;' | ForEach-Object { $_.Trim() } | Where-Object { $_ })

    if (-not $server -or -not $portRaw -or -not $sender -or -not $user -or $rcpts.Count -eq 0) {
        Show-Msg (T 'capWarning') (T 'msgInvalidSmtp') 1
        return
    }
    $port = 0
    if (-not [int]::TryParse($portRaw, [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
        Show-Msg (T 'capWarning') (T 'msgInvalidPort') 1
        return
    }
    if (-not (Test-EmailAddress $sender)) {
        Show-Msg (T 'capWarning') (T 'msgInvalidSender') 1
        return
    }
    $badRcpts = @($rcpts | Where-Object { -not (Test-EmailAddress $_) })
    if ($badRcpts.Count -gt 0) {
        Show-Msg (T 'capWarning') (T 'msgInvalidRecipient' ($badRcpts -join ', ')) 1
        return
    }

    $targets = Get-TargetEntries
    $statMap = @{}
    try {
        $parsedStats = Read-UptimeStats
        foreach ($sr in $parsedStats) { $statMap[$sr.Host.ToLowerInvariant()] = $sr.LastStatus }
    } catch {}
    $tDown = New-Object System.Collections.ArrayList
    $tUp   = New-Object System.Collections.ArrayList
    $tPau  = New-Object System.Collections.ArrayList
    $tUnk  = New-Object System.Collections.ArrayList
    foreach ($t in $targets) {
        if ($t.Paused) {
            [void]$tPau.Add($t.Display)
        } else {
            $k = $t.Host.ToLowerInvariant()
            $st = [string]$App.TargetStatus[$k]
            if (-not $st -and $statMap.ContainsKey($k)) { $st = [string]$statMap[$k] }
            if ($st -eq 'DOWN') { [void]$tDown.Add($t.Display) }
            elseif ($st -eq 'UP') { [void]$tUp.Add($t.Display) }
            else { [void]$tUnk.Add($t.Display) }
        }
    }
    $summaryHtml = if ($targets.Count -gt 0) {
        [PMUI.NetHelper]::BuildGroupedTargetsHtml($App.Lang, $ScriptDir, [string[]]$tDown.ToArray([string]), [string[]]$tUp.ToArray([string]), [string[]]$tPau.ToArray([string]), [string[]]$tUnk.ToArray([string]))
    } else {
        '—'
    }

    Set-Busy $true (T 'statusSendingTest')
    $cb = [Action[string]]{
        param($err)
        Set-Busy $false
        $running = Refresh-ServiceStatus
        if (-not $running) {
            if ($App.LastResults.Count -gt 0 -and ($App.IsMonitoring -or $LiveForm.Visible)) {
                Update-PingSummary $App.LastResults
            } else {
                $bar.SplitMode = $false; $bar.Value = 0; $bar.Error = $false; $bar.OkMode = $false
                $lblDetail.Text = T 'statusIdle'
            }
        }
        if ($err) {
            Show-Msg (T 'capError') (T 'msgTestMailFail' $err) 2
        } else {
            Show-Msg (T 'capSuccess') (T 'msgTestMailSuccess') 4
        }
    }
    [PMUI.NetHelper]::SendTestMailAsync($Form, $server, $port, $user, $pass, $sender, [string[]]$rcpts, $summaryHtml, $App.Lang, $ScriptDir, $cb)
})

$btnLog.Add_Click({
    Load-LogContent
    if (-not $LogForm.Visible) { $LogForm.Show($Form) } else { $LogForm.BringToFront() }
})

$btnLogRef.Add_Click({ Load-LogContent })

$btnLogCopy.Add_Click({
    if ($LogBox.Text) {
        try {
            [System.Windows.Forms.Clipboard]::SetText($LogBox.Text)
            Show-Msg (T 'capSuccess') (T 'msgCopied') 4 $LogForm
        } catch {
            Show-Msg (T 'capError') $_.Exception.Message 2 $LogForm
        }
    }
})

$btnLogSave.Add_Click({
    $sfd = New-Object System.Windows.Forms.SaveFileDialog
    $sfd.Filter = 'Log (*.log)|*.log|Text (*.txt)|*.txt'
    $sfd.FileName = ('NetPulseMonitor_{0:yyyyMMdd_HHmmss}.log' -f (Get-Date))
    if ($sfd.ShowDialog($LogForm) -eq 'OK') {
        try {
            [IO.File]::WriteAllText($sfd.FileName, ($LogBox.Text -replace '\r?\n', "`r`n"), (New-Object System.Text.UTF8Encoding $false))
            Show-Msg (T 'capSuccess') (T 'msgLogSaved' $sfd.FileName) 4 $LogForm
        } catch {
            Show-Msg (T 'capError') $_.Exception.Message 2 $LogForm
        }
    }
    $sfd.Dispose()
})

$btnLogClear.Add_Click({
    if (-not (Test-Path -LiteralPath $LogFile)) {
        Show-Msg (T 'capInfo') (T 'logNotFound') 0 $LogForm
        return
    }
    if (Show-Confirm (T 'capConfirm') (T 'msgClearLogConfirm') $LogForm) {
        try {
            Write-TextShared $LogFile ''
            Load-LogContent
            Show-Msg (T 'capSuccess') (T 'msgLogCleared') 4 $LogForm
        } catch {
            Show-Msg (T 'capError') $_.Exception.Message 2 $LogForm
        }
    }
})

$btnLive.Add_Click({
    if (-not $LiveForm.Visible) { $LiveForm.Show($Form) } else { $LiveForm.BringToFront() }
    Start-LivePingCycle $true $false
})

$btnLivePing.Add_Click({ Start-LivePingCycle $true $true })

$btnSvcAction.Add_Click({
    if ($App.Busy) { return }
    $svcExists = [bool](Get-Service -Name $ServiceName -ErrorAction SilentlyContinue)
    if ($svcExists) {
        if (-not (Show-Confirm (T 'capConfirm') (T 'msgSvcRemoveConfirm'))) { return }

        $work = {
            param([string]$svcName)
            $ErrorActionPreference = 'Stop'
            $existing = Get-Service -Name $svcName -ErrorAction SilentlyContinue
            if ($existing) {
                if ($existing.Status -ne 'Stopped') {
                    Stop-Service -Name $svcName -Force -ErrorAction SilentlyContinue
                    $deadline = (Get-Date).AddSeconds(15)
                    while ((Get-Date) -lt $deadline) {
                        $existing.Refresh()
                        if ($existing.Status -eq 'Stopped') { break }
                        Start-Sleep -Milliseconds 250
                    }
                }
                & sc.exe delete $svcName | Out-Null
                $deadline = (Get-Date).AddSeconds(10)
                while ((Get-Date) -lt $deadline) {
                    if (-not (Get-Service -Name $svcName -ErrorAction SilentlyContinue)) { break }
                    Start-Sleep -Milliseconds 250
                }
            }
        }
        Start-BgServiceAction $work @($ServiceName) (T 'svcRemoving') (T 'msgSvcRemoved')
        return
    }

    if ($autoSaveTimer.Enabled -or $App.Dirty) {
        if (-not (Save-ConfigSilent $true)) {
            $err = if ($App.LastSaveError) { $App.LastSaveError } else { 'Could not write config.ini.' }
            Show-Msg (T 'capError') (T 'msgConfigSaveFail' $err) 2
            return
        }
    }
    if (-not (Test-Path -LiteralPath $ConfigFile) -or (Get-TargetEntries).Count -eq 0) {
        if (-not (Save-Config)) { return }
    }

    $desc = T 'svcDesc'
    $work = {
        param([string]$svcName, [string]$exePath, [string]$csCode, [string]$svcDesc)
        $ErrorActionPreference = 'Stop'
        $existing = Get-Service -Name $svcName -ErrorAction SilentlyContinue
        if ($existing) {
            if ($existing.Status -ne 'Stopped') {
                Stop-Service -Name $svcName -Force -ErrorAction SilentlyContinue
                $deadline = (Get-Date).AddSeconds(15)
                while ((Get-Date) -lt $deadline) {
                    $existing.Refresh()
                    if ($existing.Status -eq 'Stopped') { break }
                    Start-Sleep -Milliseconds 250
                }
            }
            & sc.exe delete $svcName | Out-Null
            $deadline = (Get-Date).AddSeconds(10)
            while ((Get-Date) -lt $deadline) {
                if (-not (Get-Service -Name $svcName -ErrorAction SilentlyContinue)) { break }
                Start-Sleep -Milliseconds 250
            }
            Start-Sleep -Milliseconds 500
        }
        if (Test-Path -LiteralPath $exePath) {
            Remove-Item -LiteralPath $exePath -Force -ErrorAction Stop
        }
        $provider = New-Object Microsoft.CSharp.CSharpCodeProvider
        try {
            $cp = New-Object System.CodeDom.Compiler.CompilerParameters
            $cp.GenerateExecutable = $true
            $cp.GenerateInMemory = $false
            $cp.OutputAssembly = $exePath
            foreach ($ref in @('System.dll', 'System.ServiceProcess.dll', 'System.Net.dll', 'System.Security.dll', 'System.Core.dll')) {
                [void]$cp.ReferencedAssemblies.Add($ref)
            }
            $cr = $provider.CompileAssemblyFromSource($cp, $csCode)
            if ($cr.Errors.HasErrors) {
                $errs = ($cr.Errors | Where-Object { -not $_.IsWarning } | ForEach-Object { "Line $($_.Line): $($_.ErrorText)" }) -join "`n"
                throw "Service compilation failed:`n$errs"
            }
        } finally {
            $provider.Dispose()
        }
        New-Service -Name $svcName -BinaryPathName "`"$exePath`"" -DisplayName 'NetPulse Monitor Service' -StartupType Automatic -ErrorAction Stop | Out-Null
        & sc.exe description $svcName $svcDesc | Out-Null
        & sc.exe config $svcName obj= LocalSystem | Out-Null
        Start-Service -Name $svcName -ErrorAction Stop
    }
    Start-BgServiceAction $work @($ServiceName, $ServiceExe, $ServiceSource, $desc) (T 'svcInstalling') (T 'msgSvcInstalled')
})
#endregion

#region ---------------------------------------------------------------- Startup & Execution
$Form.Add_Shown({
    Load-Config
    Apply-Language
    $running = Refresh-ServiceStatus
    if ($running) {
        $App.IsMonitoring = $true
        Set-EditMode $false
    } elseif (Test-Path -LiteralPath $ConfigFile) {
        Set-EditMode $true
    }
    if ($App.PassDecryptFailed) {
        Show-Msg (T 'capWarning') (T 'msgPassDecryptWarn') 1
    }
    $mainTimer.Start()
})

$Form.Add_FormClosing({
    if ($autoSaveTimer.Enabled -or $App.Dirty) {
        $autoSaveTimer.Stop()
        [void](Save-ConfigSilent)
    }
    $mainTimer.Stop()
    $bgTimer.Stop()
})

[void]$Form.ShowDialog()
$autoSaveTimer.Dispose()
$mainTimer.Dispose()
$bgTimer.Dispose()
$LogForm.Dispose()
$LiveForm.Dispose()
$Form.Dispose()
#endregion
