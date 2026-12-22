<# : hybrid batch + powershell script
@set "NP_SCRIPT=%~f0"&set "NP_ARGS=%*"
@powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "$t=[IO.File]::ReadAllText($env:NP_SCRIPT,[Text.Encoding]::UTF8);$i=$t.IndexOf('#'+'>');$ok=$false;if($i -ge 0){$b=$t.Substring($i+2).Replace([string][char]13+[char]10,[string][char]10).Replace([string][char]13,[string][char]10);$h=[BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($b))).Replace('-','').ToLowerInvariant();$ok=($h -eq 'abbd67b95d9eb5e90df1b25f7bfd551d5c88ecb39894b9852512108d67d62915')};if(-not $ok){$ms=@{'en'='NetPulse Monitor.cmd appears modified or corrupted (SHA-256 verification failed).\n\nFor your security, execution has been stopped. Please download a fresh copy or rebuild it using src\\build.ps1.';'tr'='NetPulse Monitor.cmd dosyas\u0131 de\u011fi\u015ftirilmi\u015f veya bozulmu\u015f g\u00f6r\u00fcn\u00fcyor (SHA-256 do\u011frulamas\u0131 ba\u015far\u0131s\u0131z).\n\nG\u00fcvenli\u011finiz i\u00e7in \u00e7al\u0131\u015ft\u0131rma durduruldu. L\u00fctfen temiz bir kopya indirin veya src\\build.ps1 ile yeniden derleyin.'};$sl=[string](Get-ItemProperty 'HKCU:\Software\abdullah-erturk\NetPulseMonitor' -Name Language -EA 0).Language;$u=Get-UICulture;$m=$null;foreach($c in $sl.ToLowerInvariant(),$u.Name.ToLowerInvariant(),$u.TwoLetterISOLanguageName.ToLowerInvariant()){if($c -and $ms.ContainsKey($c)){$m=$ms[$c];break}};if(-not $m){$m=$ms['en']};Add-Type -AssemblyName System.Windows.Forms,System.Drawing;[Windows.Forms.Application]::EnableVisualStyles();$url='https://github.com/abdullah-erturk';$f=New-Object Windows.Forms.Form -Property @{Text='NetPulse Monitor';StartPosition='CenterScreen';FormBorderStyle='FixedDialog';MaximizeBox=$false;MinimizeBox=$false;ShowIcon=$false;TopMost=$true;Font=(New-Object Drawing.Font('Segoe UI',9.5))};$pb=New-Object Windows.Forms.PictureBox -Property @{Image=[Drawing.SystemIcons]::Error.ToBitmap();Location='20,22';Size='36,36';SizeMode='Zoom'};$lb=New-Object Windows.Forms.Label -Property @{Text=[regex]::Unescape($m);Location='70,20';AutoSize=$true;MaximumSize='390,0'};$f.Controls.AddRange(@($pb,$lb));$y=[Math]::Max(68,$lb.Bottom+12);$lk=New-Object Windows.Forms.LinkLabel -Property @{Text=$url;Location=('70,'+$y);AutoSize=$true};$lk.Add_LinkClicked({Start-Process $url});$by=$y+34;$bt=New-Object Windows.Forms.Button -Property @{Text='OK';DialogResult='OK';Location=('372,'+$by);Size='88,28'};$f.ClientSize=('480,'+($by+44));$f.AcceptButton=$bt;$f.CancelButton=$bt;$f.Controls.AddRange(@($lk,$bt));[void]$f.ShowDialog();exit 1};iex $t"&exit /b

#   NetPulse Monitor - agentless network, port, web, SSL & DNS monitoring service (multilingual)
#   https://github.com/abdullah-erturk/
#   https://erturk-dev.netlify.app
#>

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
$Lang['en'] = @{
    langName = 'English'
    appSubtitle = 'Network target monitoring & automated e-mail alert service'
    btnAbout = 'About'
    btnClose = 'Close'
    btnOK = 'OK'
    btnCancel = 'Cancel'
    btnYes = 'Yes'
    btnNo = 'No'
    errIntegrity = 'NetPulse Monitor.cmd appears modified or corrupted (SHA-256 verification failed).

For your security, execution has been stopped. Please download a fresh copy or rebuild it using src\build.ps1.'
    uacFail = 'Administrator privileges are required to run NetPulse Monitor.'
    uiFail = 'Failed to initialize the user interface library.'
    cardTargets = 'Targets & recipients'
    cardSmtp = 'SMTP & monitoring settings'
    lblTargets = 'Targets'
    btnImport = 'Import'
    tipImport = 'Bulk import targets from .txt, .csv, or config.ini'
    btnAddTarget = '+ Add'
    tipEditTarget = 'Edit check method and parameters of selected target(s)'
    tipDelTarget = 'Remove selected target(s) from list'
    hintTargets = 'Double-click or right-click to edit method / parameters'
    lblRecipients = 'Recipient e-mail addresses (one per line)'
    lblSender = 'Sender e-mail address'
    lblSmtpServer = 'SMTP server'
    lblSmtpPort = 'Port'
    hintSmtpPort = '587 (STARTTLS) or 465 (SSL/TLS) supported'
    lblSmtpUser = 'SMTP username'
    lblSmtpPass = 'Password or app password'
    tipShowPass = 'Show / hide password'
    lblInterval = 'Interval (s)'
    lblFailThresh = 'Fail count'
    lblCooldown = 'Repeat (min)'
    lblSslWarn = 'HTTPS SSL warning (days left)'
    btnSave = 'Start monitoring'
    btnEdit = 'Stop / Edit'
    btnTestMail = 'Test e-mail'
    btnShowLog = 'Show log'
    btnLiveStatus = 'Live status'
    btnTools = 'Tools'
    btnInstallSvc = 'Install service'
    btnUninstallSvc = 'Uninstall service'
    svcStatusPrefix = 'Service status: {0}'
    svcNotInstalled = 'Not installed'
    svcRunning = 'RUNNING'
    svcStopped = 'STOPPED'
    svcStopping = 'Stopping service...'
    svcInstalling = 'Compiling and installing service...'
    svcRemoving = 'Removing service...'
    svcDesc = 'Enterprise monitoring service that tracks target devices and web services simultaneously, providing instant e-mail alerts in case of downtime.'
    statusIdle = 'Idle — start live monitoring or install the service.'
    statusSvcActive = 'Background service is actively monitoring {0} target(s).'
    statusSvcOk = 'Background service ({0}/{1} reachable)'
    statusSvcDown = 'Background service ({0}/{1} reachable) · Down: {2}'
    statusMonitoring = 'Live monitoring ({0}/{1} reachable)'
    statusMonitoringDown = 'Live monitoring ({0}/{1} reachable) · Down: {2}'
    statusChecked = 'Last check ({0}/{1} reachable) — monitoring paused'
    statusCheckedDown = 'Last check ({0}/{1} reachable) · Down: {2} — monitoring paused'
    statusNoTargets = 'No targets configured.'
    statusAllPaused = 'All targets are temporarily paused.'
    statusChecking = 'Checking {0} target(s)...'
    statusSendingTest = 'Sending test e-mail...'
    statusLastCheck = 'Last check: {0}'
    tipTheme = 'Switch dark / light theme'
    capSuccess = 'Success'
    capError = 'Error'
    capWarning = 'Warning'
    capConfirm = 'Confirm'
    capInfo = 'Information'
    msgConfigSaved = 'Live monitoring started.'
    msgConfigEditing = 'Editing mode enabled.'
    msgInvalidTarget = 'Please enter at least one valid target IP or domain address.'
    msgInvalidInterval = 'Check interval must be a number of at least 5 seconds.'
    msgInvalidFailThresh = 'Fail threshold must be a number between 1 and 100.'
    msgInvalidCooldown = 'Alert repeat cooldown must be between 1 and 1440 minutes.'
    msgInvalidSslDays = 'SSL warning threshold must be between 1 and 90 days.'
    msgInvalidPort = 'Port number must be between 1 and 65535.'
    msgInvalidSmtp = 'Please enter SMTP server, port, sender, username, and at least one recipient e-mail address.'
    msgInvalidRecipient = 'One or more recipient e-mail addresses are invalid: {0}'
    msgInvalidSender = 'Sender e-mail address is invalid.'
    msgTestMailSuccess = 'Test e-mail sent successfully.'
    msgTestMailFail = 'Test e-mail could not be sent:

{0}'
    msgSvcInstalled = 'Service has been successfully compiled, installed, and started.'
    msgSvcInstallConfirm = 'Unsaved changes detected. Save configuration before installing the service?'
    msgSvcRemoved = 'Service has been successfully stopped and removed.'
    msgSvcNotInstalled = 'Service is not currently installed.'
    msgSvcRemoveConfirm = 'The NetPulse Monitor Windows service will be stopped and removed. Do you want to continue?'
    msgSvcNeedConfig = 'Please save a valid configuration before installing the service.'
    msgSvcError = 'Service operation failed:

{0}'
    logTitle = 'Service log'
    logNotFound = 'Log file has not been created yet (service_log.txt).'
    logEmpty = 'Log file is currently empty.'
    logInfo = 'Showing {0} line(s) from service_log.txt'
    btnRefresh = 'Refresh'
    btnCopyAll = 'Copy all'
    btnClearLog = 'Clear log'
    btnSaveAs = 'Save as...'
    msgCopied = 'Log content copied to clipboard.'
    msgClearLogConfirm = 'All entries in service_log.txt will be cleared. Do you want to continue?'
    msgLogCleared = 'Log file cleared successfully.'
    msgLogSaved = 'Log saved to:
{0}'
    liveTitle = 'Live target status'
    liveSubtitle = 'Real-time reachability check for configured targets'
    colAlias = 'Alias'
    colMethod = 'Method'
    colHost = 'Target'
    colStatus = 'Status'
    colLatency = 'Latency'
    colChecked = 'Last check'
    liveUp = 'UP'
    liveDown = 'DOWN'
    livePaused = 'PAUSED'
    livePending = 'Checking...'
    liveNoAlias = '—'
    sslDaysShort = '{0}d'
    btnPingNow = 'Check now'
    liveSummary = '{0} reachable · {1} unreachable · Total: {2}  (Updated: {3})'
    msgLiveAllOk = 'All targets are reachable ({0}/{1}).'
    msgLiveSomeDown = '{0}/{1} target(s) reachable · {2} unreachable.'
    msgLiveMore = '… and {0} more target(s).'
    addTargetTitle = 'Add monitoring target'
    addTargetSub = 'Choose smart automatic liveness or multi-protocol checks'
    addTargetMethod = 'Monitoring mode'
    addModeAuto = 'Auto (Smart)'
    addModeCustom = 'Custom / Multi-select'
    addAutoDesc = 'Tries ICMP Ping first; if blocked, probes 12 common ports (3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100) in parallel and remembers the working method (falling back automatically if it stops responding).

Tip: Use ''Custom / Multi-select'' to monitor critical web or database services independently.'
    btnPortProbe = 'Scan ports'
    btnPortProbeBusy = 'Scanning…'
    btnPortProbeFound = '✓ {0} open'
    tipPortProbe = 'Instantly probes 12 common ports on the entered host and highlights open ones'
    optAllOpenPorts = '★ All open ports ({0})'
    msgPortProbeNeedHost = 'Please enter an IP address or hostname below before scanning ports.'
    msgPortProbeNone = 'None of the common ports (3389, 445, 22, 1433, 3306, 5432, 554, 80, 443, 587, 8080, 9100) appear open on this host.'
    msgPortProbeDnsFail = 'Could not resolve the target hostname. Please check the IP address or hostname.'
    addOptDns = 'DNS server (UDP 53)'
    tipOptDns = 'For an IP, checks if that host serves DNS on UDP 53; for a domain, checks DNS resolution'
    addTargetHost = 'IP address, hostname, or URL (e.g. 192.168.1.10)'
    addTargetAlias = 'Alias (optional)'
    addTargetPreview = 'Preview (auto-generated as you type above):'
    addExamplePrefix = 'Example syntax (type an IP or hostname above):'
    addExampleAlias = 'DNS Server'
    addTargetBtn = 'Add to list'
    msgSelectMethod = 'Please select at least one check method.'
    btnApply = 'Apply'
    editTargetTitle = 'Edit target'
    editTargetSub = 'Change the check method, port, or alias of the selected target'
    bulkEditTitle = 'Edit selected targets ({0} targets)'
    bulkEditSub = 'Apply new monitoring method(s) to all selected targets (aliases are preserved)'
    bulkActionLabel = 'Action'
    bulkActionReplace = 'Replace method'
    bulkActionAdd = 'Append method'
    bulkActionHint = '''Replace method'' switches selected rows to the new method. ''Append method'' keeps existing checks and adds new check rows (e.g. add DNS alongside Ping).'
    ctxEditTarget = 'Edit...'
    ctxPauseTarget = 'Pause / Resume'
    ctxSetAuto = 'Switch to Auto (Smart)'
    ctxSetPing = 'Switch to ICMP Ping'
    ctxSetDns = 'Switch to DNS lookup'
    ctxSetHttps = 'Switch to HTTPS'
    ctxSetRdp = 'Switch to TCP:3389 (RDP)'
    ctxSelectAll = 'Select all'
    ctxDelete = 'Delete selected'
    importTitle = 'Import targets from file'
    importFilter = 'Target files (*.txt;*.csv;*.ini)|*.txt;*.csv;*.ini|Text (*.txt)|*.txt|CSV (*.csv)|*.csv|Config (*.ini)|*.ini|All files (*.*)|*.*'
    msgImportEmpty = 'No valid targets were found in the selected file.'
    msgImportMode = 'Found {0} target(s) in the file ({1} already in your list).

How would you like to import them?'
    btnImportAppend = 'Append'
    btnImportReplace = 'Replace'
    msgImportDone = 'Imported {0} target(s) and saved to config.ini.'
    msgImportDoneNotes = 'Imported {0} new target(s) ({1}) and saved to config.ini.'
    msgImportDupPart = '{0} duplicate(s) skipped'
    msgImportInvPart = '{0} invalid line(s) skipped'
    msgImportFail = 'Could not import file:

{0}'
    mnuToolScan = 'Network discovery / Subnet scan...'
    mnuToolStats = 'Uptime statistics...'
    mnuToolSched = 'Maintenance window & daily summary...'
    mnuToolImport = 'Import targets...'
    mnuToolExport = 'Export targets (.txt / .csv)...'
    exportTitle = 'Export target list'
    exportFilter = 'Text file (*.txt)|*.txt|CSV spreadsheet (*.csv)|*.csv'
    msgExportDone = 'Exported {0} record(s) successfully to:
{1}'
    scanTitle = 'Network discovery / Subnet scan'
    scanSub = 'Discover active hosts and open management ports across a subnet'
    scanAdapter = 'Network adapter / Subnet (quick select)'
    scanTargetVlan = 'Configured target VLAN ({0}.x)'
    scanPrefix = 'Subnet prefix (first 3 octets)'
    scanStart = 'Start'
    scanEnd = 'End'
    scanPorts = 'Also probe core ports (3389, 445, 22, 443, 80)'
    scanDns = 'Resolve hostname (DNS)'
    btnScanStart = 'Start scan'
    btnScanStop = 'Stop'
    scanColIp = 'IP address'
    scanColHost = 'Hostname'
    scanColPorts = 'Open ports'
    scanColRec = 'Suggested'
    scanFoundCount = '{0} host(s) found'
    scanAddAuto = 'Auto (Smart)'
    scanAddRec = 'Suggested method'
    scanAddBtn = 'Add selected to list'
    msgInvalidSubnet = 'Please enter a valid 3-octet subnet prefix (e.g. 192.168.1).'
    msgInvalidRange = 'Start and end host numbers must be between 1 and 254.'
    msgScanSelectOne = 'Please select at least one discovered host to add.'
    msgScanAdded = 'Added {0} new host(s) to the list ({1} already present).'
    schedTitle = 'Maintenance window & daily summary'
    schedSub = 'Configure quiet hours and scheduled daily uptime summary reports'
    schedQuietToggle = 'Maintenance window (suppress alert e-mails during these hours)'
    schedStart = 'Start (HH:MM)'
    schedEnd = 'End (HH:MM)'
    schedQuietHint = 'Example: 03:00 – 03:30 (overnight ranges such as 23:30 – 01:00 are supported)'
    schedSumToggle = 'Send daily Uptime summary e-mail'
    schedSumTime = 'Send time (HH:MM)'
    schedSumHint = 'The Windows service sends a summary table of all targets once per day at this time.'
    msgInvalidTime = 'Time must be in 24-hour HH:MM format (00:00 – 23:59).'
    msgSchedUpdated = 'Schedule settings saved to config.ini.'
    statsTitle = 'Uptime statistics'
    statsSub = 'Availability and average latency summary recorded by the background service'
    statsColUptime = 'Uptime %'
    statsColOutages = 'Outages'
    statsColAvgMs = 'Avg ms'
    statsColChecks = 'Checks'
    statsEmpty = 'No statistics recorded yet. Data accumulates automatically while the Windows service runs.'
    statsSummary = 'Total {0} target(s) · Average Uptime: {1} · Total outages: {2}'
    btnSendSummary = 'Send summary now'
    btnExportCsv = 'Export CSV'
    btnResetStats = 'Reset'
    msgResetStatsConfirm = 'All recorded Uptime statistics will be cleared. Do you want to continue?'
    msgStatsCleared = 'Uptime statistics cleared.'
    msgSummarySent = 'Uptime summary e-mail sent successfully.'
    msgConfigSaveFail = 'Could not save config.ini:

{0}'
    msgPassDecryptWarn = 'The encrypted SMTP password in config.ini could not be decrypted on this machine (it may have been encrypted on another computer).

Please re-enter your SMTP password for e-mail alerts to work. The existing entry will not be overwritten until you enter a new password.'
    aboutTitle = 'About NetPulse Monitor'
    aboutBy = 'Coded by Abdullah ERTÜRK'
    aboutHelp = '## Overview
Monitors servers, network devices, TCP ports, websites, and DNS servers completely agentlessly, sending HTML e-mail alerts for outages, recoveries, and expiring SSL certificates.

## Supported Check Methods & Aliases
Mix any check method per line, or use **+ Add target** for **Auto (Smart)** or **Multi-select** checks:
  auto://192.168.1.10 - Smart Liveness (Ping or 3389/22/443/80/445)
  192.168.1.10 - Main Server (ICMP Ping)
  192.168.1.10:3389 - DNS Server RDP (TCP Port)
  https://example.edu - Web Portal (HTTP/S + SSL)
  dns://192.168.1.2 - Internal DNS
Separate aliases with **-**, **|**, or **#** (use **space - space** for hyphenated domains). **auto://** caches the first working method to avoid repeated port scanning.

## Alert Rules (Windows Service)
• Targets are checked in parallel at your configured **interval** (minimum 5s).
• Reaching the configured **fail count** triggers a **DOWN** alert e-mail.
• Repeated alerts for the same target wait for the configured **repeat cooldown**.
• Once a failed target responds again, a **RECOVERY** e-mail is sent automatically.
• When **HTTPS SSL warning** is enabled, expiring certificates trigger an alert once per day.

## Security
• SMTP passwords are encrypted with **Windows DPAPI** (LocalMachine scope).
• On NTFS volumes, **config.ini** permissions are restricted to authorized accounts.
• **TLS 1.2** is used for SMTP on both **587 (STARTTLS)** and **465 (SSL/TLS)**.'
}
$Lang['tr'] = @{
    langName = 'Türkçe'
    appSubtitle = 'Ağ hedefleri için anlık izleme ve otomatik e-posta bildirim servisi'
    btnAbout = 'Hakkında'
    btnClose = 'Kapat'
    btnOK = 'Tamam'
    btnCancel = 'İptal'
    btnYes = 'Evet'
    btnNo = 'Hayır'
    errIntegrity = 'NetPulse Monitor.cmd dosyası değiştirilmiş veya bozulmuş görünüyor (SHA-256 doğrulaması başarısız).

Güvenliğiniz için çalıştırma durduruldu. Lütfen temiz bir kopya indirin veya src\build.ps1 ile yeniden derleyin.'
    uacFail = 'NetPulse Monitor uygulamasını çalıştırmak için yönetici (Admin) hakları gereklidir.'
    uiFail = 'Kullanıcı arayüzü kütüphanesi başlatılamadı.'
    cardTargets = 'Hedefler ve alıcılar'
    cardSmtp = 'SMTP ve izleme ayarları'
    lblTargets = 'Hedefler'
    btnImport = 'İçe aktar'
    tipImport = '.txt, .csv veya config.ini dosyasından toplu hedef aktar'
    btnAddTarget = '+ Ekle'
    tipEditTarget = 'Seçili hedef(ler)in yöntemini ve ayarlarını düzenle'
    tipDelTarget = 'Seçili hedef(ler)i listeden sil'
    hintTargets = 'Çift tıkla veya sağ tıkla: yöntem / parametre düzenle'
    lblRecipients = 'Mail gönderilecek adresler (her satıra bir e-posta)'
    lblSender = 'Gönderen e-posta adresi'
    lblSmtpServer = 'SMTP sunucusu'
    lblSmtpPort = 'Port'
    hintSmtpPort = '587 (STARTTLS) veya 465 (SSL/TLS) desteklenir'
    lblSmtpUser = 'SMTP kullanıcı adı'
    lblSmtpPass = 'Şifre veya uygulama şifresi'
    tipShowPass = 'Şifreyi göster / gizle'
    lblInterval = 'Aralık (sn)'
    lblFailThresh = 'Hata eşiği'
    lblCooldown = 'Tekrar (dk)'
    lblSslWarn = 'HTTPS SSL uyarısı (gün kala)'
    btnSave = 'İzlemeyi başlat'
    btnEdit = 'Durdur / Düzenle'
    btnTestMail = 'Test e-maili'
    btnShowLog = 'Günlük'
    btnLiveStatus = 'Canlı durum'
    btnTools = 'Araçlar'
    btnInstallSvc = 'Hizmeti yükle'
    btnUninstallSvc = 'Hizmeti kaldır'
    svcStatusPrefix = 'Servis durumu: {0}'
    svcNotInstalled = 'Kurulu değil'
    svcRunning = 'ÇALIŞIYOR'
    svcStopped = 'DURDURULDU'
    svcStopping = 'Servis durduruluyor...'
    svcInstalling = 'Servis derleniyor ve yükleniyor...'
    svcRemoving = 'Servis kaldırılıyor...'
    svcDesc = 'Hedef cihazları ve internet servislerini eş zamanlı olarak takip eden, kesinti durumunda anlık e-posta bildirimleri gönderen kurumsal izleme hizmetidir.'
    statusIdle = 'Beklemede — canlı izlemeyi başlatın veya hizmeti yükleyin.'
    statusSvcActive = 'Arka plan servisi {0} hedefi aktif olarak izliyor.'
    statusSvcOk = 'Arka plan servisi ({0}/{1} erişilebilir)'
    statusSvcDown = 'Arka plan servisi ({0}/{1} erişilebilir) · Sorunlu: {2}'
    statusMonitoring = 'Canlı izleme ({0}/{1} erişilebilir)'
    statusMonitoringDown = 'Canlı izleme ({0}/{1} erişilebilir) · Sorunlu: {2}'
    statusChecked = 'Son kontrol ({0}/{1} erişilebilir) — izleme beklemede'
    statusCheckedDown = 'Son kontrol ({0}/{1} erişilebilir) · Sorunlu: {2} — izleme beklemede'
    statusNoTargets = 'Yapılandırılmış hedef bulunamadı.'
    statusAllPaused = 'Tüm hedefler geçici olarak duraklatıldı.'
    statusChecking = '{0} hedef kontrol ediliyor...'
    statusSendingTest = 'Test e-postası gönderiliyor...'
    statusLastCheck = 'Son kontrol: {0}'
    tipTheme = 'Koyu / açık temaya geç'
    capSuccess = 'Başarılı'
    capError = 'Hata'
    capWarning = 'Uyarı'
    capConfirm = 'Onay'
    capInfo = 'Bilgi'
    msgConfigSaved = 'Canlı izleme başlatıldı.'
    msgConfigEditing = 'Düzenleme modu aktif.'
    msgInvalidTarget = 'Lütfen en az bir geçerli hedef IP veya domain adresi girin.'
    msgInvalidInterval = 'Kontrol aralığı en az 5 saniye olan bir sayı olmalıdır.'
    msgInvalidFailThresh = 'Hata eşiği 1 ile 100 arasında bir sayı olmalıdır.'
    msgInvalidCooldown = 'Tekrar uyarı süresi 1 ile 1440 dakika arasında olmalıdır.'
    msgInvalidSslDays = 'SSL uyarı eşiği 1 ile 90 gün arasında olmalıdır.'
    msgInvalidPort = 'Port numarası 1 ile 65535 arasında olmalıdır.'
    msgInvalidSmtp = 'Lütfen SMTP sunucusu, port, gönderen, kullanıcı adı ve en az bir alıcı e-posta adresi girin.'
    msgInvalidRecipient = 'Bir veya daha fazla alıcı e-posta adresi geçersiz: {0}'
    msgInvalidSender = 'Gönderen e-posta adresi geçersiz.'
    msgTestMailSuccess = 'Test e-postası başarıyla gönderildi.'
    msgTestMailFail = 'Test e-postası gönderilemedi:

{0}'
    msgSvcInstalled = 'Hizmet başarıyla derlendi, yüklendi ve başlatıldı.'
    msgSvcInstallConfirm = 'Kaydedilmemiş değişiklikler var. Hizmeti yüklemeden önce ayarlar kaydedilsin mi?'
    msgSvcRemoved = 'Hizmet başarıyla durduruldu ve kaldırıldı.'
    msgSvcNotInstalled = 'Hizmet şu anda kurulu değil.'
    msgSvcRemoveConfirm = 'NetPulse Monitor Windows hizmeti durdurulup kaldırılacak. Devam etmek istiyor musunuz?'
    msgSvcNeedConfig = 'Hizmeti yüklemeden önce lütfen geçerli bir yapılandırma kaydedin.'
    msgSvcError = 'Hizmet işlemi başarısız oldu:

{0}'
    logTitle = 'Servis günlüğü'
    logNotFound = 'Günlük dosyası henüz oluşturulmadı (service_log.txt).'
    logEmpty = 'Günlük dosyası şu anda boş.'
    logInfo = 'service_log.txt dosyasından {0} satır gösteriliyor'
    btnRefresh = 'Yenile'
    btnCopyAll = 'Tümünü kopyala'
    btnClearLog = 'Günlüğü temizle'
    btnSaveAs = 'Farklı kaydet...'
    msgCopied = 'Günlük içeriği panoya kopyalandı.'
    msgClearLogConfirm = 'service_log.txt içindeki tüm kayıtlar temizlenecek. Devam etmek istiyor musunuz?'
    msgLogCleared = 'Günlük dosyası başarıyla temizlendi.'
    msgLogSaved = 'Günlük şuraya kaydedildi:
{0}'
    liveTitle = 'Canlı hedef durumu'
    liveSubtitle = 'Yapılandırılmış hedefler için anlık erişilebilirlik kontrolü'
    colAlias = 'Takma ad'
    colMethod = 'Yöntem'
    colHost = 'Hedef'
    colStatus = 'Durum'
    colLatency = 'Gecikme'
    colChecked = 'Son kontrol'
    liveUp = 'ERİŞİLEBİLİR'
    liveDown = 'ERİŞİLEMİYOR'
    livePaused = 'DURAKLATILDI'
    livePending = 'Kontrol ediliyor...'
    liveNoAlias = '—'
    sslDaysShort = '{0}g'
    btnPingNow = 'Şimdi kontrol et'
    liveSummary = '{0} erişilebilir · {1} erişilemiyor · Toplam: {2}  (Son: {3})'
    msgLiveAllOk = 'Tüm hedefler erişilebilir ({0}/{1}).'
    msgLiveSomeDown = '{0}/{1} hedef erişilebilir · {2} hedef erişilemiyor.'
    msgLiveMore = '… ve {0} hedef daha.'
    addTargetTitle = 'Hedef ekle'
    addTargetSub = 'Akıllı otomatik canlılık veya çoklu servis kontrolü seçin'
    addTargetMethod = 'İzleme modu'
    addModeAuto = 'Otomatik (Akıllı)'
    addModeCustom = 'Özel / Çoklu seçim'
    addAutoDesc = 'Önce ICMP Ping dener; kapalıysa 12 yaygın portu (3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100) paralel kontrol eder ve çalışan ilk yöntemi hatırlar (sonraki turlarda port taraması yapmaz; hatırlanan port düşerse otomatik diğerlerine geçer).

Not: Kritik web veya veritabanı servislerinin çökmesini ayrıca izlemek için ''Özel / Çoklu seçim'' kullanın.'
    btnPortProbe = 'Port tara'
    btnPortProbeBusy = 'Taranıyor…'
    btnPortProbeFound = '✓ {0} açık'
    tipPortProbe = 'Girilen hedefte 12 yaygın portu anında tarar ve açık olanları listeler'
    optAllOpenPorts = '★ Tüm açık portlar ({0})'
    msgPortProbeNeedHost = 'Port taramak için önce aşağıya bir IP adresi veya alan adı yazın.'
    msgPortProbeNone = 'Bu hedefte yaygın portlardan (3389, 445, 22, 1433, 3306, 5432, 554, 80, 443, 587, 8080, 9100) hiçbiri açık görünmüyor.'
    msgPortProbeDnsFail = 'Hedef adresi çözümlenemedi. IP adresini veya alan adını kontrol edin.'
    addOptDns = 'DNS sunucusu (UDP 53)'
    tipOptDns = 'IP girilirse o makinenin DNS sunucu hizmetini (UDP 53), alan adı girilirse DNS çözümlemesini test eder'
    addTargetHost = 'IP adresi, alan adı veya URL (ör. 192.168.1.10)'
    addTargetAlias = 'Takma ad (isteğe bağlı)'
    addTargetPreview = 'Önizleme (yukarıya hedef yazdıkça otomatik oluşur):'
    addExamplePrefix = 'Örnek söz dizimi (yukarıya IP veya alan adı yazın):'
    addExampleAlias = 'DNS Server'
    addTargetBtn = 'Listeye ekle'
    msgSelectMethod = 'Lütfen en az bir izleme yöntemi seçin.'
    btnApply = 'Uygula'
    editTargetTitle = 'Hedefi düzenle'
    editTargetSub = 'Seçili hedefin izleme yöntemini, portunu veya takma adını değiştirin'
    bulkEditTitle = 'Seçili hedefleri düzenle ({0} hedef)'
    bulkEditSub = 'Seçilen tüm hedeflere yeni izleme yöntemi uygulayın (takma adlar korunur)'
    bulkActionLabel = 'Uygulama biçimi'
    bulkActionReplace = 'Yöntemi değiştir'
    bulkActionAdd = 'Mevcutlara ekle'
    bulkActionHint = '''Yöntemi değiştir'' seçili satırların yöntemini yeniler. ''Mevcutlara ekle'' eski kontrolleri koruyarak yanına yeni kontrol satırları ekler (ör. Ping yanına DNS).'
    ctxEditTarget = 'Düzenle...'
    ctxPauseTarget = 'Duraklat / Devam et'
    ctxSetAuto = 'Otomatik (Akıllı) yap'
    ctxSetPing = 'ICMP Ping yap'
    ctxSetDns = 'DNS sorgusu yap'
    ctxSetHttps = 'HTTPS yap'
    ctxSetRdp = 'TCP:3389 (RDP) yap'
    ctxSelectAll = 'Tümünü seç'
    ctxDelete = 'Seçileni sil'
    importTitle = 'Dosyadan hedef içe aktar'
    importFilter = 'Hedef dosyaları (*.txt;*.csv;*.ini)|*.txt;*.csv;*.ini|Metin (*.txt)|*.txt|CSV (*.csv)|*.csv|Yapılandırma (*.ini)|*.ini|Tüm dosyalar (*.*)|*.*'
    msgImportEmpty = 'Seçilen dosyada geçerli hedef bulunamadı.'
    msgImportMode = 'Dosyada {0} hedef bulundu (mevcut listede {1} hedef var).

Nasıl aktarmak istersiniz?'
    btnImportAppend = 'Listeye ekle'
    btnImportReplace = 'Değiştir'
    msgImportDone = '{0} hedef başarıyla içeri aktarıldı ve config.ini dosyasına kaydedildi.'
    msgImportDoneNotes = '{0} yeni hedef içeri aktarıldı ({1}) ve config.ini dosyasına kaydedildi.'
    msgImportDupPart = '{0} tekrar atlandı'
    msgImportInvPart = '{0} geçersiz satır atlandı'
    msgImportFail = 'Dosya içeri aktarılamadı:

{0}'
    mnuToolScan = 'Ağ keşfi / Subnet tara...'
    mnuToolStats = 'Uptime istatistikleri...'
    mnuToolSched = 'Bakım saatleri ve günlük özet...'
    mnuToolImport = 'Hedefleri içe aktar...'
    mnuToolExport = 'Hedefleri dışa aktar (.txt / .csv)...'
    exportTitle = 'Hedef listesini dışa aktar'
    exportFilter = 'Metin dosyası (*.txt)|*.txt|CSV tablo (*.csv)|*.csv'
    msgExportDone = '{0} kayıt başarıyla dışa aktarıldı:
{1}'
    scanTitle = 'Ağ keşfi / Subnet tarama'
    scanSub = 'Alt ağdaki ayakta olan cihazları ve açık temel portları keşfedin'
    scanAdapter = 'Ağ adaptörü / Alt ağ (hızlı seçim)'
    scanTargetVlan = 'Kayıtlı hedef VLAN ({0}.x)'
    scanPrefix = 'Alt ağ öneki (ilk 3 oktet)'
    scanStart = 'Başlangıç'
    scanEnd = 'Bitiş'
    scanPorts = 'Temel portları da tara (3389, 445, 22, 443, 80)'
    scanDns = 'Hostname çözümle (DNS)'
    btnScanStart = 'Taramayı başlat'
    btnScanStop = 'Durdur'
    scanColIp = 'IP adresi'
    scanColHost = 'Hostname'
    scanColPorts = 'Açık portlar'
    scanColRec = 'Önerilen'
    scanFoundCount = '{0} cihaz bulundu'
    scanAddAuto = 'Otomatik (Akıllı)'
    scanAddRec = 'Önerilen yöntem'
    scanAddBtn = 'Seçileni listeye ekle'
    msgInvalidSubnet = 'Geçerli bir 3 oktetli alt ağ öneki girin (ör. 192.168.1).'
    msgInvalidRange = 'Başlangıç ve bitiş 1 ile 254 arasında olmalıdır.'
    msgScanSelectOne = 'Lütfen eklenecek en az bir cihaz seçin.'
    msgScanAdded = '{0} yeni cihaz listeye eklendi ({1} zaten mevcut).'
    schedTitle = 'Bakım saatleri ve günlük özet'
    schedSub = 'Sessiz saatleri ve zamanlanmış günlük durum raporunu yapılandırın'
    schedQuietToggle = 'Bakım penceresi (bu saatler arasında uyarı e-postası gönderme)'
    schedStart = 'Başlangıç (SS:DD)'
    schedEnd = 'Bitiş (SS:DD)'
    schedQuietHint = 'Örnek: 03:00 – 03:30 (gece yarısını aşan 23:30 – 01:00 aralığı da desteklenir)'
    schedSumToggle = 'Günlük Uptime özet e-postası gönder'
    schedSumTime = 'Gönderim saati (SS:DD)'
    schedSumHint = 'Windows servisi her gün bu saatte tüm hedeflerin özet tablosunu e-posta ile iletir.'
    msgInvalidTime = 'Saat biçimi SS:DD (00:00 – 23:59) şeklinde olmalıdır.'
    msgSchedUpdated = 'Zamanlama ayarları config.ini dosyasına kaydedildi.'
    statsTitle = 'Uptime istatistikleri'
    statsSub = 'Arka plan servisinin topladığı erişilebilirlik ve gecikme özeti'
    statsColUptime = 'Uptime %'
    statsColOutages = 'Kesinti'
    statsColAvgMs = 'Ort. ms'
    statsColChecks = 'Kontrol'
    statsEmpty = 'Henüz istatistik kaydı yok. Windows servisi çalıştıkça veriler burada birikir.'
    statsSummary = 'Toplam {0} hedef · Ortalama Uptime: {1} · Toplam kesinti: {2}'
    btnSendSummary = 'Özeti şimdi gönder'
    btnExportCsv = 'CSV dışa aktar'
    btnResetStats = 'Sıfırla'
    msgResetStatsConfirm = 'Biriken tüm Uptime istatistikleri sıfırlanacak. Devam etmek istiyor musunuz?'
    msgStatsCleared = 'Uptime istatistikleri sıfırlandı.'
    msgSummarySent = 'Uptime özet e-postası başarıyla gönderildi.'
    msgConfigSaveFail = 'config.ini dosyası kaydedilemedi:

{0}'
    msgPassDecryptWarn = 'config.ini içindeki şifreli SMTP parolası bu bilgisayarda çözülemedi (farklı bir makinede şifrelenmiş olabilir).

E-posta bildirimlerinin çalışması için lütfen SMTP parolanızı yeniden girin. Siz yeni parola girene kadar mevcut kayıt silinmeyecektir.'
    aboutTitle = 'NetPulse Monitor Hakkında'
    aboutBy = 'Abdullah ERTÜRK tarafından kodlanmıştır'
    aboutHelp = '## Genel Bakış
Sunucuları, ağ cihazlarını, TCP portlarını, web sitelerini ve DNS sunucularını hedef cihaza hiçbir yazılım kurmadan izler; kesinti, düzelme ve SSL bitiş durumlarında HTML e-posta bildirimi gönderir.

## Desteklenen İzleme Yöntemleri ve Takma Ad
Her satıra farklı bir izleme yöntemi ekleyebilir veya **+ Hedef ekle** penceresinden **Otomatik (Akıllı)** ya da **Çoklu seçim** yapabilirsiniz:
  auto://192.168.1.10 - Akıllı Canlılık (Ping veya 3389/22/443/80/445)
  192.168.1.10 - Ana Sunucu (ICMP Ping)
  192.168.1.10:3389 - DNS Server RDP (TCP Port)
  https://ornek.edu.tr - Web Portalı (HTTP/S + SSL)
  dns://192.168.1.2 - İç DNS Sunucu
Ayırıcı olarak **-**, **|** veya **#** kullanabilirsiniz (tire içeren alan adları için **boşluk - boşluk** yazın). **auto://** modu çalışan ilk portu önbelleğe aldığı için port tarama alarmı üretmez.

## Uyarı Kuralları (Windows Hizmeti)
• Hedefler belirlenen **aralıkta** (en az 5 sn) paralel olarak kontrol edilir.
• Belirlenen **hata eşiğine** ulaşıldığında **KESİNTİ** alarm e-postası gönderilir.
• Aynı hedef için tekrar uyarılar **tekrar süresi** kadar beklenerek gönderilir.
• Kesintideki hedef yeniden yanıt verdiğinde **DÜZELME** e-postası otomatik olarak iletilir.
• **HTTPS SSL uyarısı** açıksa, sertifika bitişine belirlenen gün kala günde 1 kez uyarı gönderilir.

## Güvenlik
• SMTP şifreleri **Windows DPAPI** (LocalMachine kapsamı) ile şifrelenir.
• NTFS disklerde **config.ini** erişim izinleri yalnızca yetkili hesaplarla sınırlandırılır.
• SMTP için hem **587 (STARTTLS)** hem **465 (SSL/TLS)** üzerinde **TLS 1.2** kullanılır.'
}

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
        'turkish' { if ($Lang.ContainsKey('tr')) { return 'tr' } }
        'türkçe'  { if ($Lang.ContainsKey('tr')) { return 'tr' } }
        'english' { if ($Lang.ContainsKey('en')) { return 'en' } }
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
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Net;
using System.Net.Mail;
using System.Net.NetworkInformation;
using System.Net.Security;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Security.Authentication;
using System.Security.Cryptography.X509Certificates;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace PMUI
{
    // WinBoot Studio-inspired colours, fonts, and DPI-scaled design-unit helpers
    public static class Theme
    {
        public static Color Bg = Color.FromArgb(16, 18, 26);
        public static Color CardLine = Color.FromArgb(58, 255, 255, 255);
        public static Color Field = Color.FromArgb(18, 20, 29);
        public static Color FieldLine = Color.FromArgb(64, 70, 92);
        public static Color Text = Color.FromArgb(236, 239, 247);
        public static Color Dim = Color.FromArgb(146, 154, 174);
        public static Color Accent = Color.FromArgb(99, 102, 241);
        public static Color AccentHi = Color.FromArgb(129, 140, 248);
        public static Color Accent2 = Color.FromArgb(56, 189, 248);
        public static Color Danger = Color.FromArgb(248, 113, 113);
        public static Color Warn = Color.FromArgb(251, 191, 36);
        public static Color Ok = Color.FromArgb(74, 222, 128);
        public static Color MenuBack = Color.FromArgb(30, 33, 46);
        public static Color Disabled = Color.FromArgb(100, 106, 124);
        public static Color SubText, BtnFill, BtnHot, BtnDown, BtnOff, FieldOff, FieldHot,
            SegOff, SegOffText, ToggleOff,
            CardFill, CardSheenTop, CardSheenBottom, BackTop, BackBottom, GlowA, GlowB,
            MenuLine, MenuSel, PrimaryEnd, ListHeader, ListAlt;
        public static bool Light;

        static Theme() { SetPalette(false); }

        public static void SetPalette(bool light)
        {
            Light = light;
            if (!light)
            {
                Bg = Color.FromArgb(16, 18, 26); CardLine = Color.FromArgb(58, 255, 255, 255);
                Field = Color.FromArgb(18, 20, 29); FieldLine = Color.FromArgb(64, 70, 92);
                Text = Color.FromArgb(236, 239, 247); Dim = Color.FromArgb(146, 154, 174);
                Accent = Color.FromArgb(99, 102, 241); AccentHi = Color.FromArgb(129, 140, 248); Accent2 = Color.FromArgb(56, 189, 248);
                Danger = Color.FromArgb(248, 113, 113); Warn = Color.FromArgb(251, 191, 36); Ok = Color.FromArgb(74, 222, 128);
                MenuBack = Color.FromArgb(30, 33, 46); Disabled = Color.FromArgb(100, 106, 124);
                SubText = Color.FromArgb(200, 206, 222);
                BtnFill = Color.FromArgb(34, 38, 53); BtnHot = Color.FromArgb(44, 49, 67); BtnDown = Color.FromArgb(52, 57, 76); BtnOff = Color.FromArgb(40, 44, 58);
                FieldOff = Color.FromArgb(26, 29, 40); FieldHot = Color.FromArgb(24, 27, 38);
                SegOff = Color.FromArgb(52, 56, 74); SegOffText = Color.FromArgb(170, 176, 194); ToggleOff = Color.FromArgb(70, 74, 96);
                CardFill = Color.FromArgb(150, 14, 16, 26); CardSheenTop = Color.FromArgb(40, 255, 255, 255); CardSheenBottom = Color.FromArgb(6, 255, 255, 255);
                BackTop = Color.FromArgb(26, 28, 58); BackBottom = Color.FromArgb(11, 13, 22);
                GlowA = Color.FromArgb(80, 99, 102, 241); GlowB = Color.FromArgb(60, 56, 189, 248);
                MenuLine = Color.FromArgb(70, 76, 98); MenuSel = Color.FromArgb(62, 68, 104); PrimaryEnd = Color.FromArgb(79, 140, 245);
                ListHeader = Color.FromArgb(28, 32, 46); ListAlt = Color.FromArgb(22, 25, 36);
            }
            else
            {
                Bg = Color.FromArgb(241, 243, 248); CardLine = Color.FromArgb(214, 219, 232);
                Field = Color.FromArgb(255, 255, 255); FieldLine = Color.FromArgb(200, 206, 222);
                Text = Color.FromArgb(24, 27, 38); Dim = Color.FromArgb(98, 106, 126);
                Accent = Color.FromArgb(99, 102, 241); AccentHi = Color.FromArgb(79, 70, 229); Accent2 = Color.FromArgb(2, 132, 199);
                Danger = Color.FromArgb(220, 38, 38); Warn = Color.FromArgb(180, 83, 9); Ok = Color.FromArgb(21, 128, 61);
                MenuBack = Color.FromArgb(255, 255, 255); Disabled = Color.FromArgb(160, 166, 182);
                SubText = Color.FromArgb(78, 86, 108);
                BtnFill = Color.FromArgb(255, 255, 255); BtnHot = Color.FromArgb(238, 240, 251); BtnDown = Color.FromArgb(224, 228, 246); BtnOff = Color.FromArgb(232, 234, 240);
                FieldOff = Color.FromArgb(238, 240, 245); FieldHot = Color.FromArgb(246, 247, 253);
                SegOff = Color.FromArgb(214, 218, 230); SegOffText = Color.FromArgb(108, 114, 134); ToggleOff = Color.FromArgb(188, 193, 210);
                CardFill = Color.FromArgb(190, 255, 255, 255); CardSheenTop = Color.FromArgb(70, 255, 255, 255); CardSheenBottom = Color.FromArgb(0, 255, 255, 255);
                BackTop = Color.FromArgb(232, 234, 252); BackBottom = Color.FromArgb(246, 247, 251);
                GlowA = Color.FromArgb(55, 99, 102, 241); GlowB = Color.FromArgb(45, 56, 189, 248);
                MenuLine = Color.FromArgb(210, 214, 226); MenuSel = Color.FromArgb(228, 231, 251); PrimaryEnd = Color.FromArgb(79, 140, 245);
                ListHeader = Color.FromArgb(236, 239, 247); ListAlt = Color.FromArgb(247, 248, 252);
            }
        }

        private static Color[] Named()
        {
            return new Color[] { Bg, CardLine, Field, FieldLine, Text, Dim, Accent, AccentHi, Accent2, Danger, Warn, Ok, MenuBack, Disabled, FieldOff, ListHeader, ListAlt };
        }

        public static void Switch(bool light, Control[] roots)
        {
            Color[] before = Named();
            SetPalette(light);
            Color[] after = Named();
            Dictionary<int, Color> map = new Dictionary<int, Color>();
            for (int i = 0; i < before.Length; i++) if (!map.ContainsKey(before[i].ToArgb())) map[before[i].ToArgb()] = after[i];
            foreach (Control c in roots)
            {
                if (c == null) continue;
                Recolor(c, map);
                c.Invalidate(true);
                ToolStrip ts = c as ToolStrip;
                if (ts != null) foreach (ToolStripItem it in ts.Items) it.ForeColor = Swap(it.ForeColor, map);
                Form f = c as Form;
                if (f != null && f.IsHandleCreated) Glass.Refresh(f);
            }
        }

        private static Color Swap(Color c, Dictionary<int, Color> map)
        {
            if (c.A == 0) return c;
            Color n;
            return map.TryGetValue(c.ToArgb(), out n) ? n : c;
        }

        private static void Recolor(Control c, Dictionary<int, Color> map)
        {
            c.BackColor = Swap(c.BackColor, map);
            c.ForeColor = Swap(c.ForeColor, map);
            Field fld = c as Field;
            if (fld != null) { fld.RefreshColors(); return; }
            TargetEditorView tev = c as TargetEditorView;
            if (tev != null) { tev.RefreshColors(); return; }
            LinkLabel ll = c as LinkLabel;
            if (ll != null) { ll.LinkColor = Swap(ll.LinkColor, map); ll.ActiveLinkColor = Swap(ll.ActiveLinkColor, map); ll.VisitedLinkColor = Swap(ll.VisitedLinkColor, map); }
            if (c is RichTextBox || c is TextBox || c is ListView) Glass.Scroll(c);
            foreach (Control k in c.Controls) Recolor(k, map);
        }

        public const float K = 0.92f;
        public static float F = 1f;
        public static float KF = 1f;
        public static Font Body, Small, Bold, Head, Title, Sub, Icon, IconSmall, Mono;

        [DllImport("user32.dll")] private static extern bool SetProcessDPIAware();
        [DllImport("shell32.dll")] private static extern int SetCurrentProcessExplicitAppUserModelID([MarshalAs(UnmanagedType.LPWStr)] string id);

        public static void Init(int designW, int designH)
        {
            try { SetProcessDPIAware(); } catch { }
            try { SetCurrentProcessExplicitAppUserModelID("AbdullahErturk.NetPulseMonitor"); } catch { }
            float dpi = 1f;
            try { using (Graphics g = Graphics.FromHwnd(IntPtr.Zero)) dpi = g.DpiX / 96f; } catch { }
            F = dpi * K;
            try
            {
                Rectangle wa = Screen.PrimaryScreen.WorkingArea;
                int chrome = SystemInformation.CaptionHeight + SystemInformation.FrameBorderSize.Height * 2 + 24;
                float fitH = (wa.Height - chrome) / (float)designH;
                float fitW = (wa.Width - 24) / (float)designW;
                if (fitH < F) F = fitH;
                if (fitW < F) F = fitW;
            }
            catch { }
            if (F < 0.6f) F = 0.6f;
            KF = F / dpi;
            Body = Make("Segoe UI", 9.5f * KF, FontStyle.Regular);
            Small = Make("Segoe UI", 8.5f * KF, FontStyle.Regular);
            Bold = Make("Segoe UI Semibold", 9.5f * KF, FontStyle.Regular);
            Head = Make("Segoe UI Semibold", 10.5f * KF, FontStyle.Regular);
            Title = Make("Segoe UI Semibold", 16f * KF, FontStyle.Regular);
            Sub = Make("Segoe UI", 10f * KF, FontStyle.Regular);
            Icon = Make("Segoe MDL2 Assets", 11f * KF, FontStyle.Regular);
            IconSmall = Make("Segoe MDL2 Assets", 7.5f * KF, FontStyle.Regular);
            Mono = Make("Consolas", 9f * KF, FontStyle.Regular);
        }

        public static int Px(double v) { return (int)Math.Round(v * F); }
        public static void Place(Control c, int x, int y, int w, int h) { c.SetBounds(Px(x), Px(y), Px(w), Px(h)); }

        private static Font Make(string name, float size, FontStyle st)
        {
            try { return new Font(name, size, st); }
            catch { return new Font(SystemFonts.DefaultFont.FontFamily, size, st); }
        }

        public static GraphicsPath Round(Rectangle r, int radius)
        {
            GraphicsPath p = new GraphicsPath();
            int d = radius * 2;
            if (d > r.Height) d = r.Height;
            if (d > r.Width) d = r.Width;
            if (d < 2) { p.AddRectangle(r); return p; }
            p.AddArc(r.X, r.Y, d, d, 180, 90);
            p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
            p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            p.CloseFigure();
            return p;
        }

        public const TextFormatFlags Center = TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
        public const TextFormatFlags LeftLine = TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
        public const TextFormatFlags RightLine = TextFormatFlags.Right | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
    }

    public static class Backdrop
    {
        public static void Draw(Graphics g, Rectangle r)
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(r.X, r.Y, Math.Max(2, r.Width), Math.Max(2, r.Height)),
                Theme.BackTop, Theme.BackBottom, 65f))
                g.FillRectangle(b, r);
            Glow(g, new Point(r.Right - Theme.Px(40), r.Y + Theme.Px(30)), Theme.Px(330), Theme.GlowA);
            Glow(g, new Point(r.X + Theme.Px(30), r.Bottom - Theme.Px(20)), Theme.Px(300), Theme.GlowB);
        }

        private static void Glow(Graphics g, Point c, int radius, Color col)
        {
            using (GraphicsPath p = new GraphicsPath())
            {
                p.AddEllipse(c.X - radius, c.Y - radius, radius * 2, radius * 2);
                using (PathGradientBrush b = new PathGradientBrush(p))
                {
                    b.CenterColor = col;
                    b.SurroundColors = new Color[] { Color.FromArgb(0, col) };
                    g.FillPath(b, p);
                }
            }
        }
    }

    public static class Glass
    {
        [DllImport("dwmapi.dll")] private static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int v, int size);
        [DllImport("uxtheme.dll", CharSet = CharSet.Unicode)] private static extern int SetWindowTheme(IntPtr h, string app, string id);
        [DllImport("user32.dll")] private static extern IntPtr SendMessage(IntPtr h, int msg, IntPtr w, IntPtr l);
        [DllImport("user32.dll")] private static extern IntPtr GetForegroundWindow();

        public static void DarkScroll(Control c)
        {
            c.HandleCreated += delegate { Scroll(c); };
            if (c.IsHandleCreated) Scroll(c);
        }

        public static void Scroll(Control c)
        {
            if (!c.IsHandleCreated) return;
            try { SetWindowTheme(c.Handle, Theme.Light ? "Explorer" : "DarkMode_Explorer", null); } catch { }
        }

        public static void Apply(IntPtr h)
        {
            try
            {
                Version v = Environment.OSVersion.Version;
                if (v.Major < 10) return;
                int dark = Theme.Light ? 0 : 1;
                if (DwmSetWindowAttribute(h, 20, ref dark, 4) != 0) DwmSetWindowAttribute(h, 19, ref dark, 4);
                if (v.Build >= 22621) { int t = 3; DwmSetWindowAttribute(h, 38, ref t, 4); }
            }
            catch { }
        }

        public static void Refresh(Form f)
        {
            Apply(f.Handle);
            try
            {
                bool active = GetForegroundWindow() == f.Handle;
                SendMessage(f.Handle, 0x0086, new IntPtr(active ? 0 : 1), IntPtr.Zero);
                SendMessage(f.Handle, 0x0086, new IntPtr(active ? 1 : 0), IntPtr.Zero);
            }
            catch { }
        }
    }

    // Window icon: gradient tile with a heartbeat / network pulse waveform
    public static class AppIcon
    {
        [DllImport("user32.dll")] private static extern IntPtr SendMessage(IntPtr h, int msg, IntPtr w, IntPtr l);
        private static IntPtr small = IntPtr.Zero, big = IntPtr.Zero;

        public static void DrawTile(Graphics g, Rectangle r)
        {
            GraphicsState st = g.Save();
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TranslateTransform(r.X, r.Y);
            g.ScaleTransform(r.Width / 28f, r.Height / 28f);
            Rectangle tile = new Rectangle(0, 0, 28, 28);
            using (GraphicsPath p = Theme.Round(tile, 8))
            using (LinearGradientBrush b = new LinearGradientBrush(tile, Theme.Accent, Theme.Accent2, 45f))
                g.FillPath(b, p);
            using (Pen pen = new Pen(Color.White, 2.0f))
            {
                pen.LineJoin = LineJoin.Round;
                pen.StartCap = LineCap.Round;
                pen.EndCap = LineCap.Round;
                PointF[] wave = new PointF[]
                {
                    new PointF(3.5f, 15.0f),
                    new PointF(8.2f, 15.0f),
                    new PointF(11.0f, 7.2f),
                    new PointF(14.5f, 20.8f),
                    new PointF(17.8f, 11.8f),
                    new PointF(20.0f, 15.0f),
                    new PointF(24.5f, 15.0f)
                };
                g.DrawLines(pen, wave);
            }
            using (SolidBrush w = new SolidBrush(Color.FromArgb(220, 255, 255, 255)))
                g.FillEllipse(w, 22.4f, 13.0f, 3.8f, 3.8f);
            g.Restore(st);
        }

        private static IntPtr Make(int px)
        {
            using (Bitmap bmp = new Bitmap(px, px, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(bmp)) { g.Clear(Color.Transparent); DrawTile(g, new Rectangle(0, 0, px, px)); }
                return bmp.GetHicon();
            }
        }

        public static void Apply(Form f)
        {
            try
            {
                if (small == IntPtr.Zero) small = Make(Math.Max(16, SystemInformation.SmallIconSize.Width));
                if (big == IntPtr.Zero) big = Make(Math.Max(32, SystemInformation.IconSize.Width));
                f.Icon = Icon.FromHandle(big);
                SendMessage(f.Handle, 0x80, IntPtr.Zero, small);
                SendMessage(f.Handle, 0x80, new IntPtr(1), big);
            }
            catch { }
        }
    }

    public class DarkColors : ProfessionalColorTable
    {
        public override Color ToolStripDropDownBackground { get { return Theme.MenuBack; } }
        public override Color ImageMarginGradientBegin { get { return Theme.MenuBack; } }
        public override Color ImageMarginGradientMiddle { get { return Theme.MenuBack; } }
        public override Color ImageMarginGradientEnd { get { return Theme.MenuBack; } }
        public override Color MenuBorder { get { return Theme.MenuLine; } }
        public override Color MenuItemBorder { get { return Theme.AccentHi; } }
        public override Color MenuItemSelected { get { return Theme.MenuSel; } }
        public override Color MenuItemSelectedGradientBegin { get { return Theme.MenuSel; } }
        public override Color MenuItemSelectedGradientEnd { get { return Theme.MenuSel; } }
        public override Color CheckBackground { get { return Theme.Accent; } }
        public override Color CheckSelectedBackground { get { return Theme.Accent; } }
        public override Color CheckPressedBackground { get { return Theme.Accent; } }
        public override Color SeparatorDark { get { return Theme.MenuLine; } }
        public override Color SeparatorLight { get { return Theme.MenuBack; } }

        public static ContextMenuStrip NewMenu()
        {
            ContextMenuStrip m = new ContextMenuStrip();
            m.Renderer = new ToolStripProfessionalRenderer(new DarkColors());
            m.BackColor = Theme.MenuBack;
            m.ForeColor = Theme.Text;
            m.Font = Theme.Body;
            m.ShowImageMargin = false;
            m.ShowCheckMargin = true;
            return m;
        }
    }

    public class AppForm : Form
    {
        private string title = "", subtitle = "";
        public bool Header = true;
        public int SubtitleRight = 0;

        public AppForm()
        {
            Font = Theme.Body;
            ForeColor = Theme.Text;
            BackColor = Theme.Bg;
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            AutoScaleMode = AutoScaleMode.None;
            DoubleBuffered = true;
            KeyPreview = true;
            SetStyle(ControlStyles.ResizeRedraw, true);
        }

        public string Title { get { return title; } set { title = value ?? ""; Invalidate(); } }
        public string Subtitle { get { return subtitle; } set { subtitle = value ?? ""; Invalidate(); } }

        public void SetDesignSize(int w, int h) { ClientSize = new Size(Theme.Px(w), Theme.Px(h)); }

        protected override void OnHandleCreated(EventArgs e)
        {
            base.OnHandleCreated(e);
            Glass.Apply(Handle);
            AppIcon.Apply(this);
        }

        protected override void OnShown(EventArgs e)
        {
            base.OnShown(e);
            AppIcon.Apply(this);
            try { TopMost = true; TopMost = false; Activate(); } catch { }
        }

        protected override void OnPaintBackground(PaintEventArgs e) { Backdrop.Draw(e.Graphics, ClientRectangle); }

        protected override void OnPaint(PaintEventArgs e)
        {
            base.OnPaint(e);
            if (!Header) return;
            Graphics g = e.Graphics;
            AppIcon.DrawTile(g, new Rectangle(Theme.Px(22), Theme.Px(22), Theme.Px(32), Theme.Px(32)));
            int right = SubtitleRight > 0 ? Theme.Px(SubtitleRight) : ClientSize.Width - Theme.Px(20);
            int x = Theme.Px(66);
            TextRenderer.DrawText(g, title, Theme.Title, new Rectangle(x, Theme.Px(12), Math.Max(10, right - x), Theme.Px(32)), Theme.Text, Theme.LeftLine);
            TextRenderer.DrawText(g, subtitle, Theme.Sub, new Rectangle(x + Theme.Px(2), Theme.Px(42), Math.Max(10, right - x), Theme.Px(22)), Theme.SubText, Theme.LeftLine);
        }
    }

    public class Card : Panel
    {
        private string title = "";
        public Card()
        {
            SetStyle(ControlStyles.SupportsTransparentBackColor | ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
            BackColor = Color.Transparent;
            ForeColor = Theme.Text;
            Font = Theme.Body;
        }
        public string Title { get { return title; } set { title = value ?? ""; Invalidate(); } }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (GraphicsPath p = Theme.Round(r, Theme.Px(14)))
            {
                using (SolidBrush b = new SolidBrush(Theme.CardFill)) g.FillPath(b, p);
                using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)),
                    Theme.CardSheenTop, Theme.CardSheenBottom, 90f))
                    g.FillPath(b, p);
                using (Pen pen = new Pen(Theme.CardLine)) g.DrawPath(pen, p);
            }
            if (title.Length > 0)
            {
                Rectangle pill = new Rectangle(Theme.Px(18), Theme.Px(16), Math.Max(2, Theme.Px(4)), Theme.Px(16));
                using (GraphicsPath p = Theme.Round(pill, Math.Max(1, pill.Width / 2)))
                using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(pill.X, pill.Y, pill.Width, pill.Height + 1), Theme.Accent2, Theme.Accent, 90f))
                    g.FillPath(b, p);
                TextRenderer.DrawText(g, title, Theme.Head, new Rectangle(Theme.Px(30), Theme.Px(12), Width - Theme.Px(44), Theme.Px(24)), Theme.Text, Theme.LeftLine);
            }
        }
    }

    public class FlatButton : Control
    {
        private bool hot, down, primary, danger;
        public FlatButton()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.Selectable | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
            Font = Theme.Bold;
            Cursor = Cursors.Hand;
            TabStop = true;
        }
        public bool Primary { get { return primary; } set { primary = value; Invalidate(); } }
        public bool Danger { get { return danger; } set { danger = value; Invalidate(); } }

        protected override void OnTextChanged(EventArgs e) { Invalidate(); base.OnTextChanged(e); }
        protected override void OnMouseEnter(EventArgs e) { hot = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hot = false; down = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnMouseDown(MouseEventArgs e) { if (e.Button == MouseButtons.Left) { down = true; Focus(); Invalidate(); } base.OnMouseDown(e); }
        protected override void OnMouseUp(MouseEventArgs e) { down = false; Invalidate(); base.OnMouseUp(e); }
        protected override void OnKeyDown(KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Space || e.KeyCode == Keys.Enter) { OnClick(EventArgs.Empty); e.Handled = true; }
            base.OnKeyDown(e);
        }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnGotFocus(EventArgs e) { Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { Invalidate(); base.OnLostFocus(e); }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            Color fill, line, fore;
            if (!Enabled) { fill = Theme.BtnOff; line = fill; fore = Theme.Disabled; }
            else if (primary) { fill = down ? Theme.Accent : (hot ? Theme.AccentHi : Theme.Accent); line = Theme.AccentHi; fore = Color.White; }
            else if (danger)
            {
                fill = down ? Color.FromArgb(65, Theme.Danger) : (hot ? Color.FromArgb(40, Theme.Danger) : Theme.BtnFill);
                line = hot ? Theme.Danger : Color.FromArgb(120, Theme.Danger);
                fore = Theme.Danger;
            }
            else
            {
                fill = down ? Theme.BtnDown : (hot ? Theme.BtnHot : Theme.BtnFill);
                line = Theme.CardLine; fore = Theme.Text;
            }
            using (GraphicsPath p = Theme.Round(r, Theme.Px(9)))
            {
                if (primary && Enabled)
                {
                    using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)),
                        down ? Theme.Accent : (hot ? Theme.AccentHi : Theme.Accent), Theme.PrimaryEnd, 0f))
                        g.FillPath(b, p);
                }
                else using (SolidBrush b = new SolidBrush(fill)) g.FillPath(b, p);
                using (Pen pen = new Pen(Focused ? Theme.Accent2 : line)) g.DrawPath(pen, p);
            }
            TextRenderer.DrawText(g, Text, Font, new Rectangle(0, 0, Width, Height), fore, Theme.Center);
        }
    }

    public class Field : Control
    {
        public TextBox Box;
        private bool focus;
        public Field()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
            Box = new TextBox();
            Box.BorderStyle = BorderStyle.None;
            Box.BackColor = Theme.Field;
            Box.ForeColor = Theme.Text;
            Box.Font = Theme.Body;
            Box.GotFocus += delegate { focus = true; Invalidate(); };
            Box.LostFocus += delegate { focus = false; Invalidate(); };
            Controls.Add(Box);
        }

        public override string Text { get { return Box.Text; } set { Box.Text = value; } }
        public char PasswordChar { get { return Box.PasswordChar; } set { Box.PasswordChar = value; } }
        public int MaxLength { get { return Box.MaxLength; } set { Box.MaxLength = value; } }

        public bool ReadOnly
        {
            get { return Box.ReadOnly; }
            set { Box.ReadOnly = value; RefreshColors(); Invalidate(); }
        }

        public bool Multiline
        {
            get { return Box.Multiline; }
            set
            {
                Box.Multiline = value;
                Box.AcceptsReturn = value;
                Box.WordWrap = false;
                Box.ScrollBars = value ? ScrollBars.Vertical : ScrollBars.None;
                if (value) Glass.DarkScroll(Box);
                PerformLayout();
            }
        }

        public void RefreshColors()
        {
            bool dimBg = !Enabled || Box.ReadOnly;
            Box.BackColor = dimBg ? Theme.FieldOff : Theme.Field;
            Box.ForeColor = Enabled ? Theme.Text : Theme.Disabled;
            Glass.Scroll(Box);
        }

        protected override void OnLayout(LayoutEventArgs e)
        {
            if (Box.Multiline) Box.SetBounds(Theme.Px(10), Theme.Px(7), Math.Max(10, Width - Theme.Px(16)), Math.Max(10, Height - Theme.Px(14)));
            else
            {
                int h = Box.PreferredHeight;
                Box.SetBounds(Theme.Px(12), (Height - h) / 2, Math.Max(10, Width - Theme.Px(24)), h);
            }
            base.OnLayout(e);
        }

        protected override void OnEnabledChanged(EventArgs e)
        {
            Box.Enabled = Enabled;
            RefreshColors();
            Invalidate();
            base.OnEnabledChanged(e);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            bool dimBg = !Enabled || Box.ReadOnly;
            using (GraphicsPath p = Theme.Round(r, Theme.Px(8)))
            {
                using (SolidBrush b = new SolidBrush(dimBg ? Theme.FieldOff : Theme.Field)) e.Graphics.FillPath(b, p);
                using (Pen pen = new Pen(focus && !Box.ReadOnly ? Theme.AccentHi : Theme.FieldLine, focus && !Box.ReadOnly ? 1.6f : 1f)) e.Graphics.DrawPath(pen, p);
            }
        }
    }

    public class StatusDot : Control
    {
        private int state; // 0 = neutral/dim, 1 = ok (green), 2 = error (red), 3 = warn (amber)
        public StatusDot()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
        }
        public int State { get { return state; } set { if (state == value) return; state = value; Invalidate(); } }
        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Color c = state == 1 ? Theme.Ok : (state == 2 ? Theme.Danger : (state == 3 ? Theme.Warn : Theme.Dim));
            int s = Math.Min(Width, Height) - 2;
            if (s < 4) s = 4;
            int x = (Width - s) / 2, y = (Height - s) / 2;
            using (SolidBrush halo = new SolidBrush(Color.FromArgb(60, c))) g.FillEllipse(halo, x - 1, y - 1, s + 2, s + 2);
            int inner = Math.Max(4, s - 4);
            using (SolidBrush core = new SolidBrush(c)) g.FillEllipse(core, (Width - inner) / 2, (Height - inner) / 2, inner, inner);
        }
    }

    public class GlowBar : Control
    {
        private double val;
        private bool marquee, error, okMode, splitMode;
        private int offset;
        private System.Windows.Forms.Timer timer;

        public GlowBar()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
            timer = new System.Windows.Forms.Timer();
            timer.Interval = 30;
            timer.Tick += delegate { offset += Math.Max(2, Width / 90); Invalidate(); };
        }

        public double Value { get { return val; } set { val = Math.Max(0, Math.Min(100, value)); Invalidate(); } }
        public bool Error { get { return error; } set { error = value; Invalidate(); } }
        public bool OkMode { get { return okMode; } set { okMode = value; Invalidate(); } }
        public bool SplitMode { get { return splitMode; } set { splitMode = value; Invalidate(); } }
        public bool Marquee
        {
            get { return marquee; }
            set { if (marquee == value) return; marquee = value; if (value) timer.Start(); else timer.Stop(); Invalidate(); }
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing && timer != null) { timer.Stop(); timer.Dispose(); timer = null; }
            base.Dispose(disposing);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (GraphicsPath track = Theme.Round(r, r.Height / 2))
            {
                using (SolidBrush b = new SolidBrush(Theme.Field)) g.FillPath(b, track);

                if (!marquee && splitMode)
                {
                    g.SetClip(track);
                    int okW = (int)Math.Round(Width * val / 100.0);
                    int gap = (okW > 0 && okW < Width) ? Math.Max(2, Theme.Px(2)) : 0;
                    if (okW > 0)
                    {
                        Rectangle okR = new Rectangle(0, 0, Math.Max(1, okW - gap / 2), Height);
                        using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)), Theme.Ok, Theme.Accent2, 0f))
                            g.FillRectangle(b, okR);
                    }
                    int errX = okW + (gap - gap / 2);
                    if (errX < Width)
                    {
                        Rectangle errR = new Rectangle(errX, 0, Math.Max(1, Width - errX), Height);
                        using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)), Theme.Danger, Color.FromArgb(251, 146, 60), 0f))
                            g.FillRectangle(b, errR);
                    }
                    g.ResetClip();
                    return;
                }

                Color c1 = error ? Theme.Danger : (okMode ? Theme.Ok : Theme.Accent);
                Color c2 = error ? Color.FromArgb(251, 146, 60) : (okMode ? Theme.Accent2 : Theme.Accent2);
                Rectangle f;
                if (marquee)
                {
                    int w = Math.Max(r.Height, Width / 4);
                    int x = (offset % (Width + w)) - w;
                    f = new Rectangle(x, 0, w, r.Height);
                }
                else
                {
                    int w = (int)((Width - 1) * val / 100.0);
                    if (w > 0 && w < r.Height) w = r.Height;
                    if (w <= 0) return;
                    f = new Rectangle(0, 0, w, r.Height);
                }
                g.SetClip(track);
                using (GraphicsPath p = Theme.Round(f, f.Height / 2))
                using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)), c1, c2, 0f))
                    g.FillPath(b, p);
                g.ResetClip();
            }
        }
    }

    public class Badge : Control
    {
        public int Kind; // 0 = info, 1 = warn, 2 = error, 3 = question, 4 = success
        public Badge()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
        }
        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Color c = Kind == 2 ? Theme.Danger : (Kind == 1 ? Theme.Warn : (Kind == 4 ? Theme.Ok : (Kind == 3 ? Theme.AccentHi : Theme.Accent2)));
            string glyph = Kind == 2 ? "\uE711" : (Kind == 1 ? "\uE7BA" : (Kind == 4 ? "\uE73E" : (Kind == 3 ? "\uE9CE" : "\uE946")));
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (SolidBrush b = new SolidBrush(Color.FromArgb(48, c))) g.FillEllipse(b, r);
            using (Pen p = new Pen(c, 1.5f)) g.DrawEllipse(p, r);
            TextRenderer.DrawText(g, glyph, Theme.Icon, r, c, Theme.Center);
        }
    }

    public static class Dialogs
    {
        public static int Msg(IWin32Window owner, string title, string text, string[] buttons, int primary, int kind, int cancelIndex)
        {
            AppForm d = new AppForm();
            d.Header = false;
            d.Text = title;
            d.ShowInTaskbar = owner == null;
            d.MinimizeBox = false;
            d.StartPosition = owner == null ? FormStartPosition.CenterScreen : FormStartPosition.CenterParent;
            int W = 490;
            Size sz = TextRenderer.MeasureText(text, Theme.Body, new Size(Theme.Px(W - 104), 4000), TextFormatFlags.WordBreak | TextFormatFlags.NoPrefix);
            int th = Math.Max(Theme.Px(44), sz.Height + Theme.Px(8));
            Badge bd = new Badge(); bd.Kind = kind;
            bd.SetBounds(Theme.Px(24), Theme.Px(24), Theme.Px(40), Theme.Px(40));
            d.Controls.Add(bd);
            Label l = new Label();
            l.UseMnemonic = false;
            l.BackColor = Color.Transparent; l.ForeColor = Theme.Text; l.Font = Theme.Body;
            l.Text = text;
            l.SetBounds(Theme.Px(80), Theme.Px(24), Theme.Px(W - 104), th);
            d.Controls.Add(l);
            int by = Theme.Px(24) + Math.Max(th, Theme.Px(40)) + Theme.Px(24);
            int result = cancelIndex;
            int bw = Theme.Px(120), gap = Theme.Px(8);
            int x = Theme.Px(W - 24);
            FlatButton first = null;
            for (int i = buttons.Length - 1; i >= 0; i--)
            {
                FlatButton b = new FlatButton();
                b.Text = buttons[i];
                b.Primary = i == primary;
                x -= bw;
                b.SetBounds(x, by, bw, Theme.Px(36));
                x -= gap;
                int idx = i;
                b.Click += delegate { result = idx; d.Close(); };
                d.Controls.Add(b);
                if (i == primary) first = b;
            }
            d.ClientSize = new Size(Theme.Px(W), by + Theme.Px(36) + Theme.Px(20));
            d.KeyDown += delegate(object s, KeyEventArgs e)
            {
                if (e.KeyCode == Keys.Escape) { result = cancelIndex; d.Close(); }
            };
            d.Shown += delegate { if (first != null) first.Focus(); };
            d.ShowDialog(owner);
            d.Dispose();
            return result;
        }
    }

    // Pill-shaped multi-option selector (WinBoot Studio style)
    public class Segmented : Control
    {
        private string[] opts = new string[0];
        private int sel;
        public event EventHandler Changed;

        public Segmented()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor | ControlStyles.Selectable, true);
            BackColor = Color.Transparent;
            Font = Theme.Body;
            Cursor = Cursors.Hand;
            TabStop = true;
        }

        public void SetOptions(string[] options) { opts = options ?? new string[0]; if (sel >= opts.Length) sel = 0; Invalidate(); }
        public int SelectedIndex { get { return sel; } set { sel = Math.Max(0, Math.Min(value, Math.Max(0, opts.Length - 1))); Invalidate(); } }

        private void Pick(int i)
        {
            if (i == sel) return;
            sel = i; Invalidate();
            if (Changed != null) Changed(this, EventArgs.Empty);
        }
        protected override void OnMouseDown(MouseEventArgs e)
        {
            if (!Enabled || opts.Length == 0) return;
            int i = e.X * opts.Length / Math.Max(1, Width);
            Focus();
            if (i >= 0 && i < opts.Length) Pick(i);
            base.OnMouseDown(e);
        }
        protected override void OnKeyDown(KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Right && sel < opts.Length - 1) { Pick(sel + 1); e.Handled = true; }
            if (e.KeyCode == Keys.Left && sel > 0) { Pick(sel - 1); e.Handled = true; }
            base.OnKeyDown(e);
        }
        protected override bool IsInputKey(Keys k) { return k == Keys.Left || k == Keys.Right || base.IsInputKey(k); }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnGotFocus(EventArgs e) { Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { Invalidate(); base.OnLostFocus(e); }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (GraphicsPath p = Theme.Round(r, r.Height / 2))
            {
                using (SolidBrush b = new SolidBrush(Theme.Field)) g.FillPath(b, p);
                using (Pen pen = new Pen(Focused ? Theme.Accent2 : Theme.FieldLine)) g.DrawPath(pen, p);
            }
            if (opts.Length == 0) return;
            int w = Width / opts.Length;
            for (int i = 0; i < opts.Length; i++)
            {
                Rectangle cell = new Rectangle(i * w + Theme.Px(3), Theme.Px(3), w - Theme.Px(6), Height - Theme.Px(7));
                if (i == sel)
                {
                    using (GraphicsPath p = Theme.Round(cell, cell.Height / 2))
                    {
                        if (Enabled)
                        {
                            using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(cell.X, cell.Y, Math.Max(2, cell.Width), Math.Max(2, cell.Height)), Theme.Accent, Theme.AccentHi, 0f))
                                g.FillPath(b, p);
                        }
                        else using (SolidBrush b = new SolidBrush(Theme.SegOff)) g.FillPath(b, p);
                    }
                }
                Color fore = !Enabled ? (i == sel ? Theme.SegOffText : Theme.Disabled) : (i == sel ? Color.White : Theme.Dim);
                TextRenderer.DrawText(g, opts[i], Font, cell, fore, Theme.Center);
            }
        }
    }

    // Themed drop-down field (WinBoot Studio style)
    public class DropField : Control
    {
        private List<string> items = new List<string>();
        private int sel = -1;
        private bool hot, focus;
        public string Placeholder = "";
        public event EventHandler Changed;

        public DropField()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor | ControlStyles.Selectable, true);
            BackColor = Color.Transparent;
            Font = Theme.Body;
            Cursor = Cursors.Hand;
            TabStop = true;
        }

        public int SelectedIndex { get { return sel; } set { sel = (value >= 0 && value < items.Count) ? value : -1; Invalidate(); } }
        public string SelectedText { get { return (sel >= 0 && sel < items.Count) ? items[sel] : ""; } }

        public void SetItems(string[] arr, int select)
        {
            items = new List<string>(arr ?? new string[0]);
            sel = items.Count == 0 ? -1 : Math.Max(0, Math.Min(select, items.Count - 1));
            Invalidate();
        }

        private void Pick(int i)
        {
            if (i == sel) return;
            sel = i; Invalidate();
            if (Changed != null) Changed(this, EventArgs.Empty);
        }

        public void OpenMenu() { if (Enabled && items.Count > 0) ShowMenu(); }

        private void ShowMenu()
        {
            if (items.Count == 0) return;
            ContextMenuStrip m = DarkColors.NewMenu();
            m.Font = Font;
            for (int i = 0; i < items.Count; i++)
            {
                ToolStripMenuItem it = new ToolStripMenuItem(items[i]);
                if (items[i].StartsWith("\u2713 ")) it.ForeColor = Theme.Ok;
                else if (items[i].StartsWith("\u2605 ")) it.ForeColor = Theme.AccentHi;
                else it.ForeColor = Theme.Text;
                it.Checked = i == sel;
                int idx = i;
                it.Click += delegate { Pick(idx); };
                m.Items.Add(it);
            }
            m.MinimumSize = new Size(Width, 0);
            m.Closed += delegate { try { BeginInvoke(new MethodInvoker(m.Dispose)); } catch { } };
            m.Show(this, new Point(0, Height + Theme.Px(2)));
        }

        protected override void OnMouseDown(MouseEventArgs e) { if (Enabled && e.Button == MouseButtons.Left) { Focus(); ShowMenu(); } base.OnMouseDown(e); }
        protected override void OnMouseEnter(EventArgs e) { hot = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hot = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnGotFocus(EventArgs e) { focus = true; Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { focus = false; Invalidate(); base.OnLostFocus(e); }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (GraphicsPath p = Theme.Round(r, Theme.Px(8)))
            {
                Color fill = !Enabled ? Theme.FieldOff : (hot ? Theme.FieldHot : Theme.Field);
                using (SolidBrush b = new SolidBrush(fill)) g.FillPath(b, p);
                using (Pen pen = new Pen(focus ? Theme.AccentHi : Theme.FieldLine, focus ? 1.6f : 1f)) g.DrawPath(pen, p);
            }
            string txt = sel >= 0 ? items[sel] : Placeholder;
            Color fore = !Enabled ? Theme.Disabled : (sel >= 0 ? Theme.Text : Theme.Dim);
            TextRenderer.DrawText(g, txt, Font, new Rectangle(Theme.Px(12), 0, Width - Theme.Px(40), Height), fore, Theme.LeftLine);
            TextRenderer.DrawText(g, "\uE70D", Theme.IconSmall, new Rectangle(Width - Theme.Px(30), 0, Theme.Px(22), Height), Enabled ? Theme.Dim : Theme.Disabled, Theme.Center);
        }
    }

    // On/off toggle switch with caption (WinBoot Studio style)
    public class Toggle : Control
    {
        private bool on, hot;
        public event EventHandler CheckedChanged;

        public Toggle()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor | ControlStyles.Selectable, true);
            BackColor = Color.Transparent;
            Font = Theme.Small;
            Cursor = Cursors.Hand;
            TabStop = true;
        }

        public bool Checked
        {
            get { return on; }
            set { if (on == value) return; on = value; Invalidate(); if (CheckedChanged != null) CheckedChanged(this, EventArgs.Empty); }
        }

        protected override void OnClick(EventArgs e) { if (Enabled) { Focus(); Checked = !Checked; } base.OnClick(e); }
        protected override void OnKeyDown(KeyEventArgs e) { if (e.KeyCode == Keys.Space && Enabled) { Checked = !Checked; e.Handled = true; } base.OnKeyDown(e); }
        protected override void OnTextChanged(EventArgs e) { Invalidate(); base.OnTextChanged(e); }
        protected override void OnMouseEnter(EventArgs e) { hot = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hot = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnGotFocus(EventArgs e) { Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { Invalidate(); base.OnLostFocus(e); }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            int tw = Theme.Px(34), th = Theme.Px(18);
            Rectangle track = new Rectangle(0, (Height - th) / 2, tw, th);
            using (GraphicsPath p = Theme.Round(track, th / 2))
            {
                if (on && Enabled)
                {
                    using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(track.X, track.Y, Math.Max(2, track.Width), Math.Max(2, track.Height)), Theme.Accent, Theme.AccentHi, 0f))
                        g.FillPath(b, p);
                }
                else using (SolidBrush b = new SolidBrush(on ? Theme.ToggleOff : Theme.Field)) g.FillPath(b, p);
                using (Pen pen = new Pen(Focused ? Theme.Accent2 : (on ? Theme.AccentHi : (hot ? Theme.AccentHi : Theme.FieldLine)))) g.DrawPath(pen, p);
            }
            int k = th - Theme.Px(6);
            int kx = on ? track.Right - k - Theme.Px(3) : track.X + Theme.Px(3);
            using (SolidBrush b = new SolidBrush(!Enabled ? Theme.Disabled : (on ? Color.White : Theme.Dim)))
                g.FillEllipse(b, kx, track.Y + Theme.Px(3), k, k);
            TextRenderer.DrawText(g, Text, Font, new Rectangle(tw + Theme.Px(10), 0, Width - tw - Theme.Px(10), Height),
                Enabled ? Theme.Text : Theme.Disabled, Theme.LeftLine);
        }
    }

    // Owner-drawn dark/light themed ListView for live target reachability monitoring
    public class TargetListView : ListView
    {
        public TargetListView()
        {
            View = View.Details;
            FullRowSelect = true;
            GridLines = false;
            BorderStyle = BorderStyle.None;
            HeaderStyle = ColumnHeaderStyle.Nonclickable;
            OwnerDraw = true;
            DoubleBuffered = true;
            BackColor = Theme.Field;
            ForeColor = Theme.Text;
            Font = Theme.Body;
            Glass.DarkScroll(this);
        }

        public void StretchLastColumn()
        {
            if (Columns.Count == 0) return;
            int used = 0;
            for (int i = 0; i < Columns.Count - 1; i++) used += Columns[i].Width;
            int rem = ClientSize.Width - used;
            if (rem > Theme.Px(60)) Columns[Columns.Count - 1].Width = rem;
        }

        protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); StretchLastColumn(); }
        protected override void OnSizeChanged(EventArgs e) { base.OnSizeChanged(e); StretchLastColumn(); }

        protected override void OnDrawColumnHeader(DrawListViewColumnHeaderEventArgs e)
        {
            using (SolidBrush b = new SolidBrush(Theme.ListHeader)) e.Graphics.FillRectangle(b, e.Bounds);
            using (Pen p = new Pen(Theme.FieldLine)) e.Graphics.DrawLine(p, e.Bounds.Left, e.Bounds.Bottom - 1, e.Bounds.Right, e.Bounds.Bottom - 1);
            Rectangle tr = new Rectangle(e.Bounds.X + Theme.Px(8), e.Bounds.Y, Math.Max(4, e.Bounds.Width - Theme.Px(12)), e.Bounds.Height);
            TextRenderer.DrawText(e.Graphics, e.Header.Text, Theme.Bold, tr, Theme.Dim, Theme.LeftLine);
        }

        protected override void OnDrawItem(DrawListViewItemEventArgs e)
        {
            // Drawn per sub-item
        }

        protected override void OnDrawSubItem(DrawListViewSubItemEventArgs e)
        {
            Color bg = e.Item.Selected ? Theme.MenuSel : ((e.ItemIndex % 2 == 1) ? Theme.ListAlt : Theme.Field);
            using (SolidBrush b = new SolidBrush(bg)) e.Graphics.FillRectangle(b, e.Bounds);
            Rectangle tr = new Rectangle(e.Bounds.X + Theme.Px(8), e.Bounds.Y, Math.Max(4, e.Bounds.Width - Theme.Px(12)), e.Bounds.Height);
            if (e.ColumnIndex == 1)
            {
                string kind = (e.SubItem.Text ?? "").ToUpperInvariant();
                Color kc = kind == "AUTO" ? Theme.Accent : (kind == "TCP" ? Theme.Accent2 : (kind == "HTTPS" || kind == "HTTP" ? Theme.AccentHi : (kind == "DNS" ? Theme.Warn : Theme.Dim)));
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Bold, tr, kc, Theme.LeftLine);
            }
            else if (e.ColumnIndex == 3)
            {
                string tag = e.Item.Tag as string;
                Color c = tag == "UP" ? Theme.Ok : (tag == "DOWN" ? Theme.Danger : (tag == "PAUSED" ? Theme.Dim : Theme.Warn));
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Bold, tr, c, Theme.LeftLine);
            }
            else
            {
                Font f = (e.ColumnIndex == 2 || e.ColumnIndex == 4) ? Theme.Mono : Theme.Body;
                Color fg = e.ColumnIndex == 5 ? Theme.Dim : Theme.Text;
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, f, tr, fg, Theme.LeftLine);
            }
        }
    }

    // Selectable, multi-select target list inside a rounded frame (for editing check methods & parameters)
    public class TargetEditorList : ListView
    {
        public bool Locked;
        public TargetEditorList()
        {
            View = View.Details;
            FullRowSelect = true;
            MultiSelect = true;
            HideSelection = false;
            GridLines = false;
            BorderStyle = BorderStyle.None;
            HeaderStyle = ColumnHeaderStyle.Nonclickable;
            OwnerDraw = true;
            DoubleBuffered = true;
            BackColor = Theme.Field;
            ForeColor = Theme.Text;
            Font = Theme.Small;
            Glass.DarkScroll(this);
        }

        public void StretchLastColumn()
        {
            if (Columns.Count == 0) return;
            if (Columns.Count == 4)
            {
                // Keep Method (0), Target (1), and Status dot (3) fixed; stretch Alias (2)
                int used = Columns[0].Width + Columns[1].Width + Columns[3].Width;
                int rem = ClientSize.Width - used;
                if (rem > Theme.Px(44)) Columns[2].Width = rem;
                return;
            }
            int sum = 0;
            for (int i = 0; i < Columns.Count - 1; i++) sum += Columns[i].Width;
            int left = ClientSize.Width - sum;
            if (left > Theme.Px(44)) Columns[Columns.Count - 1].Width = left;
        }

        protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); StretchLastColumn(); }
        protected override void OnSizeChanged(EventArgs e) { base.OnSizeChanged(e); StretchLastColumn(); }

        protected override void OnDrawColumnHeader(DrawListViewColumnHeaderEventArgs e)
        {
            using (SolidBrush b = new SolidBrush(Theme.ListHeader)) e.Graphics.FillRectangle(b, e.Bounds);
            using (Pen p = new Pen(Theme.FieldLine)) e.Graphics.DrawLine(p, e.Bounds.Left, e.Bounds.Bottom - 1, e.Bounds.Right, e.Bounds.Bottom - 1);
            if (e.ColumnIndex == 3)
            {
                TextRenderer.DrawText(e.Graphics, e.Header.Text, Theme.Small, e.Bounds, Theme.Dim, Theme.Center);
                return;
            }
            Rectangle tr = new Rectangle(e.Bounds.X + Theme.Px(6), e.Bounds.Y, Math.Max(4, e.Bounds.Width - Theme.Px(8)), e.Bounds.Height);
            TextRenderer.DrawText(e.Graphics, e.Header.Text, Theme.Small, tr, Theme.Dim, Theme.LeftLine);
        }

        protected override void OnDrawItem(DrawListViewItemEventArgs e) { }

        protected override void OnDrawSubItem(DrawListViewSubItemEventArgs e)
        {
            TargetEntry te = e.Item.Tag as TargetEntry;
            bool paused = (te != null && te.Paused);
            Color baseBg = Locked ? Theme.FieldOff : Theme.Field;
            Color altBg = Locked ? Theme.FieldOff : Theme.ListAlt;
            Color bg = e.Item.Selected ? Theme.MenuSel : ((e.ItemIndex % 2 == 1) ? altBg : baseBg);
            using (SolidBrush b = new SolidBrush(bg)) e.Graphics.FillRectangle(b, e.Bounds);

            if (e.ColumnIndex == 3)
            {
                string st = paused ? "PAUSED" : (e.SubItem.Text ?? "").ToUpperInvariant();
                e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
                int s = Theme.Px(8);
                int cx = e.Bounds.X + (e.Bounds.Width - s) / 2;
                int cy = e.Bounds.Y + (e.Bounds.Height - s) / 2;
                if (st == "UP" || st == "DOWN" || st == "WAIT")
                {
                    Color c = st == "UP" ? Theme.Ok : (st == "DOWN" ? Theme.Danger : Theme.Warn);
                    using (SolidBrush halo = new SolidBrush(Color.FromArgb(60, c)))
                        e.Graphics.FillEllipse(halo, cx - 2, cy - 2, s + 4, s + 4);
                    using (SolidBrush core = new SolidBrush(c))
                        e.Graphics.FillEllipse(core, cx, cy, s, s);
                }
                else if (st == "PAUSED")
                {
                    int bw = Math.Max(2, Theme.Px(2));
                    int bh = Theme.Px(8);
                    int gap = Math.Max(2, Theme.Px(2));
                    int totalW = bw * 2 + gap;
                    int px = e.Bounds.X + (e.Bounds.Width - totalW) / 2;
                    int py = e.Bounds.Y + (e.Bounds.Height - bh) / 2;
                    using (SolidBrush pb = new SolidBrush(Theme.Disabled))
                    {
                        e.Graphics.FillRectangle(pb, px, py, bw, bh);
                        e.Graphics.FillRectangle(pb, px + bw + gap, py, bw, bh);
                    }
                }
                else
                {
                    using (SolidBrush dim = new SolidBrush(Color.FromArgb(95, Theme.Dim)))
                        e.Graphics.FillEllipse(dim, cx + 1, cy + 1, Math.Max(4, s - 2), Math.Max(4, s - 2));
                }
                return;
            }

            Rectangle tr = new Rectangle(e.Bounds.X + Theme.Px(6), e.Bounds.Y, Math.Max(4, e.Bounds.Width - Theme.Px(8)), e.Bounds.Height);
            if (e.ColumnIndex == 0)
            {
                string kind = (e.SubItem.Text ?? "").ToUpperInvariant();
                Color kc = paused ? Theme.Disabled : (kind == "AUTO" ? Theme.Accent : (kind == "TCP" ? Theme.Accent2 : (kind == "HTTPS" || kind == "HTTP" ? Theme.AccentHi : (kind == "DNS" ? Theme.Warn : Theme.Dim))));
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Bold, tr, kc, Theme.LeftLine);
            }
            else if (e.ColumnIndex == 1)
            {
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Mono, tr, paused ? Theme.Disabled : Theme.Text, Theme.LeftLine);
            }
            else
            {
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Small, tr, paused ? Theme.Disabled : Theme.SubText, Theme.LeftLine);
            }
        }
    }

    public class TargetEditorView : Control
    {
        public TargetEditorList List;
        private bool focus, readOnly;

        public TargetEditorView()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
            List = new TargetEditorList();
            List.GotFocus += delegate { focus = true; Invalidate(); };
            List.LostFocus += delegate { focus = false; Invalidate(); };
            Controls.Add(List);
        }

        public bool ReadOnly
        {
            get { return readOnly; }
            set { readOnly = value; List.Locked = value; RefreshColors(); Invalidate(); }
        }

        public void RefreshColors()
        {
            bool dimBg = !Enabled || readOnly;
            List.BackColor = dimBg ? Theme.FieldOff : Theme.Field;
            List.ForeColor = Enabled ? Theme.Text : Theme.Disabled;
            Glass.Scroll(List);
            List.Invalidate();
        }

        protected override void OnLayout(LayoutEventArgs e)
        {
            List.SetBounds(Theme.Px(6), Theme.Px(5), Math.Max(10, Width - Theme.Px(12)), Math.Max(10, Height - Theme.Px(10)));
            List.StretchLastColumn();
            base.OnLayout(e);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            bool dimBg = !Enabled || readOnly;
            using (GraphicsPath p = Theme.Round(r, Theme.Px(8)))
            {
                using (SolidBrush b = new SolidBrush(dimBg ? Theme.FieldOff : Theme.Field)) e.Graphics.FillPath(b, p);
                using (Pen pen = new Pen(focus && !readOnly ? Theme.AccentHi : Theme.FieldLine, focus && !readOnly ? 1.6f : 1f)) e.Graphics.DrawPath(pen, p);
            }
        }
    }

    // Target entry with auto-detected check method (AUTO, PING, TCP, HTTP, HTTPS, DNS), optional pause, and alias
    public class TargetEntry
    {
        public string Kind;      // "AUTO", "PING", "TCP", "HTTP", "HTTPS", "DNS"
        public string Host;      // Full spec before alias (without pause: prefix)
        public string ProbeHost; // Host/IP extracted for Ping/TCP/DNS
        public int Port;         // TCP port when Kind == "TCP"
        public string Alias;
        public bool Paused;

        public string Display
        {
            get { return string.IsNullOrEmpty(Alias) ? Host : (Alias + " (" + Host + ")"); }
        }
        public string RawConfig
        {
            get
            {
                string pfx = Paused ? "pause:" : "";
                string cleanAlias = string.IsNullOrEmpty(Alias) ? "" : Alias.Replace(";", ",").Trim();
                return string.IsNullOrEmpty(cleanAlias) ? (pfx + Host) : (pfx + Host + " - " + cleanAlias);
            }
        }

        private static bool IsIpOrIpPort(string s)
        {
            if (string.IsNullOrEmpty(s)) return false;
            IPAddress ip;
            if (IPAddress.TryParse(s, out ip)) return true;
            int col = s.LastIndexOf(':');
            if (col > 0 && col < s.Length - 1)
            {
                int p;
                if (int.TryParse(s.Substring(col + 1), out p) && p >= 1 && p <= 65535)
                {
                    string left = s.Substring(0, col).Trim('[', ']');
                    if (IPAddress.TryParse(left, out ip)) return true;
                }
            }
            return false;
        }

        private static readonly char[] _aliasLeadChars = new char[] { ' ', '\t', '-', '\u2013', '\u2014', '|', '#', '=', ':', '/', ',' };

        public static TargetEntry Parse(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw)) return null;
            string s = raw.Trim();
            int sep = s.IndexOf('|');
            int sepLen = 1;
            if (sep < 0) sep = s.IndexOf('#');
            if (sep < 0)
            {
                int ws = s.IndexOfAny(new char[] { ' ', '\t' });
                if (ws > 0) { sep = ws; sepLen = 1; }
            }
            if (sep < 0)
            {
                int dash = s.IndexOfAny(new char[] { '-', '\u2013', '\u2014', '=' });
                if (dash > 0 && IsIpOrIpPort(s.Substring(0, dash).Trim()))
                {
                    sep = dash; sepLen = 1;
                }
            }
            string spec, alias;
            if (sep >= 0)
            {
                spec = s.Substring(0, sep).Trim();
                alias = s.Substring(sep + sepLen).TrimStart(_aliasLeadChars).Trim();
            }
            else
            {
                spec = s;
                alias = "";
            }
            if (string.IsNullOrEmpty(spec)) return null;

            bool isPaused = false;
            if (spec.StartsWith("pause:", StringComparison.OrdinalIgnoreCase))
            {
                isPaused = true;
                spec = spec.Substring(6).Trim();
                if (string.IsNullOrEmpty(spec)) return null;
            }

            TargetEntry e = new TargetEntry();
            e.Host = spec;
            e.Alias = alias;
            e.Paused = isPaused;
            e.Kind = "PING";
            e.ProbeHost = spec;
            e.Port = 0;

            if (spec.StartsWith("auto://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "AUTO";
                e.ProbeHost = spec.Substring(7).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "HTTPS";
                e.ProbeHost = spec;
            }
            else if (spec.StartsWith("http://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "HTTP";
                e.ProbeHost = spec;
            }
            else if (spec.StartsWith("dns://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "DNS";
                e.ProbeHost = spec.Substring(6).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("ping://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "PING";
                e.ProbeHost = spec.Substring(7).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("tcp://", StringComparison.OrdinalIgnoreCase))
            {
                string body = spec.Substring(6).Trim().TrimEnd('/');
                e.Kind = "TCP";
                int col = body.LastIndexOf(':');
                int port;
                if (col > 0 && int.TryParse(body.Substring(col + 1), out port) && port >= 1 && port <= 65535)
                {
                    e.ProbeHost = body.Substring(0, col).Trim('[', ']');
                    e.Port = port;
                }
                else
                {
                    e.ProbeHost = body;
                    e.Port = 80;
                }
            }
            else
            {
                // Auto-detect host:port (excluding bare IPv6 without brackets)
                int col = spec.LastIndexOf(':');
                int firstCol = spec.IndexOf(':');
                if (col > 0 && (firstCol == col || (spec.StartsWith("[") && spec.IndexOf("]:") > 0)))
                {
                    int port;
                    if (int.TryParse(spec.Substring(col + 1), out port) && port >= 1 && port <= 65535)
                    {
                        e.Kind = "TCP";
                        e.ProbeHost = spec.Substring(0, col).Trim('[', ']');
                        e.Port = port;
                    }
                }
            }

            if (string.IsNullOrEmpty(e.ProbeHost)) return null;
            return e;
        }

        public static TargetEntry[] ParseLines(string text)
        {
            List<TargetEntry> list = new List<TargetEntry>();
            if (string.IsNullOrEmpty(text)) return list.ToArray();
            string[] parts = text.Split(new char[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < parts.Length; i++)
            {
                TargetEntry e = Parse(parts[i]);
                if (e != null) list.Add(e);
            }
            return list.ToArray();
        }
    }

    public class PingCheckResult
    {
        public string Kind;
        public string Host;
        public string Alias;
        public string Display;
        public bool Paused;
        public bool Success;
        public long RoundtripMs;
        public string StatusText;
        public int SslDaysLeft; // -999 when not HTTPS / unavailable
        public DateTime CheckedAt;
    }

    public class ScanHostResult
    {
        public string Ip;
        public string Hostname;
        public bool PingOk;
        public long PingMs;
        public int[] OpenPorts;
        public string RecommendedSpec;
        public string RecommendedKind;
    }

    public class PortProbeResult
    {
        public int Port;
        public bool Open;
        public long Ms;
    }

    public class PortProbeSession
    {
        private volatile bool _finished;
        private PortProbeResult[] _results = new PortProbeResult[0];
        private string _error = "";

        public bool IsFinished { get { return _finished; } }
        public PortProbeResult[] Results { get { return _results; } }
        public string Error { get { return _error; } }

        private static void Observe(Task t)
        {
            if (t == null) return;
            t.ContinueWith(delegate(Task x) { var _ = x.Exception; }, TaskContinuationOptions.OnlyOnFaulted);
        }

        private static async Task<PortProbeResult> ProbeOneAsync(IPAddress addr, int port, int timeoutMs)
        {
            PortProbeResult r = new PortProbeResult();
            r.Port = port; r.Open = false; r.Ms = -1;
            Stopwatch sw = Stopwatch.StartNew();
            TcpClient tcp = new TcpClient();
            try
            {
                Task ct = tcp.ConnectAsync(addr, port);
                Task winner = await Task.WhenAny(ct, Task.Delay(timeoutMs)).ConfigureAwait(false);
                if (winner == ct && ct.Status == TaskStatus.RanToCompletion && tcp.Connected)
                {
                    bool verified = true;
                    if (port == 443 || port == 80 || port == 8080)
                    {
                        verified = await NetHelper.VerifyHttpOrTlsAsync(tcp, addr.ToString(), port, Math.Max(timeoutMs, 600), CancellationToken.None).ConfigureAwait(false);
                    }
                    if (verified)
                    {
                        sw.Stop();
                        r.Open = true;
                        r.Ms = sw.ElapsedMilliseconds;
                    }
                }
                else if (!ct.IsCompleted)
                {
                    Observe(ct);
                }
            }
            catch { }
            finally { try { tcp.Close(); } catch { } }
            return r;
        }

        internal void Start(string host, int[] ports, int timeoutMs)
        {
            Task.Run(async delegate
            {
                try
                {
                    IPAddress addr = null;
                    if (!IPAddress.TryParse(host, out addr))
                    {
                        Task<IPAddress[]> dt = Dns.GetHostAddressesAsync(host);
                        Task w = await Task.WhenAny(dt, Task.Delay(600)).ConfigureAwait(false);
                        if (w == dt && dt.Status == TaskStatus.RanToCompletion && dt.Result != null && dt.Result.Length > 0)
                            addr = dt.Result[0];
                        else if (!dt.IsCompleted) Observe(dt);
                    }
                    if (addr == null)
                    {
                        _error = "DNS";
                        _results = new PortProbeResult[0];
                        return;
                    }
                    Task<PortProbeResult>[] tasks = new Task<PortProbeResult>[ports.Length];
                    for (int i = 0; i < ports.Length; i++) tasks[i] = ProbeOneAsync(addr, ports[i], timeoutMs);
                    _results = await Task.WhenAll(tasks).ConfigureAwait(false);
                }
                catch { _results = new PortProbeResult[0]; }
                finally { _finished = true; }
            });
        }
    }

    public class ScanSession
    {
        private readonly CancellationTokenSource _cts = new CancellationTokenSource();
        private readonly ConcurrentBag<ScanHostResult> _found = new ConcurrentBag<ScanHostResult>();
        private int _total;
        private int _done;
        private int _foundCount;
        private volatile bool _finished;
        private volatile bool _disposed;

        public int Total { get { return _total; } }
        public int Done { get { return Volatile.Read(ref _done); } }
        public int FoundCount { get { return Volatile.Read(ref _foundCount); } }
        public bool IsFinished { get { return _finished; } }
        public int Percent
        {
            get
            {
                if (_finished) return 100;
                int t = _total;
                if (t <= 0) return 100;
                int d = Volatile.Read(ref _done);
                int p = (int)Math.Round(d * 100.0 / t);
                return p < 0 ? 0 : (p > 99 ? 99 : p);
            }
        }

        public void Cancel()
        {
            try { if (!_disposed) _cts.Cancel(); } catch { }
        }

        public void Dispose()
        {
            if (_disposed) return;
            _disposed = true;
            try { _cts.Cancel(); } catch { }
            try { _cts.Dispose(); } catch { }
        }

        public ScanHostResult[] GetResultsSorted()
        {
            List<ScanHostResult> list = new List<ScanHostResult>(_found);
            list.Sort(delegate(ScanHostResult a, ScanHostResult b)
            {
                int oa = 0, ob = 0;
                int ia = a.Ip.LastIndexOf('.'); if (ia >= 0) int.TryParse(a.Ip.Substring(ia + 1), out oa);
                int ib = b.Ip.LastIndexOf('.'); if (ib >= 0) int.TryParse(b.Ip.Substring(ib + 1), out ob);
                return oa.CompareTo(ob);
            });
            return list.ToArray();
        }

        internal void Start(string prefix, int startHost, int endHost, bool scanPorts, bool resolveDns)
        {
            int count = Math.Max(0, endHost - startHost + 1);
            // Weight: Ping phase = count steps, optional Port phase = count steps
            _total = scanPorts ? (count * 2) : count;
            if (count == 0) { _finished = true; return; }
            Task.Run(delegate { return RunAsync(prefix, startHost, endHost, scanPorts, resolveDns); });
        }

        private static void Observe(Task t)
        {
            if (t == null) return;
            t.ContinueWith(delegate(Task x) { var _ = x.Exception; }, TaskContinuationOptions.OnlyOnFaulted);
        }

        private static async Task<long> PingOneAsync(string ip, int timeoutMs)
        {
            Ping p = new Ping();
            try
            {
                Task<PingReply> pt = p.SendPingAsync(ip, timeoutMs);
                Task winner = await Task.WhenAny(pt, Task.Delay(timeoutMs + 120)).ConfigureAwait(false);
                if (winner == pt && pt.Status == TaskStatus.RanToCompletion && pt.Result != null && pt.Result.Status == IPStatus.Success)
                {
                    return pt.Result.RoundtripTime;
                }
                if (!pt.IsCompleted)
                {
                    Ping pRef = p;
                    p = null;
                    Observe(pt.ContinueWith(delegate(Task<PingReply> t) { var _ = t.Exception; try { pRef.Dispose(); } catch { } }, TaskContinuationOptions.ExecuteSynchronously));
                }
            }
            catch { }
            finally
            {
                if (p != null) { try { p.Dispose(); } catch { } }
            }
            return -1;
        }

        private static async Task<bool> TcpPortOpenAsync(IPAddress addr, int port, int timeoutMs, SemaphoreSlim sem, CancellationToken ct)
        {
            if (ct.IsCancellationRequested) return false;
            try { await sem.WaitAsync(ct).ConfigureAwait(false); }
            catch { return false; }

            TcpClient tcp = new TcpClient();
            try
            {
                Task connectTask = tcp.ConnectAsync(addr, port);
                Task winner = await Task.WhenAny(connectTask, Task.Delay(timeoutMs, ct)).ConfigureAwait(false);
                if (winner == connectTask && connectTask.Status == TaskStatus.RanToCompletion && tcp.Connected)
                {
                    if (port == 443 || port == 80 || port == 8080)
                    {
                        return await NetHelper.VerifyHttpOrTlsAsync(tcp, addr.ToString(), port, Math.Max(timeoutMs, 500), ct).ConfigureAwait(false);
                    }
                    return true;
                }
                if (!connectTask.IsCompleted) Observe(connectTask);
            }
            catch { }
            finally
            {
                try { tcp.Close(); } catch { }
                try { sem.Release(); } catch { }
            }
            return false;
        }

        private static async Task<string> QueryNetBiosNameAsync(string ip, int timeoutMs)
        {
            // Native UDP port 137 NetBIOS Node Status query (no nbtstat.exe process spawn)
            UdpClient udp = new UdpClient();
            try
            {
                byte[] query = new byte[] {
                    0xAB, 0xCD, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
                    0x20, 0x43, 0x4B, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41,
                    0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41,
                    0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x00, 0x00, 0x21, 0x00, 0x01
                };
                IPEndPoint ep = new IPEndPoint(IPAddress.Parse(ip), 137);
                await udp.SendAsync(query, query.Length, ep).ConfigureAwait(false);
                Task<UdpReceiveResult> rt = udp.ReceiveAsync();
                Task winner = await Task.WhenAny(rt, Task.Delay(timeoutMs)).ConfigureAwait(false);
                if (winner == rt && rt.Status == TaskStatus.RanToCompletion)
                {
                    byte[] buf = rt.Result.Buffer;
                    if (buf != null && buf.Length > 57)
                    {
                        int names = buf[56];
                        int pos = 57;
                        for (int i = 0; i < names && pos + 18 <= buf.Length; i++, pos += 18)
                        {
                            byte suffix = buf[pos + 15];
                            ushort flags = (ushort)((buf[pos + 16] << 8) | buf[pos + 17]);
                            bool isGroup = (flags & 0x8000) != 0;
                            if (suffix == 0x00 && !isGroup)
                            {
                                string name = Encoding.ASCII.GetString(buf, pos, 15).Trim();
                                if (!string.IsNullOrEmpty(name)) return name;
                            }
                        }
                    }
                }
                else if (!rt.IsCompleted)
                {
                    Observe(rt);
                }
            }
            catch { }
            finally
            {
                try { udp.Close(); } catch { }
            }
            return "";
        }

        private static async Task<string> ResolveHostnameAsync(string ip, CancellationToken ct)
        {
            if (ct.IsCancellationRequested) return "";
            try
            {
                Task<IPHostEntry> dt = Dns.GetHostEntryAsync(ip);
                Task winner = await Task.WhenAny(dt, Task.Delay(350, ct)).ConfigureAwait(false);
                if (winner == dt && dt.Status == TaskStatus.RanToCompletion && dt.Result != null)
                {
                    string hn = dt.Result.HostName;
                    if (!string.IsNullOrEmpty(hn) && !string.Equals(hn, ip, StringComparison.OrdinalIgnoreCase))
                        return hn;
                }
                else if (!dt.IsCompleted)
                {
                    Observe(dt);
                }
            }
            catch { }

            if (ct.IsCancellationRequested) return "";
            return await QueryNetBiosNameAsync(ip, 150).ConfigureAwait(false);
        }

        private async Task RunAsync(string prefix, int startHost, int endHost, bool scanPorts, bool resolveDns)
        {
            CancellationToken ct = _cts.Token;
            int count = endHost - startHost + 1;
            string[] ips = new string[count];
            IPAddress[] addrs = new IPAddress[count];
            for (int i = 0; i < count; i++) { ips[i] = prefix + "." + (startHost + i); IPAddress.TryParse(ips[i], out addrs[i]); }

            int[] portsToTry = new int[] { 3389, 445, 22, 443, 80 };
            long[] pingMs = new long[count];
            for (int i = 0; i < count; i++) pingMs[i] = -1;

            try
            {
                // Phase 1: Fire ALL pings concurrently via native overlapped async I/O (~300ms for full /24!)
                Task[] pingTasks = new Task[count];
                for (int i = 0; i < count; i++)
                {
                    int idx = i;
                    pingTasks[i] = Task.Run(async delegate
                    {
                        if (ct.IsCancellationRequested) return;
                        pingMs[idx] = await PingOneAsync(ips[idx], 250).ConfigureAwait(false);
                        Interlocked.Increment(ref _done);
                    });
                }
                await Task.WhenAll(pingTasks).ConfigureAwait(false);
                if (ct.IsCancellationRequested) { _finished = true; return; }

                // Phase 2: Async non-blocking port probes (200 concurrent sockets, 180ms timeout -> ~1s total)
                // Runs on alive hosts to detect services AND on non-ping hosts to catch ICMP-blocked devices
                List<int>[] openPorts = new List<int>[count];
                if (scanPorts)
                {
                    using (SemaphoreSlim sem = new SemaphoreSlim(200, 200))
                    {
                        Task[] portHostTasks = new Task[count];
                        for (int i = 0; i < count; i++)
                        {
                            int idx = i;
                            portHostTasks[i] = Task.Run(async delegate
                            {
                                if (ct.IsCancellationRequested) return;
                                int timeout = pingMs[idx] >= 0 ? 180 : 160;
                                Task<bool>[] pt = new Task<bool>[portsToTry.Length];
                                List<int> list = new List<int>();
                                if (addrs[idx] != null)
                                {
                                    for (int p = 0; p < portsToTry.Length; p++)
                                    {
                                        pt[p] = TcpPortOpenAsync(addrs[idx], portsToTry[p], timeout, sem, ct);
                                    }
                                    bool[] res = await Task.WhenAll(pt).ConfigureAwait(false);
                                    for (int p = 0; p < portsToTry.Length; p++)
                                    {
                                        if (res[p]) list.Add(portsToTry[p]);
                                    }
                                }
                                openPorts[idx] = list;
                                Interlocked.Increment(ref _done);
                            });
                        }
                        await Task.WhenAll(portHostTasks).ConfigureAwait(false);
                    }
                }
                if (ct.IsCancellationRequested) { _finished = true; return; }

                // Phase 3: Collect active hosts & resolve hostnames in parallel (only for discovered devices!)
                List<Task> enrichTasks = new List<Task>();
                for (int i = 0; i < count; i++)
                {
                    bool pOk = pingMs[i] >= 0;
                    List<int> op = openPorts[i];
                    bool hasPorts = (op != null && op.Count > 0);
                    if (!pOk && !hasPorts) continue;

                    int idx = i;
                    ScanHostResult item = new ScanHostResult();
                    item.Ip = ips[idx];
                    item.PingOk = pOk;
                    item.PingMs = pOk ? pingMs[idx] : -1;
                    item.OpenPorts = hasPorts ? op.ToArray() : new int[0];
                    item.Hostname = "";
                    if (pOk)
                    {
                        item.RecommendedSpec = item.Ip;
                        item.RecommendedKind = "PING";
                    }
                    else
                    {
                        item.RecommendedSpec = item.Ip + ":" + item.OpenPorts[0];
                        item.RecommendedKind = "TCP:" + item.OpenPorts[0];
                    }

                    if (resolveDns)
                    {
                        enrichTasks.Add(Task.Run(async delegate
                        {
                            item.Hostname = await ResolveHostnameAsync(item.Ip, ct).ConfigureAwait(false);
                            _found.Add(item);
                            Interlocked.Increment(ref _foundCount);
                        }));
                    }
                    else
                    {
                        _found.Add(item);
                        Interlocked.Increment(ref _foundCount);
                    }
                }

                if (enrichTasks.Count > 0)
                {
                    await Task.WhenAll(enrichTasks.ToArray()).ConfigureAwait(false);
                }
            }
            catch { }
            finally
            {
                _finished = true;
            }
        }
    }

    // Native RFC 5321/5322 SMTP sender over TcpClient + SslStream.
    // Avoids Windows 11 / .NET 4.8 SmtpClient net_io_connectionclosed bug and supports both 587 (STARTTLS) and 465 (Implicit SSL).
    public static class SmtpSender
    {
        private static string ReadResponse(StreamReader sr, out int code)
        {
            StringBuilder sb = new StringBuilder();
            code = 0;
            while (true)
            {
                string line = sr.ReadLine();
                if (line == null) throw new IOException("SMTP server closed the connection unexpectedly.");
                if (sb.Length > 0) sb.Append(" ");
                sb.Append(line.Trim());
                if (line.Length >= 3)
                {
                    int c;
                    if (int.TryParse(line.Substring(0, 3), out c)) code = c;
                }
                if (line.Length < 4 || line[3] == ' ') break;
            }
            return sb.ToString();
        }

        private static string SendCmd(StreamWriter sw, StreamReader sr, string cmd, int[] expectedCodes)
        {
            if (cmd != null) sw.WriteLine(cmd);
            int code;
            string resp = ReadResponse(sr, out code);
            if (expectedCodes != null)
            {
                bool ok = false;
                for (int i = 0; i < expectedCodes.Length; i++) if (code == expectedCodes[i]) { ok = true; break; }
                if (!ok) throw new InvalidOperationException("SMTP error (" + code + "): " + resp);
            }
            return resp;
        }

        private static string SafeEhloHost()
        {
            try
            {
                string n = Environment.MachineName;
                if (!string.IsNullOrEmpty(n))
                {
                    StringBuilder sb = new StringBuilder();
                    foreach (char ch in n)
                        if ((ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || (ch >= '0' && ch <= '9') || ch == '-' || ch == '.') sb.Append(ch);
                    if (sb.Length > 0) return sb.ToString();
                }
            }
            catch { }
            return "localhost";
        }

        private static string EncodeHeader(string text)
        {
            return "=?UTF-8?B?" + Convert.ToBase64String(Encoding.UTF8.GetBytes(text ?? "")) + "?=";
        }

        public static void Send(string server, int port, string user, string pass,
            string senderAddr, string senderName, string[] recipients, string subject, string htmlBody, int timeoutMs)
        {
            if (string.IsNullOrWhiteSpace(server)) throw new ArgumentException("SMTP server is required.");
            if (port < 1 || port > 65535) throw new ArgumentException("SMTP port must be between 1 and 65535.");
            List<string> rcptList = new List<string>();
            if (recipients != null)
            {
                foreach (string r in recipients)
                {
                    string t = (r ?? "").Trim();
                    if (t.Length > 0) rcptList.Add(t);
                }
            }
            if (rcptList.Count == 0) throw new InvalidOperationException("No recipient addresses.");

            string ehloHost = SafeEhloHost();
            using (TcpClient tcp = new TcpClient())
            {
                IAsyncResult ar = tcp.BeginConnect(server, port, null, null);
                if (!ar.AsyncWaitHandle.WaitOne(timeoutMs))
                    throw new TimeoutException("Connection to " + server + ":" + port + " timed out.");
                tcp.EndConnect(ar);

                using (NetworkStream ns = tcp.GetStream())
                {
                    ns.ReadTimeout = timeoutMs;
                    ns.WriteTimeout = timeoutMs;

                    Stream active = ns;
                    SslStream ssl = null;
                    try
                    {
                        bool implicitSsl = (port == 465);
                        if (implicitSsl)
                        {
                            ssl = new SslStream(ns, false);
                            ssl.ReadTimeout = timeoutMs;
                            ssl.WriteTimeout = timeoutMs;
                            ssl.AuthenticateAsClient(server, null, SslProtocols.Tls12, false);
                            active = ssl;
                        }

                        StreamReader sr = new StreamReader(active, Encoding.ASCII);
                        StreamWriter sw = new StreamWriter(active, Encoding.ASCII);
                        sw.NewLine = "\r\n";
                        sw.AutoFlush = true;

                        SendCmd(sw, sr, null, new int[] { 220 });
                        string ehloResp = SendCmd(sw, sr, "EHLO " + ehloHost, new int[] { 250 });

                        if (!implicitSsl && (ehloResp.IndexOf("STARTTLS", StringComparison.OrdinalIgnoreCase) >= 0 || port == 587))
                        {
                            SendCmd(sw, sr, "STARTTLS", new int[] { 220 });
                            ssl = new SslStream(ns, false);
                            ssl.ReadTimeout = timeoutMs;
                            ssl.WriteTimeout = timeoutMs;
                            ssl.AuthenticateAsClient(server, null, SslProtocols.Tls12, false);
                            active = ssl;
                            sr = new StreamReader(active, Encoding.ASCII);
                            sw = new StreamWriter(active, Encoding.ASCII);
                            sw.NewLine = "\r\n";
                            sw.AutoFlush = true;
                            ehloResp = SendCmd(sw, sr, "EHLO " + ehloHost, new int[] { 250 });
                        }

                        if (ssl == null && !string.IsNullOrEmpty(user))
                            throw new InvalidOperationException("TLS is not active; SMTP authentication aborted to prevent sending credentials in plaintext.");

                        if (!string.IsNullOrEmpty(user))
                        {
                            bool usePlain = (ehloResp.IndexOf("AUTH", StringComparison.OrdinalIgnoreCase) >= 0 &&
                                ehloResp.IndexOf("LOGIN", StringComparison.OrdinalIgnoreCase) < 0 &&
                                ehloResp.IndexOf("PLAIN", StringComparison.OrdinalIgnoreCase) >= 0);

                            if (usePlain)
                            {
                                string token = Convert.ToBase64String(Encoding.UTF8.GetBytes("\0" + user + "\0" + (pass ?? "")));
                                SendCmd(sw, sr, "AUTH PLAIN " + token, new int[] { 235 });
                            }
                            else
                            {
                                SendCmd(sw, sr, "AUTH LOGIN", new int[] { 334 });
                                SendCmd(sw, sr, Convert.ToBase64String(Encoding.UTF8.GetBytes(user)), new int[] { 334 });
                                SendCmd(sw, sr, Convert.ToBase64String(Encoding.UTF8.GetBytes(pass ?? "")), new int[] { 235 });
                            }
                        }

                        string cleanSender = (senderAddr ?? "").Trim();
                        SendCmd(sw, sr, "MAIL FROM:<" + cleanSender + ">", new int[] { 250 });
                        foreach (string r in rcptList)
                            SendCmd(sw, sr, "RCPT TO:<" + r + ">", new int[] { 250, 251 });

                        SendCmd(sw, sr, "DATA", new int[] { 354 });

                        string domain = "localhost";
                        int at = cleanSender.IndexOf('@');
                        if (at > 0 && at < cleanSender.Length - 1) domain = cleanSender.Substring(at + 1);

                        StringBuilder msg = new StringBuilder();
                        DateTimeOffset now = DateTimeOffset.Now;
                        string tz = (now.Offset < TimeSpan.Zero ? "-" : "+") + Math.Abs(now.Offset.Hours).ToString("00") + Math.Abs(now.Offset.Minutes).ToString("00");
                        msg.Append("From: ").Append(EncodeHeader(senderName)).Append(" <").Append(cleanSender).Append(">\r\n");
                        msg.Append("To: ").Append(string.Join(", ", rcptList.ToArray())).Append("\r\n");
                        msg.Append("Subject: ").Append(EncodeHeader(subject)).Append("\r\n");
                        msg.Append("Date: ").Append(now.ToString("ddd, dd MMM yyyy HH:mm:ss ", System.Globalization.CultureInfo.InvariantCulture)).Append(tz).Append("\r\n");
                        msg.Append("Message-ID: <").Append(Guid.NewGuid().ToString("N")).Append("@").Append(domain).Append(">\r\n");
                        msg.Append("MIME-Version: 1.0\r\n");
                        msg.Append("Content-Type: text/html; charset=UTF-8\r\n");
                        msg.Append("Content-Transfer-Encoding: base64\r\n");
                        msg.Append("\r\n");
                        msg.Append(Convert.ToBase64String(Encoding.UTF8.GetBytes(htmlBody ?? ""), Base64FormattingOptions.InsertLineBreaks));
                        msg.Append("\r\n.");

                        SendCmd(sw, sr, msg.ToString(), new int[] { 250 });
                        try { sw.WriteLine("QUIT"); } catch { }
                    }
                    finally
                    {
                        if (ssl != null) { try { ssl.Dispose(); } catch { } }
                    }
                }
            }
        }
    }

    // Non-blocking network helpers (keep WinForms UI thread completely responsive)
    public static class NetHelper
    {
        public static void EnsureTls12()
        {
            try { ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; } catch { }
        }

        private static readonly ConcurrentDictionary<string, string> _autoSticky =
            new ConcurrentDictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        private static readonly int[] _autoPorts = new int[] { 3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100 };

        private static void ObserveTask(Task t)
        {
            if (t == null) return;
            t.ContinueWith(delegate(Task x) { var _ = x.Exception; }, TaskContinuationOptions.OnlyOnFaulted);
        }

        private static readonly byte[] _tlsClientHello = new byte[] {
            0x16, 0x03, 0x01, 0x00, 0x31,
            0x01, 0x00, 0x00, 0x2d, 0x03, 0x03,
            0x5a,0x1b,0x2c,0x3d,0x4e,0x5f,0x60,0x71,0x82,0x93,0xa4,0xb5,0xc6,0xd7,0xe8,0xf9,
            0x11,0x22,0x33,0x44,0x55,0x66,0x77,0x88,0x99,0xaa,0xbb,0xcc,0xdd,0xee,0xff,0x01,
            0x00,
            0x00, 0x06, 0xc0, 0x2f, 0x00, 0x2f, 0x00, 0x35,
            0x01, 0x00,
            0x00, 0x00
        };

        // Defeats corporate/campus transparent firewall proxies (FortiGate, Palo Alto, etc.) that spoof TCP SYN-ACK on 80/443 for dead hosts
        internal static async Task<bool> VerifyHttpOrTlsAsync(TcpClient tcp, string host, int port, int timeoutMs, CancellationToken ct)
        {
            try
            {
                NetworkStream ns = tcp.GetStream();
                byte[] sendBuf = (port == 443)
                    ? _tlsClientHello
                    : Encoding.ASCII.GetBytes("HEAD / HTTP/1.0\r\nHost: " + host + "\r\n\r\n");
                Task wt = ns.WriteAsync(sendBuf, 0, sendBuf.Length);
                Task wWin = await Task.WhenAny(wt, Task.Delay(timeoutMs, ct)).ConfigureAwait(false);
                if (wWin != wt || wt.Status != TaskStatus.RanToCompletion) { if (!wt.IsCompleted) ObserveTask(wt); return false; }

                byte[] buf = new byte[24];
                Task<int> rt = ns.ReadAsync(buf, 0, buf.Length);
                Task rWin = await Task.WhenAny(rt, Task.Delay(timeoutMs, ct)).ConfigureAwait(false);
                if (rWin != rt || rt.Status != TaskStatus.RanToCompletion) { if (!rt.IsCompleted) ObserveTask(rt); return false; }

                int n = rt.Result;
                if (port == 443)
                {
                    return (n >= 2 && (buf[0] == 0x16 || buf[0] == 0x15) && buf[1] == 0x03);
                }
                if (n >= 5)
                {
                    string head = Encoding.ASCII.GetString(buf, 0, n);
                    if (head.StartsWith("HTTP/", StringComparison.OrdinalIgnoreCase) && !head.Contains(" 502") && !head.Contains(" 504"))
                        return true;
                }
            }
            catch { }
            return false;
        }

        private static bool VerifyHttpOrTlsSync(TcpClient tcp, string host, int port, int timeoutMs)
        {
            try
            {
                NetworkStream ns = tcp.GetStream();
                ns.ReadTimeout = timeoutMs;
                ns.WriteTimeout = timeoutMs;
                byte[] sendBuf = (port == 443)
                    ? _tlsClientHello
                    : Encoding.ASCII.GetBytes("HEAD / HTTP/1.0\r\nHost: " + host + "\r\n\r\n");
                ns.Write(sendBuf, 0, sendBuf.Length);
                byte[] buf = new byte[24];
                int n = ns.Read(buf, 0, buf.Length);
                if (port == 443)
                {
                    return (n >= 2 && (buf[0] == 0x16 || buf[0] == 0x15) && buf[1] == 0x03);
                }
                if (n >= 5)
                {
                    string head = Encoding.ASCII.GetString(buf, 0, n);
                    return head.StartsWith("HTTP/", StringComparison.OrdinalIgnoreCase) && !head.Contains(" 502") && !head.Contains(" 504");
                }
            }
            catch { }
            return false;
        }

        private static async Task<long> TryTcpAsyncMs(IPAddress addr, int port, int timeoutMs)
        {
            Stopwatch sw = Stopwatch.StartNew();
            TcpClient tcp = new TcpClient();
            try
            {
                Task ct = tcp.ConnectAsync(addr, port);
                Task winner = await Task.WhenAny(ct, Task.Delay(timeoutMs)).ConfigureAwait(false);
                if (winner == ct && ct.Status == TaskStatus.RanToCompletion && tcp.Connected)
                {
                    if (port == 443 || port == 80 || port == 8080)
                    {
                        bool ok = await VerifyHttpOrTlsAsync(tcp, addr.ToString(), port, Math.Min(timeoutMs, 750), CancellationToken.None).ConfigureAwait(false);
                        if (!ok) return -1;
                    }
                    sw.Stop();
                    return sw.ElapsedMilliseconds;
                }
                if (!ct.IsCompleted) ObserveTask(ct);
            }
            catch { }
            finally { try { tcp.Close(); } catch { } }
            return -1;
        }

        private static bool TryTcpQuick(string host, int port, int timeoutMs, out long ms)
        {
            ms = -1;
            Stopwatch sw = Stopwatch.StartNew();
            try
            {
                using (TcpClient tcp = new TcpClient())
                {
                    IAsyncResult ar = tcp.BeginConnect(host, port, null, null);
                    if (ar.AsyncWaitHandle.WaitOne(timeoutMs))
                    {
                        tcp.EndConnect(ar);
                        if (port == 443 || port == 80 || port == 8080)
                        {
                            if (!VerifyHttpOrTlsSync(tcp, host, port, Math.Min(timeoutMs, 750))) return false;
                        }
                        sw.Stop();
                        ms = sw.ElapsedMilliseconds;
                        return true;
                    }
                }
            }
            catch { }
            return false;
        }

        private static bool TryPingQuick(string host, int timeoutMs, out long ms)
        {
            ms = -1;
            try
            {
                using (Ping p = new Ping())
                {
                    PingReply rep = p.Send(host, timeoutMs);
                    if (rep != null && rep.Status == IPStatus.Success)
                    {
                        ms = rep.RoundtripTime;
                        return true;
                    }
                }
            }
            catch { }
            return false;
        }

        private static void ProbeAuto(TargetEntry t, int timeoutMs, PingCheckResult r)
        {
            string cached;
            long ms;
            // 1. Sticky fast-path: test only the last known working method first (no port scanning)
            if (_autoSticky.TryGetValue(t.ProbeHost, out cached) && !string.IsNullOrEmpty(cached))
            {
                if (cached == "PING")
                {
                    if (TryPingQuick(t.ProbeHost, timeoutMs, out ms))
                    {
                        r.Success = true; r.RoundtripMs = ms; r.StatusText = "PING";
                        return;
                    }
                }
                else if (cached.StartsWith("TCP:"))
                {
                    int cp;
                    if (int.TryParse(cached.Substring(4), out cp) && TryTcpQuick(t.ProbeHost, cp, timeoutMs, out ms))
                    {
                        r.Success = true; r.RoundtripMs = ms; r.StatusText = cached;
                        return;
                    }
                }
            }

            // 2. Discovery / fallback: try ICMP Ping first (if not just tried as cached)
            if (cached != "PING" && TryPingQuick(t.ProbeHost, Math.Min(timeoutMs, 1000), out ms))
            {
                _autoSticky[t.ProbeHost] = "PING";
                r.Success = true; r.RoundtripMs = ms; r.StatusText = "PING";
                return;
            }

            // 3. Probe all common management & service ports concurrently (sticky fallback)
            IPAddress addr = null;
            if (!IPAddress.TryParse(t.ProbeHost, out addr))
            {
                try
                {
                    IPAddress[] list = Dns.GetHostAddresses(t.ProbeHost);
                    if (list != null && list.Length > 0) addr = list[0];
                }
                catch { }
            }
            if (addr != null)
            {
                int portTimeout = Math.Min(timeoutMs, 1000);
                Task<long>[] tasks = new Task<long>[_autoPorts.Length];
                for (int i = 0; i < _autoPorts.Length; i++) tasks[i] = TryTcpAsyncMs(addr, _autoPorts[i], portTimeout);
                try { Task.WaitAll(tasks); } catch { }

                for (int i = 0; i < _autoPorts.Length; i++)
                {
                    if (tasks[i].Status == TaskStatus.RanToCompletion && tasks[i].Result >= 0)
                    {
                        string method = "TCP:" + _autoPorts[i];
                        _autoSticky[t.ProbeHost] = method;
                        r.Success = true; r.RoundtripMs = tasks[i].Result; r.StatusText = method;
                        return;
                    }
                }
            }

            r.Success = false;
            r.RoundtripMs = -1;
            r.StatusText = "NoReply";
        }

        public static PingCheckResult ProbeTarget(TargetEntry t, int timeoutMs)
        {
            PingCheckResult r = new PingCheckResult();
            r.Kind = t.Kind;
            r.Host = t.Host;
            r.Alias = t.Alias;
            r.Display = t.Display;
            r.Paused = t.Paused;
            r.RoundtripMs = -1;
            r.SslDaysLeft = -999;
            if (t.Paused)
            {
                r.Success = true;
                r.StatusText = "Paused";
                r.CheckedAt = DateTime.Now;
                return r;
            }

            Stopwatch sw = Stopwatch.StartNew();
            try
            {
                if (t.Kind == "AUTO")
                {
                    ProbeAuto(t, timeoutMs, r);
                }
                else if (t.Kind == "TCP")
                {
                    using (TcpClient tcp = new TcpClient())
                    {
                        IAsyncResult ar = tcp.BeginConnect(t.ProbeHost, t.Port, null, null);
                        if (ar.AsyncWaitHandle.WaitOne(timeoutMs))
                        {
                            tcp.EndConnect(ar);
                            bool verified = true;
                            if (t.Port == 443 || t.Port == 80 || t.Port == 8080)
                            {
                                verified = VerifyHttpOrTlsSync(tcp, t.ProbeHost, t.Port, Math.Min(timeoutMs, 900));
                            }
                            if (verified)
                            {
                                sw.Stop();
                                r.Success = true;
                                r.RoundtripMs = sw.ElapsedMilliseconds;
                                r.StatusText = "TCP :" + t.Port;
                            }
                            else
                            {
                                r.Success = false;
                                r.StatusText = "NoReply";
                            }
                        }
                        else
                        {
                            r.Success = false;
                            r.StatusText = "Timeout";
                        }
                    }
                }
                else if (t.Kind == "HTTP" || t.Kind == "HTTPS")
                {
                    EnsureTls12();
                    int httpTimeout = Math.Max(timeoutMs, 4000);
                    HttpWebRequest req = (HttpWebRequest)WebRequest.Create(t.ProbeHost);
                    req.Method = "GET";
                    req.Timeout = httpTimeout;
                    req.ReadWriteTimeout = httpTimeout;
                    req.AllowAutoRedirect = true;
                    req.UserAgent = "NetPulseMonitor/2.0";
                    int sslDays = -999;
                    if (t.Kind == "HTTPS")
                    {
                        req.ServerCertificateValidationCallback = delegate(object sender, X509Certificate cert, X509Chain chain, SslPolicyErrors errs)
                        {
                            if (cert != null)
                            {
                                try
                                {
                                    X509Certificate2 c2 = new X509Certificate2(cert);
                                    sslDays = (int)Math.Floor((c2.NotAfter - DateTime.Now).TotalDays);
                                }
                                catch { }
                            }
                            return errs == SslPolicyErrors.None;
                        };
                    }
                    try
                    {
                        using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
                        {
                            sw.Stop();
                            int code = (int)resp.StatusCode;
                            r.Success = (code >= 200 && code < 400);
                            r.RoundtripMs = sw.ElapsedMilliseconds;
                            r.SslDaysLeft = sslDays;
                            r.StatusText = "HTTP " + code;
                        }
                    }
                    catch (WebException wex)
                    {
                        sw.Stop();
                        r.SslDaysLeft = sslDays;
                        HttpWebResponse errResp = wex.Response as HttpWebResponse;
                        if (errResp != null)
                        {
                            int code = (int)errResp.StatusCode;
                            r.Success = false;
                            r.RoundtripMs = sw.ElapsedMilliseconds;
                            r.StatusText = "HTTP " + code;
                            errResp.Close();
                        }
                        else
                        {
                            r.Success = false;
                            r.StatusText = wex.Status.ToString();
                        }
                    }
                }
                else if (t.Kind == "DNS")
                {
                    IPAddress dnsIp;
                    if (IPAddress.TryParse(t.ProbeHost, out dnsIp))
                    {
                        // Standard 17-byte RFC 1035 root NS query (works even on offline/internal AD DNS servers)
                        byte[] q = new byte[] { 0x4A, 0x7C, 0x01, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x01 };
                        using (UdpClient udp = new UdpClient(dnsIp.AddressFamily))
                        {
                            udp.Client.SendTimeout = timeoutMs;
                            udp.Client.ReceiveTimeout = timeoutMs;
                            IPEndPoint ep = new IPEndPoint(dnsIp, 53);
                            udp.Send(q, q.Length, ep);
                            IPEndPoint remote = new IPEndPoint(dnsIp.AddressFamily == AddressFamily.InterNetworkV6 ? IPAddress.IPv6Any : IPAddress.Any, 0);
                            byte[] resp = udp.Receive(ref remote);
                            sw.Stop();
                            bool valid = (resp != null && resp.Length >= 12 && resp[0] == 0x4A && resp[1] == 0x7C && (resp[2] & 0x80) != 0);
                            r.Success = valid;
                            r.RoundtripMs = valid ? sw.ElapsedMilliseconds : -1;
                            r.StatusText = valid ? "DNS :53" : "Invalid";
                        }
                    }
                    else
                    {
                        IAsyncResult ar = Dns.BeginGetHostAddresses(t.ProbeHost, null, null);
                        if (ar.AsyncWaitHandle.WaitOne(timeoutMs))
                        {
                            IPAddress[] ips = Dns.EndGetHostAddresses(ar);
                            sw.Stop();
                            r.Success = (ips != null && ips.Length > 0);
                            r.RoundtripMs = r.Success ? sw.ElapsedMilliseconds : -1;
                            r.StatusText = r.Success ? ips[0].ToString() : "NoRecord";
                        }
                        else
                        {
                            r.Success = false;
                            r.StatusText = "Timeout";
                        }
                    }
                }
                else
                {
                    using (Ping p = new Ping())
                    {
                        PingReply rep = p.Send(t.ProbeHost, timeoutMs);
                        r.Success = (rep != null && rep.Status == IPStatus.Success);
                        r.RoundtripMs = r.Success ? rep.RoundtripTime : -1;
                        r.StatusText = rep != null ? rep.Status.ToString() : "NoReply";
                    }
                }
            }
            catch (SocketException sex)
            {
                r.Success = false;
                r.RoundtripMs = -1;
                if (sex.SocketErrorCode == SocketError.TimedOut) r.StatusText = "Timeout";
                else if (sex.SocketErrorCode == SocketError.ConnectionRefused) r.StatusText = "Refused";
                else if (sex.SocketErrorCode == SocketError.HostNotFound) r.StatusText = "HostNotFound";
                else r.StatusText = sex.SocketErrorCode.ToString();
            }
            catch (Exception ex)
            {
                r.Success = false;
                r.RoundtripMs = -1;
                SocketException innerSex = ex.InnerException as SocketException;
                if (innerSex != null)
                {
                    if (innerSex.SocketErrorCode == SocketError.TimedOut) r.StatusText = "Timeout";
                    else if (innerSex.SocketErrorCode == SocketError.ConnectionRefused) r.StatusText = "Refused";
                    else r.StatusText = innerSex.SocketErrorCode.ToString();
                }
                else r.StatusText = ex.InnerException != null ? ex.InnerException.Message : ex.Message;
            }
            r.CheckedAt = DateTime.Now;
            return r;
        }

        public static void PingBatchAsync(Control ui, TargetEntry[] targets, int timeoutMs, Action<PingCheckResult[]> onDone)
        {
            if (targets == null) targets = new TargetEntry[0];
            Task.Run(delegate
            {
                PingCheckResult[] results = new PingCheckResult[targets.Length];
                ParallelOptions po = new ParallelOptions();
                po.MaxDegreeOfParallelism = 32;
                Parallel.For(0, targets.Length, po, delegate(int idx)
                {
                    results[idx] = ProbeTarget(targets[idx], timeoutMs);
                });
                if (ui != null && !ui.IsDisposed && ui.IsHandleCreated)
                {
                    try { ui.BeginInvoke((Action)delegate { if (onDone != null) onDone(results); }); } catch { }
                }
            });
        }

        public static Dictionary<string, string> LoadReportStrings(string langCode, string baseDir)
        {
            Dictionary<string, Dictionary<string, string>> all = new Dictionary<string, Dictionary<string, string>>(StringComparer.OrdinalIgnoreCase);
                        all["en"] = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase) {
                { "lblAlias", "Alias" },
                { "lblTarget", "Target" },
                { "lblTargets", "Configured Targets" },
                { "lblStatus", "Status" },
                { "lblTimestamp", "Timestamp" },
                { "footerGenerated", "This automated report was generated by {0}." },
                { "footerCodedBy", "Coded by {0}" },
                { "testSubject", "{0}: Connection Test" },
                { "testHeading", "Connection Test" },
                { "testSubheading", "{0} Automated Notification" },
                { "testStatus", "SUCCESS" },
                { "testDetail", "Your SMTP settings are correctly configured and ready to send {0} alerts." },
                { "downSubject", "Alert [{0}]: {1}" },
                { "downHeading", "Target Unreachable!" },
                { "downStatus", "FAILED (DOWN)" },
                { "downDetail", "Target failed {0} consecutive {1} check(s). Last result: {2}" },
                { "recSubject", "RECOVERY: {0}" },
                { "recHeading", "Target Restored" },
                { "recStatus", "RECOVERED (UP)" },
                { "recDetail", "Target is reachable again after {0} consecutive failed check(s). ({1})" },
                { "sslSubject", "SSL WARNING: {0}" },
                { "sslHeading", "SSL Certificate Warning" },
                { "sslStatus", "SSL EXPIRING SOON" },
                { "sslDetail", "The SSL/TLS certificate expires in {0} day(s). Please renew it before expiration." },
                { "resTimedOut", "Timed out" },
                { "resSuccess", "Success" },
                { "resHostUnreachable", "Destination host unreachable" },
                { "resNetUnreachable", "Destination network unreachable" },
                { "resRefused", "Connection refused (port closed)" },
                { "resHostNotFound", "Host not found" },
                { "resNoReply", "No response" },
                { "resTtlExpired", "TTL expired" },
                { "resPortOpen", "Open" },
                { "sumSubject", "{0}: Daily Uptime Summary ({1})" },
                { "sumHeading", "Daily Uptime Summary Report" },
                { "sumTargets", "Targets" },
                { "sumAvgUptime", "Average Uptime" },
                { "sumColMethod", "Method" },
                { "sumColUptime", "Uptime" },
                { "sumColOutages", "Outages" },
                { "sumColAvgMs", "Avg Latency" },
                { "sumPaused", "PAUSED" },
            };
            all["tr"] = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase) {
                { "lblAlias", "Takma Ad" },
                { "lblTarget", "Hedef" },
                { "lblTargets", "Yap\u0131land\u0131r\u0131lm\u0131\u015f Hedefler" },
                { "lblStatus", "Durum" },
                { "lblTimestamp", "Zaman Damgas\u0131" },
                { "footerGenerated", "Bu otomatik rapor {0} taraf\u0131ndan olu\u015fturuldu." },
                { "footerCodedBy", "{0} taraf\u0131ndan kodlanm\u0131\u015ft\u0131r" },
                { "testSubject", "{0}: Ba\u011flant\u0131 Testi" },
                { "testHeading", "Ba\u011flant\u0131 Testi" },
                { "testSubheading", "{0} Otomatik Bildirim" },
                { "testStatus", "BA\u015eARILI" },
                { "testDetail", "SMTP ayarlar\u0131n\u0131z do\u011fru yap\u0131land\u0131r\u0131ld\u0131 ve {0} uyar\u0131lar\u0131n\u0131 g\u00f6ndermeye haz\u0131r." },
                { "downSubject", "Kesinti [{0}]: {1}" },
                { "downHeading", "Hedefe Eri\u015filemiyor!" },
                { "downStatus", "ER\u0130\u015e\u0130LEM\u0130YOR (KAPALI)" },
                { "downDetail", "Hedef art arda {0} adet {1} kontrol\u00fcnde ba\u015far\u0131s\u0131z oldu. Son yan\u0131t: {2}" },
                { "recSubject", "D\u00dcZELME: {0}" },
                { "recHeading", "Hedef Yeniden Eri\u015filebilir" },
                { "recStatus", "D\u00dcZELD\u0130 (A\u00c7IK)" },
                { "recDetail", "Hedef {0} ba\u015far\u0131s\u0131z kontrol\u00fcn ard\u0131ndan yeniden eri\u015filebilir duruma geldi. ({1})" },
                { "sslSubject", "SSL UYARISI: {0}" },
                { "sslHeading", "SSL Sertifika Uyar\u0131s\u0131" },
                { "sslStatus", "SSL S\u00dcRES\u0130 DOLMAK \u00dcZERE" },
                { "sslDetail", "SSL/TLS sertifikas\u0131n\u0131n s\u00fcresinin dolmas\u0131na {0} g\u00fcn kald\u0131. L\u00fctfen s\u00fcresi dolmadan yenileyin." },
                { "resTimedOut", "Zaman a\u015f\u0131m\u0131" },
                { "resSuccess", "Ba\u015far\u0131l\u0131" },
                { "resHostUnreachable", "Hedef cihaza ula\u015f\u0131lam\u0131yor" },
                { "resNetUnreachable", "Hedef a\u011fa ula\u015f\u0131lam\u0131yor" },
                { "resRefused", "Ba\u011flant\u0131 reddedildi (port kapal\u0131)" },
                { "resHostNotFound", "Alan ad\u0131 \u00e7\u00f6z\u00fcmlenemedi" },
                { "resNoReply", "Yan\u0131t al\u0131namad\u0131" },
                { "resTtlExpired", "TTL s\u00fcresi doldu" },
                { "resPortOpen", "A\u00e7\u0131k" },
                { "sumSubject", "{0}: G\u00fcnl\u00fck Durum \u00d6zeti ({1})" },
                { "sumHeading", "G\u00fcnl\u00fck Uptime \u00d6zet Raporu" },
                { "sumTargets", "Hedef Say\u0131s\u0131" },
                { "sumAvgUptime", "Ortalama Uptime" },
                { "sumColMethod", "Y\u00f6ntem" },
                { "sumColUptime", "Uptime" },
                { "sumColOutages", "Kesinti" },
                { "sumColAvgMs", "Ort. Gecikme" },
                { "sumPaused", "DURAKLATILDI" },
            };

            string code = NormalizeLangCode(langCode);
            Dictionary<string, string> res = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            Dictionary<string, string> enMap;
            if (all.TryGetValue("en", out enMap))
                foreach (KeyValuePair<string, string> kv in enMap) res[kv.Key] = kv.Value;

            Dictionary<string, string> langMap;
            if (code != "en" && all.TryGetValue(code, out langMap))
                foreach (KeyValuePair<string, string> kv in langMap) res[kv.Key] = kv.Value;

            // Optional external override: <appDir>\report_lang\<code>.ini
            if (!string.IsNullOrEmpty(baseDir))
            {
                try
                {
                    string extPath = Path.Combine(Path.Combine(baseDir, "report_lang"), code + ".ini");
                    if (File.Exists(extPath))
                    {
                        using (FileStream fs = new FileStream(extPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
                        using (StreamReader sr = new StreamReader(fs, Encoding.UTF8))
                        {
                            string line;
                            while ((line = sr.ReadLine()) != null)
                            {
                                string r = line.Trim();
                                if (string.IsNullOrEmpty(r) || r.StartsWith("#") || r.StartsWith(";") || r.StartsWith("[")) continue;
                                int eq = r.IndexOf('=');
                                if (eq > 0) res[r.Substring(0, eq).Trim()] = r.Substring(eq + 1).Trim().Replace("\\n", "\n");
                            }
                        }
                    }
                }
                catch { }
            }
            return res;
        }

        private static string NormalizeLangCode(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw)) return "en";
            string s = raw.Trim().ToLowerInvariant();
            if (s == "turkish" || s == "t\u00fcrk\u00e7e") return "tr";
            if (s == "english") return "en";
            return s;
        }

        private static string RT(Dictionary<string, string> map, string key, params object[] args)
        {
            string val;
            if (map == null || !map.TryGetValue(key, out val) || string.IsNullOrEmpty(val)) val = key;
            if (args != null && args.Length > 0)
            {
                try { return string.Format(val, args); } catch { return val; }
            }
            return val;
        }

        public static string BuildTestMailHtml(string langCode, string baseDir, string targetSummaryHtml, out string subject)
        {
            Dictionary<string, string> rm = LoadReportStrings(langCode, baseDir);
            string app = "NetPulse Monitor";
            subject = RT(rm, "testSubject", app);
            string ts = WebUtility.HtmlEncode(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            string genHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerGenerated")), "<b>" + app + "</b>");
            string codedHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerCodedBy")), "<b>Abdullah ERT&Uuml;RK</b>");

            return string.Format(
                "<html><body style='font-family:Segoe UI,Tahoma,Arial,sans-serif;color:#1e293b;line-height:1.6;background-color:#f1f5f9;padding:24px;'>" +
                "<div style='max-width:600px;margin:0 auto;background:#ffffff;padding:36px;border-radius:12px;box-shadow:0 6px 20px rgba(15,23,42,0.08);border-top:5px solid #6366f1;'>" +
                "<h2 style='color:#4f46e5;margin-top:0;margin-bottom:8px;'>{0}</h2>" +
                "<p style='margin:0 0 18px 0;color:#64748b;font-size:13px;'>{1}</p>" +
                "<hr style='border:0;border-top:1px solid #e2e8f0;margin:18px 0;'>" +
                "<p style='font-size:15px;'><b>{2}:</b> <span style='color:#16a34a;font-weight:600;'>{3}</span></p>" +
                "<p style='font-size:14px;'><b>{4}:</b> {5}</p>" +
                "<p style='font-size:14px;'><b>{6}:</b><br>{7}</p>" +
                "<div style='background:#eef2ff;color:#312e81;padding:14px 16px;border-left:4px solid #6366f1;border-radius:6px;margin:20px 0;'>{8}</div>" +
                "<p style='font-size:12px;color:#64748b;margin-top:32px;'>{9}<br>{10}<br>" +
                "<a href='https://github.com/abdullah-erturk' style='color:#4f46e5;text-decoration:none;'>github.com/abdullah-erturk</a> &middot; " +
                "<a href='https://erturk-dev.netlify.app' style='color:#4f46e5;text-decoration:none;'>erturk-dev.netlify.app</a></p>" +
                "</div></body></html>",
                WebUtility.HtmlEncode(RT(rm, "testHeading")),
                WebUtility.HtmlEncode(RT(rm, "testSubheading", app)),
                WebUtility.HtmlEncode(RT(rm, "lblStatus")),
                WebUtility.HtmlEncode(RT(rm, "testStatus")),
                WebUtility.HtmlEncode(RT(rm, "lblTimestamp")),
                ts,
                WebUtility.HtmlEncode(RT(rm, "lblTargets")),
                targetSummaryHtml,
                WebUtility.HtmlEncode(RT(rm, "testDetail", app)),
                genHtml,
                codedHtml);
        }

        private static bool IsVirtualAdapter(NetworkInterface ni)
        {
            string s = ((ni.Name ?? "") + " " + (ni.Description ?? "")).ToLowerInvariant();
            return s.Contains("virtual") || s.Contains("vmware") || s.Contains("vmnet") ||
                   s.Contains("hyper-v") || s.Contains("vethernet") || s.Contains("wsl") ||
                   s.Contains("docker") || s.Contains("vbox") || s.Contains("loopback") ||
                   s.Contains("tap-") || s.Contains("tailscale") || s.Contains("zerotier");
        }

        private static string GetPrimaryRouteIp()
        {
            try
            {
                using (Socket s = new Socket(AddressFamily.InterNetwork, SocketType.Dgram, ProtocolType.Udp))
                {
                    s.Connect("8.8.8.8", 53);
                    IPEndPoint ep = s.LocalEndPoint as IPEndPoint;
                    if (ep != null && !IPAddress.IsLoopback(ep.Address))
                    {
                        byte[] b = ep.Address.GetAddressBytes();
                        if (!(b[0] == 169 && b[1] == 254)) return ep.Address.ToString();
                    }
                }
            }
            catch { }
            return null;
        }

        public static string GetDefaultSubnetPrefix()
        {
            string routeIp = GetPrimaryRouteIp();
            if (!string.IsNullOrEmpty(routeIp))
            {
                string[] parts = routeIp.Split('.');
                if (parts.Length == 4) return parts[0] + "." + parts[1] + "." + parts[2];
            }
            string[] all = GetLocalSubnets();
            if (all.Length > 0)
            {
                int sep = all[0].IndexOf('|');
                if (sep > 0) return all[0].Substring(0, sep);
            }
            return "192.168.1";
        }

        // Returns "prefix|AdapterName (IP)" ordered with active default-route physical adapter first
        public static string[] GetLocalSubnets()
        {
            List<string> primary = new List<string>();
            List<string> physical = new List<string>();
            List<string> virtuals = new List<string>();
            HashSet<string> seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            string routeIp = GetPrimaryRouteIp();

            try
            {
                foreach (NetworkInterface ni in NetworkInterface.GetAllNetworkInterfaces())
                {
                    if (ni.OperationalStatus != OperationalStatus.Up) continue;
                    if (ni.NetworkInterfaceType == NetworkInterfaceType.Loopback || ni.NetworkInterfaceType == NetworkInterfaceType.Tunnel) continue;
                    IPInterfaceProperties props = ni.GetIPProperties();
                    bool hasGw = props.GatewayAddresses.Count > 0;
                    bool isVirt = IsVirtualAdapter(ni);
                    foreach (UnicastIPAddressInformation ua in props.UnicastAddresses)
                    {
                        if (ua.Address.AddressFamily != AddressFamily.InterNetwork || IPAddress.IsLoopback(ua.Address)) continue;
                        byte[] b = ua.Address.GetAddressBytes();
                        if (b[0] == 169 && b[1] == 254) continue;
                        string ip = ua.Address.ToString();
                        string pfx = b[0] + "." + b[1] + "." + b[2];
                        if (!seen.Add(pfx)) continue;
                        string entry = pfx + "|" + ni.Name + " (" + ip + ")";
                        if (!string.IsNullOrEmpty(routeIp) && ip == routeIp) primary.Add(entry);
                        else if (!isVirt && hasGw) physical.Insert(0, entry);
                        else if (!isVirt) physical.Add(entry);
                        else virtuals.Add(entry);
                    }
                }
            }
            catch { }

            List<string> result = new List<string>();
            result.AddRange(primary);
            result.AddRange(physical);
            result.AddRange(virtuals);
            return result.ToArray();
        }

        public static ScanSession StartSubnetScan(string prefix, int startHost, int endHost, bool scanPorts, bool resolveDns)
        {
            ScanSession session = new ScanSession();
            session.Start(prefix, startHost, endHost, scanPorts, resolveDns);
            return session;
        }

        public static PortProbeSession StartPortProbe(string host, int[] ports, int timeoutMs)
        {
            PortProbeSession session = new PortProbeSession();
            session.Start(host, ports, timeoutMs);
            return session;
        }

        public static void SendSummaryMailAsync(Control ui, string server, int port, string user, string pass,
            string senderAddr, string[] recipients, string tableRowsHtml, double avgUptime, int totalTargets,
            string langCode, string baseDir, Action<string> onDone)
        {
            Task.Run(delegate
            {
                string err = null;
                try
                {
                    Dictionary<string, string> rm = LoadReportStrings(langCode, baseDir);
                    string app = "NetPulse Monitor";
                    string subject = RT(rm, "sumSubject", app, DateTime.Now.ToString("yyyy-MM-dd"));
                    string ts = WebUtility.HtmlEncode(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
                    string genHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerGenerated")), "<b>" + app + "</b>");
                    string codedHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerCodedBy")), "<b>Abdullah ERT&Uuml;RK</b>");
                    string avgColor = avgUptime >= 99.0 ? "#16a34a" : (avgUptime >= 95.0 ? "#d97706" : "#dc2626");

                    string html = string.Format(
                        "<html><body style='font-family:Segoe UI,Tahoma,Arial,sans-serif;color:#1e293b;line-height:1.5;background-color:#f1f5f9;padding:24px;'>" +
                        "<div style='max-width:680px;margin:0 auto;background:#ffffff;padding:32px;border-radius:12px;box-shadow:0 6px 20px rgba(15,23,42,0.08);border-top:5px solid #4f46e5;'>" +
                        "<h2 style='color:#4f46e5;margin-top:0;margin-bottom:6px;'>{0}</h2>" +
                        "<p style='margin:0 0 16px 0;color:#64748b;font-size:13px;'>{1}: {2} &middot; {3}: <b>{4}</b> &middot; {5}: <b style='color:{6};'>{7:F2}%</b></p>" +
                        "<table style='width:100%;border-collapse:collapse;font-size:13px;margin-top:12px;'>" +
                        "<thead><tr style='background:#f8fafc;color:#475569;text-align:left;border-bottom:2px solid #e2e8f0;'>" +
                        "<th style='padding:8px 10px;'>{8}</th><th style='padding:8px 10px;'>{9}</th><th style='padding:8px 10px;'>{10}</th><th style='padding:8px 10px;'>{11}</th><th style='padding:8px 10px;'>{12}</th></tr></thead>" +
                        "<tbody>{13}</tbody></table>" +
                        "<p style='font-size:12px;color:#64748b;margin-top:28px;'>{14}<br>{15}<br>" +
                        "<a href='https://github.com/abdullah-erturk' style='color:#4f46e5;text-decoration:none;'>github.com/abdullah-erturk</a> &middot; " +
                        "<a href='https://erturk-dev.netlify.app' style='color:#4f46e5;text-decoration:none;'>erturk-dev.netlify.app</a></p>" +
                        "</div></body></html>",
                        WebUtility.HtmlEncode(RT(rm, "sumHeading")),
                        WebUtility.HtmlEncode(RT(rm, "lblTimestamp")), ts,
                        WebUtility.HtmlEncode(RT(rm, "sumTargets")), totalTargets,
                        WebUtility.HtmlEncode(RT(rm, "sumAvgUptime")), avgColor, avgUptime,
                        WebUtility.HtmlEncode(RT(rm, "lblTarget")),
                        WebUtility.HtmlEncode(RT(rm, "sumColMethod")),
                        WebUtility.HtmlEncode(RT(rm, "sumColUptime")),
                        WebUtility.HtmlEncode(RT(rm, "sumColOutages")),
                        WebUtility.HtmlEncode(RT(rm, "sumColAvgMs")),
                        tableRowsHtml,
                        genHtml, codedHtml);

                    SmtpSender.Send(server, port, user, pass, senderAddr, app, recipients, subject, html, 15000);
                }
                catch (Exception ex)
                {
                    err = ex.InnerException != null ? (ex.Message + " (" + ex.InnerException.Message + ")") : ex.Message;
                }
                if (ui != null && !ui.IsDisposed && ui.IsHandleCreated)
                {
                    try { ui.BeginInvoke((Action)delegate { if (onDone != null) onDone(err); }); } catch { }
                }
            });
        }

        public static void SendTestMailAsync(Control ui, string server, int port, string user, string pass,
            string senderAddr, string[] recipients, string targetSummaryHtml, string langCode, string baseDir, Action<string> onDone)
        {
            Task.Run(delegate
            {
                string err = null;
                try
                {
                    string subject;
                    string html = BuildTestMailHtml(langCode, baseDir, targetSummaryHtml, out subject);
                    SmtpSender.Send(server, port, user, pass, senderAddr, "NetPulse Monitor", recipients, subject, html, 15000);
                }
                catch (Exception ex)
                {
                    err = ex.InnerException != null ? (ex.Message + " (" + ex.InnerException.Message + ")") : ex.Message;
                }
                if (ui != null && !ui.IsDisposed && ui.IsHandleCreated)
                {
                    try { ui.BeginInvoke((Action)delegate { if (onDone != null) onDone(err); }); } catch { }
                }
            });
        }
    }
}
'@

$ServiceSource = @'
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Net.NetworkInformation;
using System.Net.Security;
using System.Net.Sockets;
using System.Security.Authentication;
using System.Security.Cryptography;
using System.Security.Cryptography.X509Certificates;
using System.ServiceProcess;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

public class NetPulseMonitorSvc : ServiceBase
{
    private Thread _worker;
    private CancellationTokenSource _cts;
    private readonly object _stateLock = new object();
    private readonly object _logLock = new object();
    private readonly object _statsLock = new object();
    private static readonly ConcurrentDictionary<string, string> _autoSticky =
        new ConcurrentDictionary<string, string>(StringComparer.OrdinalIgnoreCase);
    private static readonly int[] _autoPorts = new int[] { 3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100 };

    private const int DefaultFailThreshold = 6;
    private const int DefaultCooldownMinutes = 30;
    private const int DefaultSslWarnDays = 14;
    private const int ProbeTimeoutMs = 3000;
    private const int MaxLogLines = 1000;

    private class TargetItem
    {
        public string Kind;      // "AUTO", "PING", "TCP", "HTTP", "HTTPS", "DNS"
        public string Host;      // Full spec before alias (without pause:)
        public string ProbeHost; // Host/IP/URL for probe
        public int Port;         // TCP port when Kind == "TCP"
        public string Alias;
        public bool Paused;
        public string Display
        {
            get { return string.IsNullOrEmpty(Alias) ? Host : (Alias + " (" + Host + ")"); }
        }
    }

    private class ProbeOutcome
    {
        public bool Ok;
        public long LatencyMs;
        public string Detail;
        public int SslDaysLeft; // -999 when not HTTPS / unavailable
    }

    private class StatEntry
    {
        public string Host;
        public string Kind;
        public string Alias;
        public long TotalChecks;
        public long OkChecks;
        public long Outages;
        public long SumMs;
        public long MsCount;
        public string LastStatus; // "UP", "DOWN", "PAUSED"
    }

    static void Main()
    {
        ServiceBase.Run(new NetPulseMonitorSvc());
    }

    public NetPulseMonitorSvc()
    {
        ServiceName = "NetPulseMonitorSvc";
        CanStop = true;
        CanShutdown = true;
    }

    protected override void OnStart(string[] args)
    {
        try { ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; } catch { }
        _cts = new CancellationTokenSource();
        _worker = new Thread(MonitorLoop);
        _worker.IsBackground = true;
        _worker.Start(_cts.Token);
    }

    protected override void OnStop()
    {
        try { RequestAdditionalTime(8000); } catch { }
        if (_cts != null)
        {
            try { _cts.Cancel(); } catch { }
        }
        if (_worker != null && _worker.IsAlive)
        {
            try { _worker.Join(5000); } catch { }
        }
        if (_cts != null)
        {
            try { _cts.Dispose(); } catch { }
            _cts = null;
        }
    }

    protected override void OnShutdown()
    {
        OnStop();
        base.OnShutdown();
    }

    private static Dictionary<string, string> ReadConfig(string path)
    {
        Dictionary<string, string> dict = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (!File.Exists(path)) return dict;
        try
        {
            using (FileStream fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
            using (StreamReader sr = new StreamReader(fs, Encoding.UTF8))
            {
                string line;
                while ((line = sr.ReadLine()) != null)
                {
                    string r = line.Trim();
                    if (string.IsNullOrEmpty(r) || r.StartsWith(";") || r.StartsWith("#") || r.StartsWith("[")) continue;
                    int eq = r.IndexOf('=');
                    if (eq > 0)
                    {
                        dict[r.Substring(0, eq).Trim()] = r.Substring(eq + 1).Trim();
                    }
                }
            }
        }
        catch { }
        return dict;
    }

    private static string GetValue(Dictionary<string, string> dict, string key, string fallback)
    {
        string val;
        return (dict != null && dict.TryGetValue(key, out val) && !string.IsNullOrEmpty(val)) ? val : fallback;
    }

    private static readonly byte[] _dpapiMagic = new byte[] {
        0x01, 0x00, 0x00, 0x00, 0xD0, 0x8C, 0x9D, 0xDF, 0x01, 0x15,
        0xD1, 0x11, 0x8C, 0x7A, 0x00, 0xC0, 0x4F, 0xC2, 0x97, 0xEB
    };

    private static bool IsDpapiBlob(string value, out byte[] raw)
    {
        raw = null;
        if (string.IsNullOrEmpty(value)) return false;
        if (value.StartsWith("DPAPI:", StringComparison.OrdinalIgnoreCase))
        {
            try { raw = Convert.FromBase64String(value.Substring(6)); } catch { raw = null; }
            return true;
        }
        try
        {
            byte[] b = Convert.FromBase64String(value);
            if (b.Length < 20) return false;
            for (int i = 0; i < 20; i++)
            {
                if (b[i] != _dpapiMagic[i]) return false;
            }
            raw = b;
            return true;
        }
        catch
        {
            return false;
        }
    }

    private string UnprotectSecret(string value, string logPath)
    {
        if (string.IsNullOrEmpty(value)) return "";
        byte[] raw;
        if (!IsDpapiBlob(value, out raw))
        {
            // Allow manually entered plaintext password in config.ini
            return value;
        }
        try
        {
            if (raw == null) throw new FormatException("Invalid DPAPI payload.");
            byte[] dec = ProtectedData.Unprotect(raw, null, DataProtectionScope.LocalMachine);
            return Encoding.UTF8.GetString(dec);
        }
        catch
        {
            if (!string.IsNullOrEmpty(logPath))
                WriteLog(logPath, "Config Warn: SMTP password could not be decrypted on this machine (DPAPI). Re-enter the password in NetPulse Monitor.");
            return "";
        }
    }

    private static bool IsIpOrIpPort(string s)
    {
        if (string.IsNullOrEmpty(s)) return false;
        IPAddress ip;
        if (IPAddress.TryParse(s, out ip)) return true;
        int col = s.LastIndexOf(':');
        if (col > 0 && col < s.Length - 1)
        {
            int p;
            if (int.TryParse(s.Substring(col + 1), out p) && p >= 1 && p <= 65535)
            {
                string left = s.Substring(0, col).Trim('[', ']');
                if (IPAddress.TryParse(left, out ip)) return true;
            }
        }
        return false;
    }

    private static readonly char[] _aliasLeadChars = new char[] { ' ', '\t', '-', '\u2013', '\u2014', '|', '#', '=', ':', '/', ',' };

    private static List<TargetItem> ParseTargets(string raw)
    {
        List<TargetItem> list = new List<TargetItem>();
        if (string.IsNullOrEmpty(raw)) return list;
        string[] entries = raw.Split(new char[] { ';', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
        foreach (string entry in entries)
        {
            string s = entry.Trim();
            if (string.IsNullOrEmpty(s)) continue;
            int sep = s.IndexOf('|');
            int sepLen = 1;
            if (sep < 0) sep = s.IndexOf('#');
            if (sep < 0)
            {
                int ws = s.IndexOfAny(new char[] { ' ', '\t' });
                if (ws > 0) { sep = ws; sepLen = 1; }
            }
            if (sep < 0)
            {
                int dash = s.IndexOfAny(new char[] { '-', '\u2013', '\u2014', '=' });
                if (dash > 0 && IsIpOrIpPort(s.Substring(0, dash).Trim()))
                {
                    sep = dash; sepLen = 1;
                }
            }
            string spec, alias;
            if (sep >= 0)
            {
                spec = s.Substring(0, sep).Trim();
                alias = s.Substring(sep + sepLen).TrimStart(_aliasLeadChars).Trim();
            }
            else
            {
                spec = s;
                alias = "";
            }
            if (string.IsNullOrEmpty(spec)) continue;

            bool isPaused = false;
            if (spec.StartsWith("pause:", StringComparison.OrdinalIgnoreCase))
            {
                isPaused = true;
                spec = spec.Substring(6).Trim();
                if (string.IsNullOrEmpty(spec)) continue;
            }

            TargetItem item = new TargetItem();
            item.Host = spec;
            item.Alias = alias;
            item.Paused = isPaused;
            item.Kind = "PING";
            item.ProbeHost = spec;
            item.Port = 0;

            if (spec.StartsWith("auto://", StringComparison.OrdinalIgnoreCase))
            {
                item.Kind = "AUTO";
                item.ProbeHost = spec.Substring(7).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            {
                item.Kind = "HTTPS";
                item.ProbeHost = spec;
            }
            else if (spec.StartsWith("http://", StringComparison.OrdinalIgnoreCase))
            {
                item.Kind = "HTTP";
                item.ProbeHost = spec;
            }
            else if (spec.StartsWith("dns://", StringComparison.OrdinalIgnoreCase))
            {
                item.Kind = "DNS";
                item.ProbeHost = spec.Substring(6).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("ping://", StringComparison.OrdinalIgnoreCase))
            {
                item.Kind = "PING";
                item.ProbeHost = spec.Substring(7).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("tcp://", StringComparison.OrdinalIgnoreCase))
            {
                string body = spec.Substring(6).Trim().TrimEnd('/');
                item.Kind = "TCP";
                int col = body.LastIndexOf(':');
                int port;
                if (col > 0 && int.TryParse(body.Substring(col + 1), out port) && port >= 1 && port <= 65535)
                {
                    item.ProbeHost = body.Substring(0, col).Trim('[', ']');
                    item.Port = port;
                }
                else
                {
                    item.ProbeHost = body;
                    item.Port = 80;
                }
            }
            else
            {
                int col = spec.LastIndexOf(':');
                int firstCol = spec.IndexOf(':');
                if (col > 0 && (firstCol == col || (spec.StartsWith("[") && spec.IndexOf("]:") > 0)))
                {
                    int port;
                    if (int.TryParse(spec.Substring(col + 1), out port) && port >= 1 && port <= 65535)
                    {
                        item.Kind = "TCP";
                        item.ProbeHost = spec.Substring(0, col).Trim('[', ']');
                        item.Port = port;
                    }
                }
            }

            if (!string.IsNullOrEmpty(item.ProbeHost)) list.Add(item);
        }
        return list;
    }

    private static readonly byte[] _tlsClientHello = new byte[] {
        0x16, 0x03, 0x01, 0x00, 0x31,
        0x01, 0x00, 0x00, 0x2d, 0x03, 0x03,
        0x5a,0x1b,0x2c,0x3d,0x4e,0x5f,0x60,0x71,0x82,0x93,0xa4,0xb5,0xc6,0xd7,0xe8,0xf9,
        0x11,0x22,0x33,0x44,0x55,0x66,0x77,0x88,0x99,0xaa,0xbb,0xcc,0xdd,0xee,0xff,0x01,
        0x00,
        0x00, 0x06, 0xc0, 0x2f, 0x00, 0x2f, 0x00, 0x35,
        0x01, 0x00,
        0x00, 0x00
    };

    private static bool VerifyHttpOrTlsSync(TcpClient tcp, string host, int port, int timeoutMs)
    {
        try
        {
            NetworkStream ns = tcp.GetStream();
            ns.ReadTimeout = timeoutMs;
            ns.WriteTimeout = timeoutMs;
            byte[] sendBuf = (port == 443)
                ? _tlsClientHello
                : Encoding.ASCII.GetBytes("HEAD / HTTP/1.0\r\nHost: " + host + "\r\n\r\n");
            ns.Write(sendBuf, 0, sendBuf.Length);
            byte[] buf = new byte[24];
            int n = ns.Read(buf, 0, buf.Length);
            if (port == 443) return (n >= 2 && (buf[0] == 0x16 || buf[0] == 0x15) && buf[1] == 0x03);
            if (n >= 5)
            {
                string head = Encoding.ASCII.GetString(buf, 0, n);
                return head.StartsWith("HTTP/", StringComparison.OrdinalIgnoreCase) && !head.Contains(" 502") && !head.Contains(" 504");
            }
        }
        catch { }
        return false;
    }

    private static async Task<bool> VerifyHttpOrTlsAsync(TcpClient tcp, string host, int port, int timeoutMs)
    {
        try
        {
            NetworkStream ns = tcp.GetStream();
            byte[] sendBuf = (port == 443)
                ? _tlsClientHello
                : Encoding.ASCII.GetBytes("HEAD / HTTP/1.0\r\nHost: " + host + "\r\n\r\n");
            Task wt = ns.WriteAsync(sendBuf, 0, sendBuf.Length);
            Task wWin = await Task.WhenAny(wt, Task.Delay(timeoutMs)).ConfigureAwait(false);
            if (wWin != wt || wt.Status != TaskStatus.RanToCompletion) { if (!wt.IsCompleted) ObserveTask(wt); return false; }
            byte[] buf = new byte[24];
            Task<int> rt = ns.ReadAsync(buf, 0, buf.Length);
            Task rWin = await Task.WhenAny(rt, Task.Delay(timeoutMs)).ConfigureAwait(false);
            if (rWin != rt || rt.Status != TaskStatus.RanToCompletion) { if (!rt.IsCompleted) ObserveTask(rt); return false; }
            int n = rt.Result;
            if (port == 443) return (n >= 2 && (buf[0] == 0x16 || buf[0] == 0x15) && buf[1] == 0x03);
            if (n >= 5)
            {
                string head = Encoding.ASCII.GetString(buf, 0, n);
                return head.StartsWith("HTTP/", StringComparison.OrdinalIgnoreCase) && !head.Contains(" 502") && !head.Contains(" 504");
            }
        }
        catch { }
        return false;
    }

    private static bool TryTcpQuick(string host, int port, int timeoutMs)
    {
        try
        {
            using (TcpClient tcp = new TcpClient())
            {
                IAsyncResult ar = tcp.BeginConnect(host, port, null, null);
                if (ar.AsyncWaitHandle.WaitOne(timeoutMs))
                {
                    tcp.EndConnect(ar);
                    if (port == 443 || port == 80 || port == 8080)
                    {
                        return VerifyHttpOrTlsSync(tcp, host, port, Math.Min(timeoutMs, 900));
                    }
                    return true;
                }
            }
        }
        catch { }
        return false;
    }

    private static bool TryPingQuick(string host, int timeoutMs)
    {
        try
        {
            using (Ping p = new Ping())
            {
                PingReply rep = p.Send(host, timeoutMs);
                return (rep != null && rep.Status == IPStatus.Success);
            }
        }
        catch { return false; }
    }

    private static void ObserveTask(Task t)
    {
        if (t == null) return;
        t.ContinueWith(delegate(Task x) { var _ = x.Exception; }, TaskContinuationOptions.OnlyOnFaulted);
    }

    private static async Task<bool> TryTcpAsync(IPAddress addr, int port, int timeoutMs)
    {
        TcpClient tcp = new TcpClient();
        try
        {
            Task ct = tcp.ConnectAsync(addr, port);
            Task winner = await Task.WhenAny(ct, Task.Delay(timeoutMs)).ConfigureAwait(false);
            if (winner == ct && ct.Status == TaskStatus.RanToCompletion && tcp.Connected)
            {
                if (port == 443 || port == 80 || port == 8080)
                {
                    return await VerifyHttpOrTlsAsync(tcp, addr.ToString(), port, Math.Min(timeoutMs, 900)).ConfigureAwait(false);
                }
                return true;
            }
            if (!ct.IsCompleted) ObserveTask(ct);
        }
        catch { }
        finally { try { tcp.Close(); } catch { } }
        return false;
    }

    private static void RunAutoProbe(TargetItem target, ProbeOutcome o)
    {
        string cached;
        if (_autoSticky.TryGetValue(target.ProbeHost, out cached) && !string.IsNullOrEmpty(cached))
        {
            if (cached == "PING")
            {
                if (TryPingQuick(target.ProbeHost, ProbeTimeoutMs)) { o.Ok = true; o.Detail = "AUTO (PING)"; return; }
            }
            else if (cached.StartsWith("TCP:"))
            {
                int cp;
                if (int.TryParse(cached.Substring(4), out cp) && TryTcpQuick(target.ProbeHost, cp, ProbeTimeoutMs))
                {
                    o.Ok = true; o.Detail = "AUTO (" + cached + ")"; return;
                }
            }
        }

        if (cached != "PING" && TryPingQuick(target.ProbeHost, 1200))
        {
            _autoSticky[target.ProbeHost] = "PING";
            o.Ok = true; o.Detail = "AUTO (PING)"; return;
        }

        IPAddress addr = null;
        if (!IPAddress.TryParse(target.ProbeHost, out addr))
        {
            try
            {
                IPAddress[] list = Dns.GetHostAddresses(target.ProbeHost);
                if (list != null && list.Length > 0) addr = list[0];
            }
            catch { }
        }
        if (addr == null)
        {
            o.Ok = false;
            o.Detail = "No response (Ping/TCP)";
            return;
        }

        Task<bool>[] tasks = new Task<bool>[_autoPorts.Length];
        for (int i = 0; i < _autoPorts.Length; i++)
        {
            tasks[i] = TryTcpAsync(addr, _autoPorts[i], 1500);
        }
        try { Task.WaitAll(tasks); } catch { }

        for (int i = 0; i < _autoPorts.Length; i++)
        {
            if (tasks[i].Status == TaskStatus.RanToCompletion && tasks[i].Result)
            {
                string method = "TCP:" + _autoPorts[i];
                _autoSticky[target.ProbeHost] = method;
                o.Ok = true; o.Detail = "AUTO (" + method + ")"; return;
            }
        }
        o.Ok = false;
        o.Detail = "No response (Ping/TCP)";
    }

    private static ProbeOutcome RunProbe(TargetItem target)
    {
        ProbeOutcome o = new ProbeOutcome();
        o.Ok = false;
        o.LatencyMs = -1;
        o.Detail = "";
        o.SslDaysLeft = -999;
        Stopwatch sw = Stopwatch.StartNew();

        try
        {
            if (target.Kind == "AUTO")
            {
                RunAutoProbe(target, o);
                if (o.Ok) o.LatencyMs = sw.ElapsedMilliseconds;
            }
            else if (target.Kind == "TCP")
            {
                using (TcpClient tcp = new TcpClient())
                {
                    IAsyncResult ar = tcp.BeginConnect(target.ProbeHost, target.Port, null, null);
                    if (ar.AsyncWaitHandle.WaitOne(ProbeTimeoutMs))
                    {
                        tcp.EndConnect(ar);
                        bool verified = true;
                        if (target.Port == 443 || target.Port == 80 || target.Port == 8080)
                        {
                            verified = VerifyHttpOrTlsSync(tcp, target.ProbeHost, target.Port, Math.Min(ProbeTimeoutMs, 1000));
                        }
                        if (verified)
                        {
                            o.Ok = true;
                            o.LatencyMs = sw.ElapsedMilliseconds;
                            o.Detail = "TCP :" + target.Port + " Open";
                        }
                        else
                        {
                            o.Detail = "TCP :" + target.Port + " NoReply";
                        }
                    }
                    else
                    {
                        o.Detail = "TCP :" + target.Port + " Timeout";
                    }
                }
            }
            else if (target.Kind == "HTTP" || target.Kind == "HTTPS")
            {
                try { ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; } catch { }
                HttpWebRequest req = (HttpWebRequest)WebRequest.Create(target.ProbeHost);
                req.Method = "GET";
                req.Timeout = 6000;
                req.ReadWriteTimeout = 6000;
                req.AllowAutoRedirect = true;
                req.UserAgent = "NetPulseMonitorSvc/2.0";
                int sslDays = -999;
                if (target.Kind == "HTTPS")
                {
                    req.ServerCertificateValidationCallback = delegate(object sender, X509Certificate cert, X509Chain chain, SslPolicyErrors errs)
                    {
                        if (cert != null)
                        {
                            try
                            {
                                X509Certificate2 c2 = new X509Certificate2(cert);
                                sslDays = (int)Math.Floor((c2.NotAfter - DateTime.Now).TotalDays);
                            }
                            catch { }
                        }
                        return errs == SslPolicyErrors.None;
                    };
                }
                try
                {
                    using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
                    {
                        int code = (int)resp.StatusCode;
                        o.Ok = (code >= 200 && code < 400);
                        o.LatencyMs = sw.ElapsedMilliseconds;
                        o.SslDaysLeft = sslDays;
                        o.Detail = "HTTP " + code;
                    }
                }
                catch (WebException wex)
                {
                    o.SslDaysLeft = sslDays;
                    HttpWebResponse errResp = wex.Response as HttpWebResponse;
                    if (errResp != null)
                    {
                        o.Detail = "HTTP " + (int)errResp.StatusCode + " " + errResp.StatusDescription;
                        errResp.Close();
                    }
                    else
                    {
                        o.Detail = wex.Status.ToString();
                    }
                }
            }
            else if (target.Kind == "DNS")
            {
                IPAddress dnsIp;
                if (IPAddress.TryParse(target.ProbeHost, out dnsIp))
                {
                    byte[] q = new byte[] { 0x4A, 0x7C, 0x01, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x01 };
                    using (UdpClient udp = new UdpClient(dnsIp.AddressFamily))
                    {
                        udp.Client.SendTimeout = ProbeTimeoutMs;
                        udp.Client.ReceiveTimeout = ProbeTimeoutMs;
                        udp.Send(q, q.Length, new IPEndPoint(dnsIp, 53));
                        IPEndPoint remote = new IPEndPoint(dnsIp.AddressFamily == AddressFamily.InterNetworkV6 ? IPAddress.IPv6Any : IPAddress.Any, 0);
                        byte[] resp = udp.Receive(ref remote);
                        o.Ok = (resp != null && resp.Length >= 12 && resp[0] == 0x4A && resp[1] == 0x7C && (resp[2] & 0x80) != 0);
                        if (o.Ok) o.LatencyMs = sw.ElapsedMilliseconds;
                        o.Detail = o.Ok ? "DNS :53 OK" : "DNS Invalid Reply";
                    }
                }
                else
                {
                    IAsyncResult ar = Dns.BeginGetHostAddresses(target.ProbeHost, null, null);
                    if (ar.AsyncWaitHandle.WaitOne(ProbeTimeoutMs))
                    {
                        IPAddress[] ips = Dns.EndGetHostAddresses(ar);
                        o.Ok = (ips != null && ips.Length > 0);
                        if (o.Ok) o.LatencyMs = sw.ElapsedMilliseconds;
                        o.Detail = o.Ok ? ("Resolved " + ips[0]) : "DNS NoRecord";
                    }
                    else
                    {
                        o.Detail = "DNS Timeout";
                    }
                }
            }
            else
            {
                using (Ping p = new Ping())
                {
                    PingReply reply = p.Send(target.ProbeHost, ProbeTimeoutMs);
                    o.Ok = (reply != null && reply.Status == IPStatus.Success);
                    if (o.Ok) o.LatencyMs = reply.RoundtripTime;
                    o.Detail = reply != null ? reply.Status.ToString() : "NoReply";
                }
            }
        }
        catch (SocketException sex)
        {
            o.Ok = false;
            if (sex.SocketErrorCode == SocketError.TimedOut) o.Detail = "Timeout";
            else if (sex.SocketErrorCode == SocketError.ConnectionRefused) o.Detail = "Refused";
            else if (sex.SocketErrorCode == SocketError.HostNotFound) o.Detail = "HostNotFound";
            else o.Detail = sex.SocketErrorCode.ToString();
        }
        catch (Exception ex)
        {
            o.Ok = false;
            SocketException innerSex = ex.InnerException as SocketException;
            if (innerSex != null)
            {
                if (innerSex.SocketErrorCode == SocketError.TimedOut) o.Detail = "Timeout";
                else if (innerSex.SocketErrorCode == SocketError.ConnectionRefused) o.Detail = "Refused";
                else o.Detail = innerSex.SocketErrorCode.ToString();
            }
            else o.Detail = ex.InnerException != null ? ex.InnerException.Message : ex.Message;
        }
        return o;
    }

    private void WriteLog(string logPath, string message)
    {
        lock (_logLock)
        {
            try
            {
                List<string> lines = new List<string>();
                if (File.Exists(logPath))
                {
                    using (FileStream fs = new FileStream(logPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
                    using (StreamReader sr = new StreamReader(fs, Encoding.UTF8))
                    {
                        string l;
                        while ((l = sr.ReadLine()) != null) lines.Add(l);
                    }
                }
                lines.Add(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + message);
                if (lines.Count > MaxLogLines)
                {
                    lines.RemoveRange(0, lines.Count - MaxLogLines);
                }
                using (FileStream fs = new FileStream(logPath, FileMode.Create, FileAccess.Write, FileShare.ReadWrite))
                using (StreamWriter sw = new StreamWriter(fs, new UTF8Encoding(false)))
                {
                    for (int i = 0; i < lines.Count; i++) sw.WriteLine(lines[i]);
                }
            }
            catch { }
        }
    }

    private static string ReadSmtpResponse(StreamReader sr, out int code)
    {
        StringBuilder sb = new StringBuilder();
        code = 0;
        while (true)
        {
            string line = sr.ReadLine();
            if (line == null) throw new IOException("SMTP server closed connection unexpectedly.");
            if (sb.Length > 0) sb.Append(" ");
            sb.Append(line.Trim());
            if (line.Length >= 3)
            {
                int c;
                if (int.TryParse(line.Substring(0, 3), out c)) code = c;
            }
            if (line.Length < 4 || line[3] == ' ') break;
        }
        return sb.ToString();
    }

    private static string SendSmtpCmd(StreamWriter sw, StreamReader sr, string cmd, int[] expectedCodes)
    {
        if (cmd != null) sw.WriteLine(cmd);
        int code;
        string resp = ReadSmtpResponse(sr, out code);
        if (expectedCodes != null)
        {
            bool ok = false;
            for (int i = 0; i < expectedCodes.Length; i++) if (code == expectedCodes[i]) { ok = true; break; }
            if (!ok) throw new InvalidOperationException("SMTP (" + code + "): " + resp);
        }
        return resp;
    }

    private static string EncodeHeader(string text)
    {
        return "=?UTF-8?B?" + Convert.ToBase64String(Encoding.UTF8.GetBytes(text ?? "")) + "?=";
    }

    private static string SafeEhloHost()
    {
        try
        {
            string n = Environment.MachineName;
            if (!string.IsNullOrEmpty(n))
            {
                StringBuilder sb = new StringBuilder();
                foreach (char ch in n)
                    if ((ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || (ch >= '0' && ch <= '9') || ch == '-' || ch == '.') sb.Append(ch);
                if (sb.Length > 0) return sb.ToString();
            }
        }
        catch { }
        return "localhost";
    }

    private static void SendSmtpRaw(string server, int port, string user, string pass,
        string senderAddr, string senderName, List<string> rcptList, string subject, string htmlBody, int timeoutMs)
    {
        string ehloHost = SafeEhloHost();
        using (TcpClient tcp = new TcpClient())
        {
            IAsyncResult ar = tcp.BeginConnect(server, port, null, null);
            if (!ar.AsyncWaitHandle.WaitOne(timeoutMs))
                throw new System.TimeoutException("Connection to " + server + ":" + port + " timed out.");
            tcp.EndConnect(ar);

            using (NetworkStream ns = tcp.GetStream())
            {
                ns.ReadTimeout = timeoutMs;
                ns.WriteTimeout = timeoutMs;

                Stream active = ns;
                SslStream ssl = null;
                try
                {
                    bool implicitSsl = (port == 465);
                    if (implicitSsl)
                    {
                        ssl = new SslStream(ns, false);
                        ssl.ReadTimeout = timeoutMs;
                        ssl.WriteTimeout = timeoutMs;
                        ssl.AuthenticateAsClient(server, null, SslProtocols.Tls12, false);
                        active = ssl;
                    }

                    StreamReader sr = new StreamReader(active, Encoding.ASCII);
                    StreamWriter sw = new StreamWriter(active, Encoding.ASCII);
                    sw.NewLine = "\r\n";
                    sw.AutoFlush = true;

                    SendSmtpCmd(sw, sr, null, new int[] { 220 });
                    string ehloResp = SendSmtpCmd(sw, sr, "EHLO " + ehloHost, new int[] { 250 });

                    if (!implicitSsl && (ehloResp.IndexOf("STARTTLS", StringComparison.OrdinalIgnoreCase) >= 0 || port == 587))
                    {
                        SendSmtpCmd(sw, sr, "STARTTLS", new int[] { 220 });
                        ssl = new SslStream(ns, false);
                        ssl.ReadTimeout = timeoutMs;
                        ssl.WriteTimeout = timeoutMs;
                        ssl.AuthenticateAsClient(server, null, SslProtocols.Tls12, false);
                        active = ssl;
                        sr = new StreamReader(active, Encoding.ASCII);
                        sw = new StreamWriter(active, Encoding.ASCII);
                        sw.NewLine = "\r\n";
                        sw.AutoFlush = true;
                        ehloResp = SendSmtpCmd(sw, sr, "EHLO " + ehloHost, new int[] { 250 });
                    }

                    if (ssl == null && !string.IsNullOrEmpty(user))
                        throw new InvalidOperationException("TLS is not active; SMTP authentication aborted to prevent sending credentials in plaintext.");

                    if (!string.IsNullOrEmpty(user))
                    {
                        bool usePlain = (ehloResp.IndexOf("AUTH", StringComparison.OrdinalIgnoreCase) >= 0 &&
                            ehloResp.IndexOf("LOGIN", StringComparison.OrdinalIgnoreCase) < 0 &&
                            ehloResp.IndexOf("PLAIN", StringComparison.OrdinalIgnoreCase) >= 0);

                        if (usePlain)
                        {
                            string token = Convert.ToBase64String(Encoding.UTF8.GetBytes("\0" + user + "\0" + (pass ?? "")));
                            SendSmtpCmd(sw, sr, "AUTH PLAIN " + token, new int[] { 235 });
                        }
                        else
                        {
                            SendSmtpCmd(sw, sr, "AUTH LOGIN", new int[] { 334 });
                            SendSmtpCmd(sw, sr, Convert.ToBase64String(Encoding.UTF8.GetBytes(user)), new int[] { 334 });
                            SendSmtpCmd(sw, sr, Convert.ToBase64String(Encoding.UTF8.GetBytes(pass ?? "")), new int[] { 235 });
                        }
                    }

                    SendSmtpCmd(sw, sr, "MAIL FROM:<" + senderAddr + ">", new int[] { 250 });
                    foreach (string r in rcptList)
                        SendSmtpCmd(sw, sr, "RCPT TO:<" + r + ">", new int[] { 250, 251 });

                    SendSmtpCmd(sw, sr, "DATA", new int[] { 354 });

                    string domain = "localhost";
                    int at = senderAddr.IndexOf('@');
                    if (at > 0 && at < senderAddr.Length - 1) domain = senderAddr.Substring(at + 1);

                    DateTimeOffset now = DateTimeOffset.Now;
                    string tz = (now.Offset < TimeSpan.Zero ? "-" : "+") + Math.Abs(now.Offset.Hours).ToString("00") + Math.Abs(now.Offset.Minutes).ToString("00");

                    StringBuilder msg = new StringBuilder();
                    msg.Append("From: ").Append(EncodeHeader(senderName)).Append(" <").Append(senderAddr).Append(">\r\n");
                    msg.Append("To: ").Append(string.Join(", ", rcptList.ToArray())).Append("\r\n");
                    msg.Append("Subject: ").Append(EncodeHeader(subject)).Append("\r\n");
                    msg.Append("Date: ").Append(now.ToString("ddd, dd MMM yyyy HH:mm:ss ", CultureInfo.InvariantCulture)).Append(tz).Append("\r\n");
                    msg.Append("Message-ID: <").Append(Guid.NewGuid().ToString("N")).Append("@").Append(domain).Append(">\r\n");
                    msg.Append("MIME-Version: 1.0\r\n");
                    msg.Append("Content-Type: text/html; charset=UTF-8\r\n");
                    msg.Append("Content-Transfer-Encoding: base64\r\n");
                    msg.Append("\r\n");
                    msg.Append(Convert.ToBase64String(Encoding.UTF8.GetBytes(htmlBody ?? ""), Base64FormattingOptions.InsertLineBreaks));
                    msg.Append("\r\n.");

                    SendSmtpCmd(sw, sr, msg.ToString(), new int[] { 250 });
                    try { sw.WriteLine("QUIT"); } catch { }
                }
                finally
                {
                    if (ssl != null) { try { ssl.Dispose(); } catch { } }
                }
            }
        }
    }

    private static string NormalizeLangCode(string raw)
    {
        if (string.IsNullOrWhiteSpace(raw)) return "en";
        string s = raw.Trim().ToLowerInvariant();
        if (s == "turkish" || s == "t\u00fcrk\u00e7e") return "tr";
        if (s == "english") return "en";
        return s;
    }

    private static Dictionary<string, string> LoadReportStrings(string langCode, string baseDir)
    {
        Dictionary<string, Dictionary<string, string>> all = new Dictionary<string, Dictionary<string, string>>(StringComparer.OrdinalIgnoreCase);
                    all["en"] = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase) {
                { "lblAlias", "Alias" },
                { "lblTarget", "Target" },
                { "lblTargets", "Configured Targets" },
                { "lblStatus", "Status" },
                { "lblTimestamp", "Timestamp" },
                { "footerGenerated", "This automated report was generated by {0}." },
                { "footerCodedBy", "Coded by {0}" },
                { "testSubject", "{0}: Connection Test" },
                { "testHeading", "Connection Test" },
                { "testSubheading", "{0} Automated Notification" },
                { "testStatus", "SUCCESS" },
                { "testDetail", "Your SMTP settings are correctly configured and ready to send {0} alerts." },
                { "downSubject", "Alert [{0}]: {1}" },
                { "downHeading", "Target Unreachable!" },
                { "downStatus", "FAILED (DOWN)" },
                { "downDetail", "Target failed {0} consecutive {1} check(s). Last result: {2}" },
                { "recSubject", "RECOVERY: {0}" },
                { "recHeading", "Target Restored" },
                { "recStatus", "RECOVERED (UP)" },
                { "recDetail", "Target is reachable again after {0} consecutive failed check(s). ({1})" },
                { "sslSubject", "SSL WARNING: {0}" },
                { "sslHeading", "SSL Certificate Warning" },
                { "sslStatus", "SSL EXPIRING SOON" },
                { "sslDetail", "The SSL/TLS certificate expires in {0} day(s). Please renew it before expiration." },
                { "resTimedOut", "Timed out" },
                { "resSuccess", "Success" },
                { "resHostUnreachable", "Destination host unreachable" },
                { "resNetUnreachable", "Destination network unreachable" },
                { "resRefused", "Connection refused (port closed)" },
                { "resHostNotFound", "Host not found" },
                { "resNoReply", "No response" },
                { "resTtlExpired", "TTL expired" },
                { "resPortOpen", "Open" },
                { "sumSubject", "{0}: Daily Uptime Summary ({1})" },
                { "sumHeading", "Daily Uptime Summary Report" },
                { "sumTargets", "Targets" },
                { "sumAvgUptime", "Average Uptime" },
                { "sumColMethod", "Method" },
                { "sumColUptime", "Uptime" },
                { "sumColOutages", "Outages" },
                { "sumColAvgMs", "Avg Latency" },
                { "sumPaused", "PAUSED" },
            };
            all["tr"] = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase) {
                { "lblAlias", "Takma Ad" },
                { "lblTarget", "Hedef" },
                { "lblTargets", "Yap\u0131land\u0131r\u0131lm\u0131\u015f Hedefler" },
                { "lblStatus", "Durum" },
                { "lblTimestamp", "Zaman Damgas\u0131" },
                { "footerGenerated", "Bu otomatik rapor {0} taraf\u0131ndan olu\u015fturuldu." },
                { "footerCodedBy", "{0} taraf\u0131ndan kodlanm\u0131\u015ft\u0131r" },
                { "testSubject", "{0}: Ba\u011flant\u0131 Testi" },
                { "testHeading", "Ba\u011flant\u0131 Testi" },
                { "testSubheading", "{0} Otomatik Bildirim" },
                { "testStatus", "BA\u015eARILI" },
                { "testDetail", "SMTP ayarlar\u0131n\u0131z do\u011fru yap\u0131land\u0131r\u0131ld\u0131 ve {0} uyar\u0131lar\u0131n\u0131 g\u00f6ndermeye haz\u0131r." },
                { "downSubject", "Kesinti [{0}]: {1}" },
                { "downHeading", "Hedefe Eri\u015filemiyor!" },
                { "downStatus", "ER\u0130\u015e\u0130LEM\u0130YOR (KAPALI)" },
                { "downDetail", "Hedef art arda {0} adet {1} kontrol\u00fcnde ba\u015far\u0131s\u0131z oldu. Son yan\u0131t: {2}" },
                { "recSubject", "D\u00dcZELME: {0}" },
                { "recHeading", "Hedef Yeniden Eri\u015filebilir" },
                { "recStatus", "D\u00dcZELD\u0130 (A\u00c7IK)" },
                { "recDetail", "Hedef {0} ba\u015far\u0131s\u0131z kontrol\u00fcn ard\u0131ndan yeniden eri\u015filebilir duruma geldi. ({1})" },
                { "sslSubject", "SSL UYARISI: {0}" },
                { "sslHeading", "SSL Sertifika Uyar\u0131s\u0131" },
                { "sslStatus", "SSL S\u00dcRES\u0130 DOLMAK \u00dcZERE" },
                { "sslDetail", "SSL/TLS sertifikas\u0131n\u0131n s\u00fcresinin dolmas\u0131na {0} g\u00fcn kald\u0131. L\u00fctfen s\u00fcresi dolmadan yenileyin." },
                { "resTimedOut", "Zaman a\u015f\u0131m\u0131" },
                { "resSuccess", "Ba\u015far\u0131l\u0131" },
                { "resHostUnreachable", "Hedef cihaza ula\u015f\u0131lam\u0131yor" },
                { "resNetUnreachable", "Hedef a\u011fa ula\u015f\u0131lam\u0131yor" },
                { "resRefused", "Ba\u011flant\u0131 reddedildi (port kapal\u0131)" },
                { "resHostNotFound", "Alan ad\u0131 \u00e7\u00f6z\u00fcmlenemedi" },
                { "resNoReply", "Yan\u0131t al\u0131namad\u0131" },
                { "resTtlExpired", "TTL s\u00fcresi doldu" },
                { "resPortOpen", "A\u00e7\u0131k" },
                { "sumSubject", "{0}: G\u00fcnl\u00fck Durum \u00d6zeti ({1})" },
                { "sumHeading", "G\u00fcnl\u00fck Uptime \u00d6zet Raporu" },
                { "sumTargets", "Hedef Say\u0131s\u0131" },
                { "sumAvgUptime", "Ortalama Uptime" },
                { "sumColMethod", "Y\u00f6ntem" },
                { "sumColUptime", "Uptime" },
                { "sumColOutages", "Kesinti" },
                { "sumColAvgMs", "Ort. Gecikme" },
                { "sumPaused", "DURAKLATILDI" },
            };

        string code = NormalizeLangCode(langCode);
        Dictionary<string, string> res = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        Dictionary<string, string> enMap;
        if (all.TryGetValue("en", out enMap))
            foreach (KeyValuePair<string, string> kv in enMap) res[kv.Key] = kv.Value;

        Dictionary<string, string> langMap;
        if (code != "en" && all.TryGetValue(code, out langMap))
            foreach (KeyValuePair<string, string> kv in langMap) res[kv.Key] = kv.Value;

        // Optional external override: <baseDir>\report_lang\<code>.ini
        if (!string.IsNullOrEmpty(baseDir))
        {
            try
            {
                string extPath = Path.Combine(Path.Combine(baseDir, "report_lang"), code + ".ini");
                if (File.Exists(extPath))
                {
                    using (FileStream fs = new FileStream(extPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
                    using (StreamReader sr = new StreamReader(fs, Encoding.UTF8))
                    {
                        string line;
                        while ((line = sr.ReadLine()) != null)
                        {
                            string r = line.Trim();
                            if (string.IsNullOrEmpty(r) || r.StartsWith("#") || r.StartsWith(";") || r.StartsWith("[")) continue;
                            int eq = r.IndexOf('=');
                            if (eq > 0) res[r.Substring(0, eq).Trim()] = r.Substring(eq + 1).Trim().Replace("\\n", "\n");
                        }
                    }
                }
            }
            catch { }
        }
        return res;
    }

    private static string RT(Dictionary<string, string> map, string key, params object[] args)
    {
        string val;
        if (map == null || !map.TryGetValue(key, out val) || string.IsNullOrEmpty(val)) val = key;
        if (args != null && args.Length > 0)
        {
            try { return string.Format(val, args); } catch { return val; }
        }
        return val;
    }

    private static string TranslateProbeDetail(Dictionary<string, string> rm, string raw)
    {
        if (string.IsNullOrWhiteSpace(raw)) return RT(rm, "resNoReply");
        string s = raw.Trim();
        if (s.Equals("TimedOut", StringComparison.OrdinalIgnoreCase) || s.Equals("Timeout", StringComparison.OrdinalIgnoreCase)) return RT(rm, "resTimedOut");
        if (s.Equals("Success", StringComparison.OrdinalIgnoreCase)) return RT(rm, "resSuccess");
        if (s.Equals("DestinationHostUnreachable", StringComparison.OrdinalIgnoreCase)) return RT(rm, "resHostUnreachable");
        if (s.Equals("DestinationNetworkUnreachable", StringComparison.OrdinalIgnoreCase)) return RT(rm, "resNetUnreachable");
        if (s.Equals("Refused", StringComparison.OrdinalIgnoreCase)) return RT(rm, "resRefused");
        if (s.Equals("HostNotFound", StringComparison.OrdinalIgnoreCase)) return RT(rm, "resHostNotFound");
        if (s.Equals("NoReply", StringComparison.OrdinalIgnoreCase) || s.StartsWith("No response", StringComparison.OrdinalIgnoreCase)) return RT(rm, "resNoReply");
        if (s.Equals("TtlExpired", StringComparison.OrdinalIgnoreCase)) return RT(rm, "resTtlExpired");
        if (s.EndsWith(" Timeout", StringComparison.OrdinalIgnoreCase)) return s.Substring(0, s.Length - 8) + " " + RT(rm, "resTimedOut");
        if (s.EndsWith(" Open", StringComparison.OrdinalIgnoreCase)) return s.Substring(0, s.Length - 5) + " " + RT(rm, "resPortOpen");
        return s;
    }

    // kind: 0 = DOWN alert, 1 = RECOVERY, 2 = SSL expiry warning
    private void SendNotification(Dictionary<string, string> cfg, TargetItem target, int kind, int metric, string probeDetail, string logPath)
    {
        try
        {
            string server = GetValue(cfg, "SmtpServer", "").Trim();
            string sender = GetValue(cfg, "Sender", "").Trim();
            string user = GetValue(cfg, "SmtpUser", "").Trim();
            string pass = UnprotectSecret(GetValue(cfg, "SmtpPass", ""), logPath);
            string recipsRaw = GetValue(cfg, "Recipients", "");
            int port;
            if (!int.TryParse(GetValue(cfg, "SmtpPort", "587"), out port) || port < 1 || port > 65535) port = 587;

            if (string.IsNullOrEmpty(server) || string.IsNullOrEmpty(sender) || string.IsNullOrEmpty(recipsRaw))
            {
                WriteLog(logPath, "Mail Err: Incomplete SMTP settings in config.ini");
                return;
            }

            List<string> rcptList = new List<string>();
            foreach (string r in recipsRaw.Split(new char[] { ';', ',', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries))
            {
                string addr = r.Trim();
                if (!string.IsNullOrEmpty(addr))
                {
                    try { new MailAddress(addr); rcptList.Add(addr); }
                    catch { WriteLog(logPath, "Mail Warn: Skipped invalid recipient '" + addr + "'"); }
                }
            }
            if (rcptList.Count == 0)
            {
                WriteLog(logPath, "Mail Err: No valid recipients configured.");
                return;
            }

            string baseDir = AppDomain.CurrentDomain.BaseDirectory.TrimEnd('\\');
            Dictionary<string, string> rm = LoadReportStrings(GetValue(cfg, "Language", "en"), baseDir);
            string locDetail = TranslateProbeDetail(rm, probeDetail);

            string subject, color, bgNote, txtNote, status, heading, detail;
            if (kind == 1)
            {
                subject = RT(rm, "recSubject", target.Display);
                color = "#16a34a"; bgNote = "#f0fdf4"; txtNote = "#166534";
                status = RT(rm, "recStatus"); heading = RT(rm, "recHeading");
                detail = RT(rm, "recDetail", metric, locDetail);
            }
            else if (kind == 2)
            {
                subject = RT(rm, "sslSubject", target.Display);
                color = "#d97706"; bgNote = "#fffbeb"; txtNote = "#92400e";
                status = RT(rm, "sslStatus"); heading = RT(rm, "sslHeading");
                detail = RT(rm, "sslDetail", metric);
            }
            else
            {
                subject = RT(rm, "downSubject", target.Kind, target.Display);
                color = "#dc2626"; bgNote = "#fef2f2"; txtNote = "#991b1b";
                status = RT(rm, "downStatus"); heading = RT(rm, "downHeading");
                detail = RT(rm, "downDetail", metric, target.Kind, locDetail);
            }

            string aliasRow = string.IsNullOrEmpty(target.Alias)
                ? ""
                : "<p style='font-size:14px;'><b>" + WebUtility.HtmlEncode(RT(rm, "lblAlias")) + ":</b> " + WebUtility.HtmlEncode(target.Alias) + "</p>";
            string genHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerGenerated")), "<b>NetPulse Monitor</b>");
            string codedHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerCodedBy")), "<b>Abdullah ERT&Uuml;RK</b>");

            string body = string.Format(
                "<html><body style='font-family:Segoe UI,Tahoma,Arial,sans-serif;color:#1e293b;line-height:1.6;background-color:#f1f5f9;padding:24px;'>" +
                "<div style='max-width:600px;margin:0 auto;background:#ffffff;padding:36px;border-radius:12px;box-shadow:0 6px 20px rgba(15,23,42,0.08);border-top:5px solid {0};'>" +
                "<h2 style='color:#4f46e5;margin-top:0;margin-bottom:8px;'>{1}</h2>" +
                "<hr style='border:0;border-top:1px solid #e2e8f0;margin:18px 0;'>" +
                "{2}" +
                "<p style='font-size:14px;'><b>{3}:</b> {4} &nbsp;<span style='color:#64748b;font-size:12px;'>[{5}]</span></p>" +
                "<p style='font-size:15px;'><b>{6}:</b> <span style='color:{0};font-weight:600;'>{7}</span></p>" +
                "<p style='font-size:14px;'><b>{8}:</b> {9}</p>" +
                "<div style='background:{10};color:{11};padding:14px 16px;border-left:4px solid {0};border-radius:6px;margin:20px 0;'>{12}</div>" +
                "<p style='font-size:12px;color:#64748b;margin-top:32px;'>{13}<br>{14}<br>" +
                "<a href='https://github.com/abdullah-erturk' style='color:#4f46e5;text-decoration:none;'>github.com/abdullah-erturk</a> &middot; " +
                "<a href='https://erturk-dev.netlify.app' style='color:#4f46e5;text-decoration:none;'>erturk-dev.netlify.app</a></p>" +
                "</div></body></html>",
                color,
                WebUtility.HtmlEncode(heading),
                aliasRow,
                WebUtility.HtmlEncode(RT(rm, "lblTarget")),
                WebUtility.HtmlEncode(target.Host),
                WebUtility.HtmlEncode(target.Kind),
                WebUtility.HtmlEncode(RT(rm, "lblStatus")),
                WebUtility.HtmlEncode(status),
                WebUtility.HtmlEncode(RT(rm, "lblTimestamp")),
                WebUtility.HtmlEncode(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss")),
                bgNote,
                txtNote,
                WebUtility.HtmlEncode(detail),
                genHtml,
                codedHtml);

            SendSmtpRaw(server, port, user, pass, sender, "NetPulse Monitor Service", rcptList, subject, body, 15000);
        }
        catch (Exception ex)
        {
            WriteLog(logPath, "Mail Err (" + target.Display + "): " + ex.Message);
        }
    }

    private static bool IsInQuietWindow(Dictionary<string, string> cfg)
    {
        if (GetValue(cfg, "QuietEnabled", "0") != "1") return false;
        TimeSpan startTs, endTs;
        if (!TimeSpan.TryParseExact(GetValue(cfg, "QuietStart", "03:00"), @"hh\:mm", CultureInfo.InvariantCulture, out startTs)) return false;
        if (!TimeSpan.TryParseExact(GetValue(cfg, "QuietEnd", "03:30"), @"hh\:mm", CultureInfo.InvariantCulture, out endTs)) return false;
        TimeSpan now = DateTime.Now.TimeOfDay;
        if (startTs <= endTs) return (now >= startTs && now < endTs);
        return (now >= startTs || now < endTs);
    }

    private Dictionary<string, StatEntry> LoadStats(string statsPath, out string lastSummaryDate)
    {
        lastSummaryDate = "";
        Dictionary<string, StatEntry> map = new Dictionary<string, StatEntry>(StringComparer.OrdinalIgnoreCase);
        lock (_statsLock)
        {
            if (!File.Exists(statsPath)) return map;
            try
            {
                using (FileStream fs = new FileStream(statsPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
                using (StreamReader sr = new StreamReader(fs, Encoding.UTF8))
                {
                    string line;
                    while ((line = sr.ReadLine()) != null)
                    {
                        string r = line.Trim();
                        if (string.IsNullOrEmpty(r)) continue;
                        if (r.StartsWith("#LastSummaryDate=", StringComparison.OrdinalIgnoreCase))
                        {
                            lastSummaryDate = r.Substring(17).Trim();
                            continue;
                        }
                        if (r.StartsWith("#")) continue;
                        string[] p = r.Split('|');
                        if (p.Length < 9) continue;
                        StatEntry s = new StatEntry();
                        s.Host = p[0]; s.Kind = p[1]; s.Alias = p[2];
                        long.TryParse(p[3], out s.TotalChecks);
                        long.TryParse(p[4], out s.OkChecks);
                        long.TryParse(p[5], out s.Outages);
                        long.TryParse(p[6], out s.SumMs);
                        long.TryParse(p[7], out s.MsCount);
                        s.LastStatus = p[8];
                        map[s.Host] = s;
                    }
                }
            }
            catch { }
        }
        return map;
    }

    private void SaveStats(string statsPath, Dictionary<string, StatEntry> map, string lastSummaryDate)
    {
        lock (_statsLock)
        {
            try
            {
                using (FileStream fs = new FileStream(statsPath, FileMode.Create, FileAccess.Write, FileShare.ReadWrite))
                using (StreamWriter sw = new StreamWriter(fs, new UTF8Encoding(false)))
                {
                    sw.WriteLine("#LastSummaryDate=" + (lastSummaryDate ?? ""));
                    foreach (StatEntry s in map.Values)
                    {
                        string al = (s.Alias ?? "").Replace("|", "/").Replace("\r", "").Replace("\n", "");
                        sw.WriteLine(string.Format("{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}|{8}",
                            s.Host, s.Kind, al, s.TotalChecks, s.OkChecks, s.Outages, s.SumMs, s.MsCount, s.LastStatus ?? "UP"));
                    }
                }
            }
            catch { }
        }
    }

    private bool SendDailySummary(Dictionary<string, string> cfg, List<TargetItem> targets, Dictionary<string, StatEntry> stats, string logPath)
    {
        try
        {
            string server = GetValue(cfg, "SmtpServer", "").Trim();
            string sender = GetValue(cfg, "Sender", "").Trim();
            string user = GetValue(cfg, "SmtpUser", "").Trim();
            string pass = UnprotectSecret(GetValue(cfg, "SmtpPass", ""), logPath);
            string recipsRaw = GetValue(cfg, "Recipients", "");
            int port;
            if (!int.TryParse(GetValue(cfg, "SmtpPort", "587"), out port) || port < 1 || port > 65535) port = 587;
            if (string.IsNullOrEmpty(server) || string.IsNullOrEmpty(sender) || string.IsNullOrEmpty(recipsRaw)) return false;

            List<string> rcptList = new List<string>();
            foreach (string r in recipsRaw.Split(new char[] { ';', ',', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries))
            {
                string addr = r.Trim();
                if (!string.IsNullOrEmpty(addr)) { try { new MailAddress(addr); rcptList.Add(addr); } catch { } }
            }
            if (rcptList.Count == 0) return false;

            string baseDir = AppDomain.CurrentDomain.BaseDirectory.TrimEnd('\\');
            Dictionary<string, string> rm = LoadReportStrings(GetValue(cfg, "Language", "en"), baseDir);
            StringBuilder rows = new StringBuilder();
            double sumUp = 0; int counted = 0;

            foreach (TargetItem t in targets)
            {
                StatEntry st = null;
                stats.TryGetValue(t.Host, out st);
                double upPct = (st != null && st.TotalChecks > 0) ? (st.OkChecks * 100.0 / st.TotalChecks) : (t.Paused ? 100.0 : 0.0);
                if (!t.Paused && st != null && st.TotalChecks > 0) { sumUp += upPct; counted++; }
                long outages = st != null ? st.Outages : 0;
                string avgMs = (st != null && st.MsCount > 0) ? ((st.SumMs / st.MsCount) + " ms") : "—";
                string pctColor = t.Paused ? "#64748b" : (upPct >= 99.0 ? "#16a34a" : (upPct >= 95.0 ? "#d97706" : "#dc2626"));
                string pctTxt = t.Paused ? RT(rm, "sumPaused") : (st != null && st.TotalChecks > 0 ? string.Format("{0:F2}%", upPct) : "—");
                rows.AppendFormat(
                    "<tr style='border-bottom:1px solid #e2e8f0;'>" +
                    "<td style='padding:8px 10px;'><b>{0}</b></td>" +
                    "<td style='padding:8px 10px;color:#64748b;'>{1}</td>" +
                    "<td style='padding:8px 10px;font-weight:600;color:{2};'>{3}</td>" +
                    "<td style='padding:8px 10px;'>{4}</td>" +
                    "<td style='padding:8px 10px;'>{5}</td></tr>",
                    WebUtility.HtmlEncode(t.Display), WebUtility.HtmlEncode(t.Kind), pctColor, WebUtility.HtmlEncode(pctTxt), outages, WebUtility.HtmlEncode(avgMs));
            }

            double avgUptime = counted > 0 ? (sumUp / counted) : 100.0;
            string app = "NetPulse Monitor";
            string subject = RT(rm, "sumSubject", app, DateTime.Now.ToString("yyyy-MM-dd"));
            string genHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerGenerated")), "<b>" + app + "</b>");
            string codedHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerCodedBy")), "<b>Abdullah ERT&Uuml;RK</b>");
            string avgColor = avgUptime >= 99.0 ? "#16a34a" : (avgUptime >= 95.0 ? "#d97706" : "#dc2626");

            string body = string.Format(
                "<html><body style='font-family:Segoe UI,Tahoma,Arial,sans-serif;color:#1e293b;line-height:1.5;background-color:#f1f5f9;padding:24px;'>" +
                "<div style='max-width:680px;margin:0 auto;background:#ffffff;padding:32px;border-radius:12px;box-shadow:0 6px 20px rgba(15,23,42,0.08);border-top:5px solid #4f46e5;'>" +
                "<h2 style='color:#4f46e5;margin-top:0;margin-bottom:6px;'>{0}</h2>" +
                "<p style='margin:0 0 16px 0;color:#64748b;font-size:13px;'>{1}: {2} &middot; {3}: <b>{4}</b> &middot; {5}: <b style='color:{6};'>{7:F2}%</b></p>" +
                "<table style='width:100%;border-collapse:collapse;font-size:13px;margin-top:12px;'>" +
                "<thead><tr style='background:#f8fafc;color:#475569;text-align:left;border-bottom:2px solid #e2e8f0;'>" +
                "<th style='padding:8px 10px;'>{8}</th><th style='padding:8px 10px;'>{9}</th><th style='padding:8px 10px;'>{10}</th><th style='padding:8px 10px;'>{11}</th><th style='padding:8px 10px;'>{12}</th></tr></thead>" +
                "<tbody>{13}</tbody></table>" +
                "<p style='font-size:12px;color:#64748b;margin-top:28px;'>{14}<br>{15}<br>" +
                "<a href='https://github.com/abdullah-erturk' style='color:#4f46e5;text-decoration:none;'>github.com/abdullah-erturk</a> &middot; " +
                "<a href='https://erturk-dev.netlify.app' style='color:#4f46e5;text-decoration:none;'>erturk-dev.netlify.app</a></p>" +
                "</div></body></html>",
                WebUtility.HtmlEncode(RT(rm, "sumHeading")),
                WebUtility.HtmlEncode(RT(rm, "lblTimestamp")),
                WebUtility.HtmlEncode(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss")),
                WebUtility.HtmlEncode(RT(rm, "sumTargets")), targets.Count,
                WebUtility.HtmlEncode(RT(rm, "sumAvgUptime")), avgColor, avgUptime,
                WebUtility.HtmlEncode(RT(rm, "lblTarget")),
                WebUtility.HtmlEncode(RT(rm, "sumColMethod")),
                WebUtility.HtmlEncode(RT(rm, "sumColUptime")),
                WebUtility.HtmlEncode(RT(rm, "sumColOutages")),
                WebUtility.HtmlEncode(RT(rm, "sumColAvgMs")),
                rows.ToString(),
                genHtml, codedHtml);

            SendSmtpRaw(server, port, user, pass, sender, "NetPulse Monitor Service", rcptList, subject, body, 15000);
            WriteLog(logPath, "Daily summary e-mail sent (" + targets.Count + " targets).");
            return true;
        }
        catch (Exception ex)
        {
            WriteLog(logPath, "Summary Mail Err: " + ex.Message);
            return false;
        }
    }

    private void MonitorLoop(object state)
    {
        CancellationToken token = (CancellationToken)state;
        string baseDir = AppDomain.CurrentDomain.BaseDirectory.TrimEnd('\\');
        string cfgPath = Path.Combine(baseDir, "config.ini");
        string logPath = Path.Combine(baseDir, "service_log.txt");
        string statsPath = Path.Combine(baseDir, "uptime_stats.txt");

        WriteLog(logPath, "Service started.");

        Dictionary<string, int> failCounts = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
        Dictionary<string, DateTime> lastAlerts = new Dictionary<string, DateTime>(StringComparer.OrdinalIgnoreCase);
        Dictionary<string, DateTime> lastSslAlerts = new Dictionary<string, DateTime>(StringComparer.OrdinalIgnoreCase);
        Dictionary<string, int> pendingRecoveries = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
        string lastSummaryDate;
        DateTime lastSummaryAttempt = DateTime.MinValue;
        Dictionary<string, StatEntry> stats = LoadStats(statsPath, out lastSummaryDate);

        while (!token.IsCancellationRequested)
        {
            int waitSeconds = 30;
            try
            {
                Dictionary<string, string> cfg = ReadConfig(cfgPath);
                List<TargetItem> targets = ParseTargets(GetValue(cfg, "Target", ""));
                int parsed;
                if (int.TryParse(GetValue(cfg, "PingInterval", "30"), out parsed))
                    waitSeconds = Math.Max(5, Math.Min(86400, parsed));

                int failThreshold = DefaultFailThreshold;
                if (int.TryParse(GetValue(cfg, "FailThreshold", "6"), out parsed))
                    failThreshold = Math.Max(1, Math.Min(100, parsed));

                int cooldownMin = DefaultCooldownMinutes;
                if (int.TryParse(GetValue(cfg, "CooldownMinutes", "30"), out parsed))
                    cooldownMin = Math.Max(1, Math.Min(1440, parsed));

                bool checkSsl = (GetValue(cfg, "CheckSsl", "1") != "0");
                int sslWarnDays = DefaultSslWarnDays;
                if (int.TryParse(GetValue(cfg, "SslWarnDays", "14"), out parsed))
                    sslWarnDays = Math.Max(1, Math.Min(90, parsed));

                bool inQuiet = IsInQuietWindow(cfg);

                // If user reset stats file externally, reload empty map cleanly
                if (!File.Exists(statsPath) && stats.Count > 0)
                {
                    lock (_stateLock) { stats.Clear(); }
                }

                if (targets.Count == 0)
                {
                    if (token.WaitHandle.WaitOne(5000)) break;
                    continue;
                }

                ParallelOptions po = new ParallelOptions();
                po.CancellationToken = token;
                po.MaxDegreeOfParallelism = 32;

                Parallel.ForEach(targets, po, delegate(TargetItem target)
                {
                    if (token.IsCancellationRequested) return;
                    if (target.Paused)
                    {
                        lock (_stateLock)
                        {
                            StatEntry ps;
                            if (!stats.TryGetValue(target.Host, out ps))
                            {
                                ps = new StatEntry { Host = target.Host, Kind = target.Kind, Alias = target.Alias };
                                stats[target.Host] = ps;
                            }
                            ps.Kind = target.Kind; ps.Alias = target.Alias; ps.LastStatus = "PAUSED";
                        }
                        return;
                    }

                    ProbeOutcome outcome = RunProbe(target);

                    bool sendAlert = false;
                    bool sendRecovery = false;
                    bool deferredRecovery = false;
                    bool fromDeferred = false;
                    bool sendSslWarn = false;
                    int currentFailCount = 0;
                    int recoveredAfter = 0;

                    lock (_stateLock)
                    {
                        StatEntry st;
                        if (!stats.TryGetValue(target.Host, out st))
                        {
                            st = new StatEntry { Host = target.Host, Kind = target.Kind, Alias = target.Alias };
                            stats[target.Host] = st;
                        }
                        st.Kind = target.Kind;
                        st.Alias = target.Alias;
                        st.TotalChecks++;
                        if (outcome.Ok)
                        {
                            st.OkChecks++;
                            st.LastStatus = "UP";
                            if (outcome.LatencyMs >= 0) { st.SumMs += outcome.LatencyMs; st.MsCount++; }
                        }
                        else
                        {
                            st.LastStatus = "DOWN";
                        }

                        int prev = 0;
                        failCounts.TryGetValue(target.Host, out prev);

                        if (outcome.Ok)
                        {
                            if (prev >= failThreshold && lastAlerts.ContainsKey(target.Host))
                            {
                                if (inQuiet)
                                {
                                    pendingRecoveries[target.Host] = prev;
                                    deferredRecovery = true;
                                    recoveredAfter = prev;
                                }
                                else
                                {
                                    sendRecovery = true;
                                    recoveredAfter = prev;
                                    pendingRecoveries.Remove(target.Host);
                                }
                            }
                            else if (!inQuiet)
                            {
                                int pendingAfter;
                                if (pendingRecoveries.TryGetValue(target.Host, out pendingAfter))
                                {
                                    pendingRecoveries.Remove(target.Host);
                                    sendRecovery = true;
                                    recoveredAfter = pendingAfter;
                                    fromDeferred = true;
                                }
                            }
                            failCounts[target.Host] = 0;
                            lastAlerts.Remove(target.Host);

                            if (!inQuiet && checkSsl && outcome.SslDaysLeft != -999 && outcome.SslDaysLeft <= sslWarnDays)
                            {
                                DateTime lastSsl;
                                if (!lastSslAlerts.TryGetValue(target.Host, out lastSsl) ||
                                    (DateTime.Now - lastSsl).TotalHours >= 24)
                                {
                                    sendSslWarn = true;
                                    lastSslAlerts[target.Host] = DateTime.Now;
                                }
                            }
                        }
                        else
                        {
                            currentFailCount = prev < int.MaxValue ? (prev + 1) : int.MaxValue;
                            failCounts[target.Host] = currentFailCount;
                            if (currentFailCount == failThreshold) st.Outages++;
                            if (!inQuiet && currentFailCount >= failThreshold)
                            {
                                DateTime lastSent;
                                if (!lastAlerts.TryGetValue(target.Host, out lastSent) ||
                                    (DateTime.Now - lastSent).TotalMinutes >= cooldownMin)
                                {
                                    sendAlert = true;
                                    lastAlerts[target.Host] = DateTime.Now;
                                    pendingRecoveries.Remove(target.Host);
                                }
                            }
                        }
                    }

                    if (sendRecovery)
                    {
                        WriteLog(logPath, "Recovered [" + target.Kind + "] (" + (fromDeferred ? "deferred after quiet hours, " : "") + "after " + recoveredAfter + " fails): " + target.Display);
                        SendNotification(cfg, target, 1, recoveredAfter, outcome.Detail, logPath);
                    }
                    else if (deferredRecovery)
                    {
                        WriteLog(logPath, "Recovered [" + target.Kind + "] (after " + recoveredAfter + " fails): " + target.Display + " [quiet - recovery deferred]");
                    }
                    else if (!outcome.Ok && currentFailCount > 0)
                    {
                        WriteLog(logPath, "Fail " + currentFailCount + " [" + target.Kind + "] (" + outcome.Detail + "): " + target.Display + (inQuiet ? " [quiet]" : ""));
                        if (sendAlert && !inQuiet)
                        {
                            WriteLog(logPath, "Alert Sent [" + target.Kind + "]: " + target.Display);
                            SendNotification(cfg, target, 0, currentFailCount, outcome.Detail, logPath);
                        }
                    }

                    if (sendSslWarn && !inQuiet)
                    {
                        WriteLog(logPath, "SSL Warning (" + outcome.SslDaysLeft + " days left): " + target.Display);
                        SendNotification(cfg, target, 2, outcome.SslDaysLeft, outcome.Detail, logPath);
                    }
                });

                // Check scheduled daily summary e-mail
                if (GetValue(cfg, "DailySummary", "0") == "1")
                {
                    TimeSpan sumTs;
                    if (TimeSpan.TryParseExact(GetValue(cfg, "SummaryTime", "08:30"), @"hh\:mm", CultureInfo.InvariantCulture, out sumTs))
                    {
                        string today = DateTime.Now.ToString("yyyy-MM-dd");
                        if (lastSummaryDate != today && DateTime.Now.TimeOfDay >= sumTs &&
                            (DateTime.Now - lastSummaryAttempt).TotalMinutes >= 15)
                        {
                            lastSummaryAttempt = DateTime.Now;
                            Dictionary<string, StatEntry> snap;
                            lock (_stateLock) { snap = new Dictionary<string, StatEntry>(stats, StringComparer.OrdinalIgnoreCase); }
                            if (SendDailySummary(cfg, targets, snap, logPath))
                            {
                                lastSummaryDate = today;
                            }
                        }
                    }
                }

                Dictionary<string, StatEntry> toSave;
                lock (_stateLock) { toSave = new Dictionary<string, StatEntry>(stats, StringComparer.OrdinalIgnoreCase); }
                SaveStats(statsPath, toSave, lastSummaryDate);

                if (token.WaitHandle.WaitOne(waitSeconds * 1000)) break;
            }
            catch (OperationCanceledException)
            {
                break;
            }
            catch (Exception ex)
            {
                WriteLog(logPath, "Loop Err: " + ex.Message);
                if (token.WaitHandle.WaitOne(5000)) break;
            }
        }

        WriteLog(logPath, "Service stopped.");
    }
}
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

function Set-TargetEntries($Entries) {
    $tvTargets.List.BeginUpdate()
    try {
        $tvTargets.List.Items.Clear()
        foreach ($e in @($Entries)) {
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
    $lvTargets.BeginUpdate()
    try {
        $lvTargets.Items.Clear()
        $up = 0; $down = 0
        foreach ($r in @($Results)) {
            $aliasTxt = if ($r.Alias) { $r.Alias } else { T 'liveNoAlias' }
            $it = New-Object System.Windows.Forms.ListViewItem($aliasTxt)
            [void]$it.SubItems.Add($r.Kind)
            [void]$it.SubItems.Add($r.Host)
            if ($r.Paused) {
                $it.Tag = 'PAUSED'
                [void]$it.SubItems.Add((T 'livePaused'))
                [void]$it.SubItems.Add('—')
            } elseif ($r.Success) {
                $up++
                $it.Tag = 'UP'
                $stTxt = T 'liveUp'
                if ($r.SslDaysLeft -ne -999) {
                    $stTxt += (' · SSL {0}' -f (T 'sslDaysShort' $r.SslDaysLeft))
                } elseif ($r.Kind -eq 'AUTO' -or $r.Kind -eq 'HTTP' -or $r.Kind -eq 'HTTPS') {
                    $stTxt += (' ({0})' -f $r.StatusText)
                }
                [void]$it.SubItems.Add($stTxt)
                [void]$it.SubItems.Add(('{0} ms' -f $r.RoundtripMs))
            } else {
                $down++
                $it.Tag = 'DOWN'
                $errDetail = if ($r.StatusText) { " ($($r.StatusText))" } else { '' }
                [void]$it.SubItems.Add(((T 'liveDown') + $errDetail))
                [void]$it.SubItems.Add('—')
            }
            [void]$it.SubItems.Add($r.CheckedAt.ToString('HH:mm:ss'))
            [void]$lvTargets.Items.Add($it)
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
    }
}

function Set-LiveCheckingState([bool]$Checking, $Targets = $null) {
    $btnLivePing.Enabled = (-not $Checking -and -not $App.Busy)
    $btnLivePing.Text    = if ($Checking) { T 'livePending' } else { T 'btnPingNow' }
    if ($Checking) {
        $liveBar.SplitMode = $false; $liveBar.Error = $false; $liveBar.OkMode = $false; $liveBar.Marquee = $true
        $lblLiveSum.Text = T 'statusChecking' (@($Targets).Count)
        if ($Targets -and @($Targets).Count -gt 0) {
            $lvTargets.BeginUpdate()
            try {
                if ($lvTargets.Items.Count -ne @($Targets).Count) {
                    $lvTargets.Items.Clear()
                    foreach ($t in @($Targets)) {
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
                    foreach ($it in $lvTargets.Items) {
                        if ([string]$it.Tag -eq 'PAUSED') { continue }
                        $it.Tag = 'WAIT'
                        $it.SubItems[3].Text = T 'livePending'
                    }
                }
            } finally {
                $lvTargets.EndUpdate()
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
        if ($App.SvcState -eq 'Running' -and (-not $App.EditMode) -and (-not $LiveForm.Visible)) {
            $targets = Get-TargetEntries
            $statRows = @(Read-UptimeStats)
            $statMap = @{}
            foreach ($sr in $statRows) { $statMap[$sr.Host.ToLowerInvariant()] = $sr }
            $upCnt = 0; $downList = New-Object System.Collections.Generic.List[string]; $activeCnt = 0; $matched = 0
            foreach ($tg in $targets) {
                if ($tg.Paused) { $App.TargetStatus[$tg.Host.ToLowerInvariant()] = 'PAUSED'; continue }
                $activeCnt++
                $sr = $statMap[$tg.Host.ToLowerInvariant()]
                if ($sr -and ($sr.LastStatus -eq 'UP' -or $sr.LastStatus -eq 'DOWN')) {
                    $matched++
                    $App.TargetStatus[$tg.Host.ToLowerInvariant()] = $sr.LastStatus
                    if ($sr.LastStatus -eq 'UP') { $upCnt++ }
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
                    $stTime = (Get-Item -LiteralPath $StatsFile -ErrorAction Stop).LastWriteTime
                    $lblLastCheck.Text = T 'statusLastCheck' ($stTime.ToString('HH:mm:ss'))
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
        $t = $ln.Trim()
        if (-not $t -or $t.StartsWith('#') -or $t.StartsWith(';') -or ($t.StartsWith('[') -and $t.EndsWith(']'))) { continue }

        # Detect delimited columns (CSV, semicolon, or tab-separated)
        $cols = $null
        if ($isCsv -or $t.Contains("`t") -or ($t.Contains(';') -and ($t -notmatch ' - ')) -or ($t.Contains(',') -and ($t -notmatch ' - '))) {
            $delim = if ($t.Contains("`t")) { "`t" } elseif ($t.Contains(';')) { ';' } else { ',' }
            $rawCols = @($t.Split([char]$delim) | ForEach-Object { $_.Trim().Trim('"').Trim() })
            if ($rawCols.Count -ge 2) { $cols = $rawCols }
        }

        $parsed = $null
        if ($cols) {
            $c0 = $cols[0].ToLowerInvariant()
            if ($lineIdx -le 2 -and $c0 -in @('ip', 'host', 'hostname', 'target', 'address', 'adres', 'hedef', 'ip address', 'ip adresi', 'url', 'server', 'sunucu', 'alias', 'ad', 'name', 'isim')) {
                continue
            }
            $h = $cols[0]
            if ($h) {
                $spec = $h; $al = ''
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
                        $spec = if ($m -eq 'ping') { $h } else { "${m}://${h}" }
                        $al = $c2
                    } else {
                        $al = $c1
                    }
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
        foreach ($i in $idxs) {
            $r = $ctx.results[$i]
            $spec = if ($useAuto) { "auto://$($r.Ip)" } else { $r.RecommendedSpec }
            $raw  = if ($r.Hostname) { "$spec - $($r.Hostname)" } else { $spec }
            $pe   = [PMUI.TargetEntry]::Parse($raw)
            if ($pe) {
                if ($seen.Add($pe.Host)) { $cur.Add($pe); $added++ } else { $dups++ }
            }
        }
        Set-TargetEntries @($cur)
        Save-ConfigSilent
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
    $btnExpCsv = New-Ctl 'FlatButton' $d 326 456 146 36; $btnExpCsv.Text = T 'btnExportCsv'
    $btnReset  = New-Ctl 'FlatButton' $d 480 456 130 36; $btnReset.Text = T 'btnResetStats'; $btnReset.Danger = $true
    $btnClose  = New-Ctl 'FlatButton' $d 680 456 120 36; $btnClose.Text = T 'btnClose'

    $ctx = @{ d = $d; lv = $lv; lblSum = $lblSum; btnRef = $btnRef; btnSend = $btnSend; rows = @() }

    $load = {
        $ctx.rows = @(Read-UptimeStats)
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
                    $it.Tag = if ($r.Uptime -ge 99.0) { 'UP' } elseif ($r.Uptime -ge 95.0) { 'WAIT' } else { 'DOWN' }
                    [void]$it.SubItems.Add(('{0:F2}%' -f $r.Uptime))
                } else {
                    $it.Tag = 'WAIT'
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
        $sfd.Filter = 'CSV (*.csv)|*.csv'
        $sfd.FileName = ('NetPulse_Uptime_{0:yyyyMMdd}.csv' -f (Get-Date))
        if ($sfd.ShowDialog($ctx.d) -eq 'OK') {
            try {
                $sb = New-Object System.Text.StringBuilder
                [void]$sb.AppendLine('Alias,Method,Target,UptimePct,Outages,AvgMs,TotalChecks,Status')
                foreach ($r in $ctx.rows) {
                    $al = '"' + ($r.Alias -replace '"', '""') + '"'
                    $up = if ($r.Uptime -ge 0) { '{0:F2}' -f $r.Uptime } else { '' }
                    $ms = if ($r.AvgMs -ge 0) { $r.AvgMs.ToString() } else { '' }
                    [void]$sb.AppendLine("$al,$($r.Kind),`"$($r.Host)`",$up,$($r.Outages),$ms,$($r.Total),$($r.LastStatus)")
                }
                [IO.File]::WriteAllText($sfd.FileName, $sb.ToString(), (New-Object System.Text.UTF8Encoding $true))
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
            @(Get-TargetEntries | ForEach-Object { [pscustomobject]@{ Host=$_.Host; Kind=$_.Kind; Alias=$_.Alias; Uptime=-1.0; Outages=0; AvgMs=-1; LastStatus=$(if($_.Paused){'PAUSED'}else{'UP'}) } })
        }
        foreach ($r in $srcRows) {
            $disp = if ($r.Alias) { "$($r.Alias) ($($r.Host))" } else { $r.Host }
            if ($r.Uptime -ge 0 -and $r.LastStatus -ne 'PAUSED') { $sumU += $r.Uptime; $cntU++ }
            $pctTxt = if ($r.LastStatus -eq 'PAUSED') { T 'livePaused' } elseif ($r.Uptime -ge 0) { '{0:F2}%' -f $r.Uptime } else { '—' }
            $pCol = if ($r.LastStatus -eq 'PAUSED') { '#64748b' } elseif ($r.Uptime -lt 0 -or $r.Uptime -ge 99.0) { '#16a34a' } elseif ($r.Uptime -ge 95.0) { '#d97706' } else { '#dc2626' }
            $msTxt = if ($r.AvgMs -ge 0) { "$($r.AvgMs) ms" } else { '—' }
            [void]$sb.AppendFormat("<tr style='border-bottom:1px solid #e2e8f0;'><td style='padding:8px 10px;'><b>{0}</b></td><td style='padding:8px 10px;color:#64748b;'>{1}</td><td style='padding:8px 10px;font-weight:600;color:{2};'>{3}</td><td style='padding:8px 10px;'>{4}</td><td style='padding:8px 10px;'>{5}</td></tr>",
                [System.Net.WebUtility]::HtmlEncode($disp), [System.Net.WebUtility]::HtmlEncode($r.Kind), $pCol, [System.Net.WebUtility]::HtmlEncode($pctTxt), $r.Outages, [System.Net.WebUtility]::HtmlEncode($msTxt))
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
            foreach ($e in $imported) {
                if ($seen.Add($e.Host)) {
                    $final.Add($e)
                    $added++
                } else {
                    $skipped++
                }
            }
            Set-TargetEntries @($final)
            Save-ConfigSilent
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
        Save-ConfigSilent
    } else {
        $selEntries = @($selIdx | ForEach-Object { $all[$_] })
        $opt = Show-BulkEditTargets $selEntries
        if (-not $opt) { return }
        if (-not $App.EditMode) { $App.IsMonitoring = $false; Set-EditMode $true }
        $selSet = New-Object 'System.Collections.Generic.HashSet[int]'
        foreach ($si in $selIdx) { [void]$selSet.Add($si) }
        $final = New-Object System.Collections.Generic.List[PMUI.TargetEntry]
        $seen  = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        for ($i = 0; $i -lt $all.Count; $i++) {
            if ($selSet.Contains($i)) {
                if ($opt.Append) {
                    if ($seen.Add($all[$i].Host)) { $final.Add($all[$i]) }
                }
                foreach ($ne in (Convert-EntryToSpecs $all[$i] $opt)) {
                    if ($seen.Add($ne.Host)) { $final.Add($ne) }
                }
            } else {
                if ($seen.Add($all[$i].Host)) { $final.Add($all[$i]) }
            }
        }
        Set-TargetEntries @($final)
        Save-ConfigSilent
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
    for ($i = 0; $i -lt $all.Count; $i++) {
        if ($selSet.Contains($i)) {
            foreach ($ne in (Convert-EntryToSpecs $all[$i] $Opt)) {
                if ($seen.Add($ne.Host)) { $final.Add($ne) }
            }
        } else {
            if ($seen.Add($all[$i].Host)) { $final.Add($all[$i]) }
        }
    }
    Set-TargetEntries @($final)
    Save-ConfigSilent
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
    foreach ($si in $selIdx) { $all[$si].Paused = $anyActive }
    Set-TargetEntries $all
    foreach ($si in $selIdx) { if ($si -lt $tvTargets.List.Items.Count) { $tvTargets.List.Items[$si].Selected = $true } }
    Save-ConfigSilent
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
        foreach ($e in (Get-TargetEntries)) { [void]$seen.Add($e.Host); $cur.Add($e) }
        foreach ($ne in ([PMUI.TargetEntry]::ParseLines($line))) {
            if ($seen.Add($ne.Host)) { $cur.Add($ne) }
        }
        Set-TargetEntries @($cur)
        Save-ConfigSilent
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
    $summaryHtml = if ($targets.Count -gt 0) {
        ($targets | ForEach-Object { [System.Net.WebUtility]::HtmlEncode($_.Display) }) -join '<br>'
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
