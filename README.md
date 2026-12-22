<div align="center">

<a href="https://buymeacoffee.com/abdullaherturk" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" style="height: 60px !important;width: 217px !important;"></a>

# NetPulse Monitor v2

![Version](https://img.shields.io/badge/version-2.0-6366F1?style=for-the-badge)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?style=for-the-badge&logo=windows11&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE?style=for-the-badge&logo=powershell&logoColor=white)
![.NET Framework](https://img.shields.io/badge/.NET%20Framework-4.x-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)
![Multi Language](https://img.shields.io/badge/multi--language-38BDF8?style=for-the-badge)

![Single File](https://img.shields.io/badge/single%20file-no%20install-4ADE80?style=for-the-badge)
![Agentless](https://img.shields.io/badge/agentless-ICMP%20%7C%20TCP%20%7C%20HTTP%2FS%20%7C%20SSL%20%7C%20DNS-818CF8?style=for-the-badge)
![Windows Service](https://img.shields.io/badge/Windows%20Service-24%2F7-4ADE80?style=for-the-badge)
![DPAPI](https://img.shields.io/badge/SMTP%20Password-DPAPI%20Encrypted-FBBF24?style=for-the-badge)

**Hedef cihazlara ajan kurmadan 7/24 çalışan, çok protokollü kurumsal ağ izleme ve e-posta bildirim servisi**

**Agentless 24/7 multi-protocol network monitoring and automated e-mail alerting Windows service**

![NetPulse Monitor v2](images/en_main.png)

## Download Link:
[![Stable?](https://img.shields.io/badge/Release-v2.svg?style=flat)](https://github.com/abdullah-erturk/NetPulse-Monitor-v2/archive/refs/heads/main.zip)

> 🔄 **Önceki Sürüm / Predecessor:** **NetPulse Monitor v2**, eski **[Ping Monitor](https://github.com/abdullah-erturk/Ping-Monitor)** projesinin tamamen yenilenmiş ve çok daha gelişmiş yeni nesil sürümüdür. Sadece ICMP Ping ile sınırlı kalan ilk sürümden farklı olarak; **Akıllı Otomatik canlılık (12 port yedekli)**, **TCP port**, **HTTP/HTTPS + SSL sertifika takibi**, **DNS sunucu kontrolü**, **2 saniyelik alt ağ keşfi**, **Uptime (%) istatistikleri**, **bakım penceresi**, **günlük özet raporu** ve **koyu/açık modern arayüz** ile kurumsal seviyeye taşınmıştır.
>
> **NetPulse Monitor v2** is the completely redesigned, next-generation successor to **[Ping Monitor](https://github.com/abdullah-erturk/Ping-Monitor)** — evolving from a simple ICMP ping checker into a full multi-protocol monitoring suite with Smart Auto failover (12 common ports), TCP port & HTTP/HTTPS + SSL expiry checks, DNS probing, ultra-fast subnet discovery, Uptime (%) analytics, maintenance windows, daily summary reports, and a modern dark/light UI.

</div>

---

<details>
<summary><b>🇹🇷 Türkçe</b></summary>

![NetPulse Monitor Koyu Tema](images/tr_main_dark.png)

## Nedir?

**NetPulse Monitor v2**, sunucularınızı, ağ cihazlarınızı, RDP/SQL/SSH servislerinizi, web sitelerinizi, SSL sertifikalarınızı ve DNS sunucularınızı **hedef cihazlara hiçbir yazılım (ajan) kurmadan** 7/24 takip eden, tek dosyalık bir Windows izleme uygulaması ve arka plan Windows servisidir.

Kurulum gerektirmez: **`NetPulse Monitor.cmd`** dosyasını çalıştırmanız yeterlidir. Arayüz, tüm dil dosyaları, e-posta rapor şablonları ve arka plan Windows servisi kodu tek dosyanın içine gömülüdür; harici `lang\` klasörü veya ek kütüphane gerektirmez. Yönetici izni yoksa kendisi talep eder.

## Öne Çıkan Özellikler

- **Tek Dosya & Kurulumsuz:** Arayüz, Türkçe/İngilizce dil dosyaları, e-posta rapor çevirileri ve C# Windows Servisi kaynak kodu `NetPulse Monitor.cmd` içinde gömülüdür. Her açılışta kendi **SHA-256 bütünlük denetimini** yapar.
- **Akıllı Çoklu İzleme Protokolleri (Ajansız):**
  - **`Otomatik (Akıllı)` (`auto://`):** Önce ICMP Ping dener; VLAN veya firewall nedeniyle ping kapalıysa 12 yaygın portu (`3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100`) paralel tarar ve çalışan ilk yöntemi hatırlar (**sticky cache** — sonraki turlarda port taraması yapmaz). Hatırlanan port düşerse otomatik diğerlerine geçer.
  - **`ICMP Ping`:** Klasik erişilebilirlik ve gecikme (`ms`) kontrolü.
  - **`TCP Port` (`IP:Port`):** RDP (`3389`), SMB (`445`), SSH (`22`), SQL Server (`1433`), MySQL (`3306`), PostgreSQL (`5432`), RTSP kamera (`554`), SMTP (`587`), Yazıcı (`9100`) veya dilediğiniz özel port.
  - **`HTTP / HTTPS` + SSL Sertifika Takibi:** Web sitelerinin `2xx/3xx` durum kodlarını denetler ve HTTPS sertifikalarının kalan gün sayısını takip ederek belirlenen gün kala (varsayılan `14 gün`) uyarı e-postası gönderir.
  - **`DNS` (`dns://`):** IP girildiğinde ilgili sunucunun `UDP 53` DNS hizmeti verip vermediğini, alan adı girildiğinde DNS çözümlemesini doğrular.
- **Şeffaf Firewall Proxy Koruması (Anti-Proxy L7 Doğrulama):** Kurumsal/üniversite ağlarında FortiGate, Palo Alto gibi güvenlik duvarları kapalı IP'lerin `80/443` portlarına sahte TCP `SYN-ACK` dönebilir. NetPulse Monitor, `80/443/8080` portlarında ham TCP bağlantısıyla yetinmeyip gerçek **HTTP/TLS yanıt baytlarını** doğrulayarak yanlış pozitifleri engeller.
- **İnteraktif Hedef Listesi, Takma Ad & Anlık Durum Noktası:**
  - Her hedefe kolay tanımlanabilir takma ad (`10.0.10.20:3389 - ERP Server`) verilebilir.
  - Satır sonundaki **Durum** sütununda parlayan yeşil (**erişilebilir**), kırmızı (**erişilemiyor**), `||` (**duraklatıldı**) veya gri (**beklemede**) göstergeleriyle tüm cihazlar tek bakışta görülür.
  - Çift tıklama, çoklu seçimle toplu düzenleme, sağ tık hızlı yöntem değiştirme ve **Duraklat / Devam et** (`pause:`) desteği.
  - **Anlık Port Tarayıcı:** Hedef ekle/düzenle penceresindeki **Port tara** düğmesi, girilen IP'deki 12 yaygın portu ~0,5 saniyede tarayıp açık olanları yeşil **`✓`** ile öne çıkarır; birden fazla açık port varsa tek tıkla **`★ Tüm açık portlar`** eklenebilir.

  ![Hedef ekleme ve anlık port tarama](images/tr_add_target.png)

- **Canlı Hedef Durumu Penceresi:** Tüm hedeflerin anlık yöntem, erişilebilirlik, SSL kalan gün, gecikme (`ms`) ve son kontrol saatini iki renkli (yeşil/kırmızı) oransal ilerleme çubuğuyla gösterir. **Şimdi kontrol et** düğmesi kontrol sonucunu özet bildirim penceresiyle raporlar.

  ![Canlı hedef durumu](images/tr_live.png)

- **Ultra Hızlı Ağ Keşfi / Subnet Tarama (`Araçlar ▾`):**
  - Tam asenkron I/O (`Ping.SendPingAsync` + 200 eşzamanlı soket) ile bir `/24` alt ağın tamamını (254 IP + 5 temel port + ters DNS + NetBIOS isim çözümleme) **~2–3 saniyede** tarar.
  - Ping kapalı olsa bile açık portlarından cihazları bulur.
  - Yerel ağ adaptörlerini ve hedef listenizdeki diğer VLAN'ları hızlı seçim listesinden tek tıkla seçip keşfedilen cihazları **Otomatik (Akıllı)** veya **Önerilen yöntem** olarak listeye ekleyebilirsiniz.

  ![Ağ keşfi ve alt ağ tarama](images/tr_scan.png)

- **Uptime (%) İstatistikleri & Günlük Özet Raporu (`Araçlar ▾`):**
  - Her hedefin toplam kontrol sayısı, **Uptime %**, kesinti sayısı ve ortalama gecikme (`ms`) verilerini `uptime_stats.txt` dosyasında biriktirir.
  - Tablodan verileri yenileyebilir, **CSV dışa aktar** ile Excel'e alabilir veya **Özeti şimdi gönder** ile anında HTML özet e-postası gönderebilirsiniz.

  ![Uptime istatistikleri](images/tr_stats.png)

- **Bakım Penceresi (Sessiz Saatler) & Zamanlanmış Günlük Özet (`Araçlar ▾`):**
  - Planlı bakım saatlerinde (ör. `23:30 – 01:00`, gece yarısını aşan aralıklar dahil) servis izlemeye devam eder ancak uyarı e-postası göndermez.
  - **Akıllı sessiz saat bildirimleri:** Sessiz saatte başlayan bir kesinti pencere bitinceye kadar sürerse ilk kontrolde gecikmeden uyarı gönderilir; sessiz saat içinde düzelirse gereksiz "düzeldi" e-postası atılmaz. Sessiz saatten önce kesinti e-postası gitmiş bir hedef sessiz saatte düzelirse, **"düzeldi" e-postası kuyruğa alınır** ve sessiz pencere bittiğinde hedef hâlâ ayaktaysa otomatik olarak iletilir.
  - Belirlenen saatte (varsayılan `08:30`) tüm hedeflerin Uptime özet tablosunu otomatik HTML e-posta olarak iletir (geçici SMTP hatasında aynı gün içinde yeniden dener).

  ![Bakım saatleri ve günlük özet](images/tr_schedule.png)

- **Akıllı İçe / Dışa Aktarma:** `.txt`, `.csv` ve eski `config.ini` dosyalarından tek tıkla hedef içe aktarır (düz IP'leri otomatik `auto://` yapar, geçersiz veya tekrar eden satırları eler); mevcut hedef listesini `.txt` veya `.csv` olarak dışa aktarır.
- **Anlık Otomatik Kayıt & Akıllı Servis Düğmesi:** Arayüzde yaptığınız her değişiklik (ekleme, silme, düzenleme, duraklatma, SMTP/zamanlama ayarları) `config.ini` dosyasına otomatik işlenir. Sağ alttaki servis düğmesi servisin durumuna göre otomatik olarak **Hizmeti yükle** veya **Hizmeti kaldır** haline dönüşür.
- **Modern SMTP Motoru (Port 587 STARTTLS & Port 465 SSL/TLS) & DPAPI Güvenlik:**
  - .NET 4.8 `SmtpClient` kaynaklı Windows 11 TLS sorunlarını aşan yerleşik `TcpClient + SslStream (TLS 1.2)` SMTP motoru; Gmail, Microsoft 365 ve kurum içi SMTP sunucularıyla sorunsuz çalışır. TLS aktif olmadan kimlik doğrulama (`AUTH`) yapılmasını engelleyerek parolanın düz metin gönderilmesine izin vermez.
  - SMTP parolaları Windows **DPAPI (`LocalMachine`)** ile şifrelenir ve `config.ini` dosya izinleri yalnızca `SYSTEM` ve `Administrators` ile sınırlandırılır.
- **Zengin Yerelleştirilmiş HTML E-Posta Raporları:** Kesinti (**DOWN**), Düzelme (**RECOVERY**), **SSL Bitiş Uyarısı**, **Test E-Postası** ve **Günlük Uptime Özeti** e-postaları ayrı rapor dil şablonlarıyla (`report_lang\tr.ini`, `report_lang\en.ini`) gönderilir.

  | Kesinti Bildirimi | Günlük Uptime Özet Raporu |
  | :---: | :---: |
  | ![Kesinti bildirimi](images/tr_email_alert.png) | ![Günlük özet raporu](images/tr_email_summary.png) |

- **Yerleşik Servis Günlüğü:** 1000 satırlık otomatik rotasyon, tek tıkla kopyalama, farklı kaydetme ve temizleme.

  ![Servis günlüğü](images/tr_log.png)

- **Açık ve Koyu Tema:** Sağ üstteki güneş / ay simgesiyle anında tema değişimi.

  ![Açık tema](images/tr_main_light.png)

## Ping Monitor (v1) ile Karşılaştırma

| Özellik | [Ping Monitor v1](https://github.com/abdullah-erturk/Ping-Monitor) | NetPulse Monitor v2 |
| :--- | :---: | :---: |
| **İzleme Yöntemleri** | Yalnızca ICMP Ping | Akıllı Otomatik (12 port), Ping, TCP Port, HTTP/HTTPS, SSL, DNS |
| **Dağıtım** | `.cmd` + harici `Lang\` klasörü | Tek dosya `NetPulse Monitor.cmd` (tüm diller gömülü + SHA-256) |
| **Hedef Takma Adı (Alias)** | ❌ | ✅ (`IP - Takma Ad`) |
| **Şeffaf Firewall Proxy Koruması** | ❌ | ✅ (`80/443/8080` gerçek HTTP/TLS doğrulaması) |
| **Anlık Port Tarayıcı & Subnet Keşfi** | ❌ | ✅ (~2 sn `/24` asenkron tarama + 12 port tek tık keşif) |
| **Uptime (%) & Günlük Özet Raporu** | ❌ | ✅ (Canlı tablo, CSV dışa aktarma, zamanlanmış HTML mail) |
| **Hedef Duraklatma & Bakım Penceresi** | ❌ | ✅ (`pause:` + sessiz saatler) |
| **İçe / Dışa Aktarma** | ❌ | ✅ (`.txt`, `.csv`, `.ini`) |
| **SMTP Desteği** | Port 587 (`.NET SmtpClient`) | Yerleşik TLS 1.2 motoru — Port **587 (STARTTLS)** & **465 (SSL/TLS)** |
| **Arayüz & Tema** | Klasik tek tema WinForms | Modern koyu / açık tema + canlı satır durum noktaları |

## Hedef Söz Dizimi

| Biçim | Yöntem | Açıklama |
| :--- | :---: | :--- |
| `auto://10.0.10.10 - DC01 Core` | `AUTO` | Ping + 12 yaygın port yedekli akıllı canlılık |
| `10.0.10.10 - Ana Sunucu` | `PING` | Yalnızca ICMP Ping kontrolü |
| `10.0.10.20:3389 - ERP Server` | `TCP` | Belirli TCP port kontrolü (RDP, SQL, SSH vb.) |
| `https://portal.contoso.com - Web` | `HTTPS` | HTTP durum kodu + SSL sertifika gün takibi |
| `dns://10.0.10.10 - Primary DNS` | `DNS` | IP için UDP 53 DNS sunucu testi, domain için çözümleme |
| `pause:auto://10.0.10.55 - Test` | `PAUSED` | Hedefi silmeden geçici olarak izleme dışı bırakır |

## Kurulum ve Kullanım

1. `NetPulse Monitor.cmd` dosyasını bir klasöre koyun ve çalıştırın (yönetici izni otomatik istenir).
2. **+ Ekle**, **İçe aktar** veya **Araçlar ▾ → Ağ keşfi / Subnet tara** ile izleyeceğiniz hedefleri ekleyin.
3. Sağ karttan SMTP bilgilerini (Gmail için 16 haneli Uygulama Şifresi), alıcı e-posta adreslerini ve kontrol aralığını girin; değişiklikler `config.ini` dosyasına anında kaydedilir.
4. **Test e-maili** düğmesiyle e-posta teslimatını doğrulayın.
5. Anlık izleme için **İzlemeyi başlat**, 7/24 arka plan takibi için **Hizmeti yükle** düğmesine basın.

Sürüm geçmişi için [CHANGELOG.md](CHANGELOG.md) dosyasına bakın.

## Gereksinimler

- Windows 10 veya Windows 11
- Yönetici izni (Windows servisi kurulumu ve `config.ini` ACL güvenliği için)
- Windows PowerShell 5.1 ve .NET Framework 4.8 (Windows ile birlikte gelir)

## `src` Klasörü (Geliştiriciler ve Çevirmenler İçin)

`NetPulse Monitor.cmd` **üretilmiş (derlenmiş) bir dosyadır**; doğrudan düzenlenmez. Kaynak parçalar `src\` klasöründedir:

- `src\launcher.bat` — Hibrit Batch/PowerShell başlatıcı ve SHA-256 bütünlük denetimi
- `src\app.ps1` — PowerShell WinForms uygulama mantığı ve pencereler
- `src\ui.cs` — C# özel tema/kontroller, asenkron ağ/tarama motoru ve yerleşik SMTP istemcisi
- `src\service.cs` — C# 7/24 Windows Servisi (`NetPulseMonitorSvc.exe`)
- `src\lang\*.ini` — Arayüz dil dosyaları (`tr.ini`, `en.ini`)
- `src\report_lang\*.ini` — E-posta rapor dil şablonları (`tr.ini`, `en.ini`)
- `src\build.ps1` — Tüm bileşenleri derleyip doğrulayan ve tek dosya `NetPulse Monitor.cmd` üreten derleme betiği

Yeni bir dil eklemek için `src\lang\en.ini` ve `src\report_lang\en.ini` dosyalarını yeni dil koduyla (ör. `de.ini`) kopyalayıp çevirmeniz ve `src\build.ps1` çalıştırmanız yeterlidir.

</details>

---

<details>
<summary><b>🇬🇧 English</b></summary>

![NetPulse Monitor Dark Theme](images/en_main.png)

## What is it?

**NetPulse Monitor v2** is a single-file, agentless Windows monitoring application and 24/7 background Windows Service that tracks servers, network devices, TCP services (RDP, SQL, SSH, SMB, cameras, printers), websites, SSL certificate expiration, and DNS servers — sending localized HTML alert, recovery, and daily summary e-mails without installing anything on target hosts.

No installation required: simply run **`NetPulse Monitor.cmd`**. The UI, all localizations, HTML e-mail templates, and Windows Service C# source are embedded inside one self-verifying file.

## Key Features

- **Single-File & Portable:** Zero external dependencies — UI, translations, e-mail templates, and Windows Service source are compiled into `NetPulse Monitor.cmd` with built-in **SHA-256 self-integrity verification** on startup.
- **Agentless Multi-Protocol Probing:**
  - **Auto (Smart) (`auto://`):** Tries ICMP Ping first; if blocked across VLANs or firewalls, probes 12 common ports (`3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100`) concurrently and caches the first working method (**sticky failover**). Automatically falls back to remaining ports if the cached one goes down.
  - **ICMP Ping:** Classic availability and latency (`ms`) check.
  - **TCP Port (`IP:Port`):** Monitor RDP (`3389`), SMB (`445`), SSH (`22`), SQL (`1433`), MySQL (`3306`), PostgreSQL (`5432`), RTSP (`554`), SMTP (`587`), Printer (`9100`), or any custom port.
  - **HTTP / HTTPS + SSL Expiry Alerts:** Checks `2xx/3xx` HTTP responses and monitors HTTPS certificate validity, sending advance expiration alerts (default `14 days`).
  - **DNS (`dns://`):** Sends a live UDP 53 root NS query when given an IP address, or verifies DNS resolution for domains.
- **Transparent Firewall Proxy Defense (L7 Verification):** Defeats enterprise firewalls (FortiGate, Palo Alto, etc.) that spoof TCP `SYN-ACK` on ports `80/443/8080` for offline hosts by verifying actual **HTTP response headers / TLS handshake bytes**.
- **Interactive Target List with Aliases & Live Status Dots:**
  - Assign friendly aliases (`10.0.10.20:3389 - ERP Server`), edit single or multiple targets in bulk, right-click to switch methods or **Pause / Resume** (`pause:`), and see live green/red/paused status dots right in the main list.
  - **Instant 12-Port Scanner:** Click **Scan ports** in the Add/Edit Target dialog to probe 12 common ports on a host in ~0.5s, highlighting open ports in green with a one-click **`★ All open ports`** option.

  ![Add target and instant port scanner](images/en_add_target.png)

- **Live Target Status Window:** Displays real-time method, reachability, SSL days remaining, latency (`ms`), and last check time with a two-tone proportional progress bar and a **Check now** summary popup.

  ![Live target status](images/en_live.png)

- **Ultra-Fast Subnet Discovery (`Tools ▾`):** Scans a full `/24` subnet (254 IPs + 5 core ports + reverse DNS + native UDP NetBIOS hostnames) in **~2–3 seconds** via non-blocking async I/O, complete with an active network adapter / target VLAN quick picker.

  ![Network discovery and subnet scanner](images/en_scan.png)

- **Uptime (%) Analytics (`Tools ▾`):** Tracks per-target check count, Uptime %, outage count, and average latency (`ms`) with CSV export and one-click **Send summary now**.

  ![Uptime statistics](images/en_stats.png)

- **Maintenance Window & Scheduled Daily Summary (`Tools ▾`):**
  - Suppresses alert e-mails during configurable quiet hours (supports overnight windows like `23:30 – 01:00`) while continuing to monitor and log events.
  - **Smart quiet-hours alerting:** Outages that persist past the maintenance window alert immediately once quiet hours end, while outages that start and resolve entirely within quiet hours never emit orphan recovery e-mails. If a target alerted **before** quiet hours and recovers **during** quiet hours, its recovery e-mail is queued and sent automatically once quiet hours finish (as long as the target is still up).
  - Delivers automated daily HTML uptime summary reports at a scheduled time (default `08:30`), automatically retrying later the same day if SMTP fails transiently.

  ![Maintenance window and daily summary](images/en_schedule.png)

- **Smart Import / Export & Instant Auto-Save:** Import from `.txt`, `.csv`, or legacy `config.ini` (plain IPs default to `auto://`), export to `.txt`/`.csv`, and persist all UI changes to `config.ini` automatically. The bottom-right service button automatically adapts between **Install service** and **Uninstall service**.
- **Native TLS 1.2 SMTP Engine & DPAPI Security:** Custom `TcpClient + SslStream` SMTP engine supporting both **Port 587 (STARTTLS)** and **Port 465 (Implicit SSL/TLS)**, bypassing Windows 11 `.NET 4.8 SmtpClient` TLS issues and refusing plaintext `AUTH` if TLS is not active. Passwords are protected via Windows DPAPI (`LocalMachine`) with restricted `SYSTEM` + `Administrators` file ACLs.
- **Localized HTML E-Mail Reports:** Clean HTML templates for Down Alerts, Recovery, SSL Expiry Warnings, Test E-Mails, and Daily Uptime Summaries (`report_lang\en.ini`, `report_lang\tr.ini`).

  | Outage Alert E-Mail | Daily Uptime Summary E-Mail |
  | :---: | :---: |
  | ![Outage alert](images/en_email_alert.png) | ![Daily uptime summary](images/en_email_summary.png) |

- **Built-In Service Log Viewer:** 1000-line rolling log with one-click copy, save-as, and clear.

  ![Service log viewer](images/en_log.png)

- **Modern Dark & Light Theme:** Instant dark/light toggle via the top-right sun/moon icon.

  ![Light theme](images/en_main_light.png)

## Comparison with Ping Monitor (v1)

| Feature | [Ping Monitor v1](https://github.com/abdullah-erturk/Ping-Monitor) | NetPulse Monitor v2 |
| :--- | :---: | :---: |
| **Check Protocols** | ICMP Ping only | Smart Auto (12 ports), Ping, TCP Port, HTTP/HTTPS, SSL, DNS |
| **Distribution** | `.cmd` + external `Lang\` folder | Single-file `NetPulse Monitor.cmd` (embedded langs + SHA-256) |
| **Target Aliases** | ❌ | ✅ (`IP - Alias`) |
| **Firewall Proxy Defense (L7)** | ❌ | ✅ (Real HTTP/TLS verification on `80/443/8080`) |
| **Port Scanner & Subnet Discovery** | ❌ | ✅ (~2s async `/24` scan + instant 12-port probe) |
| **Uptime (%) & Daily Summary** | ❌ | ✅ (Live table, CSV export, scheduled HTML summary) |
| **Per-Target Pause & Quiet Hours** | ❌ | ✅ (`pause:` + maintenance window) |
| **Import / Export** | ❌ | ✅ (`.txt`, `.csv`, `.ini`) |
| **SMTP Engine** | Port 587 (`.NET SmtpClient`) | Native TLS 1.2 — Port **587 (STARTTLS)** & **465 (SSL/TLS)** |
| **UI & Themes** | Basic single-theme WinForms | Modern dark/light glassmorphic UI + inline status dots |

## Quick Start

1. Download `NetPulse Monitor.cmd` into a folder and run it (elevates automatically if needed).
2. Add targets via **+ Add**, **Import**, or **Tools ▾ → Network discovery / Subnet scan**.
3. Enter your SMTP server, credentials, and recipient e-mail addresses (saved automatically to `config.ini`).
4. Click **Test e-mail** to verify delivery.
5. Click **Start monitoring** for interactive UI monitoring, or **Install service** for 24/7 background Windows Service monitoring.

See [CHANGELOG.md](CHANGELOG.md) for the complete version history.

## Requirements

- Windows 10 or Windows 11
- Administrator privileges (for Windows Service installation and `config.ini` ACL protection)
- Windows PowerShell 5.1 and .NET Framework 4.8 (built into Windows)

## Building from `src\`

`NetPulse Monitor.cmd` is a generated artifact built from `src\` via `src\build.ps1`:

- `src\launcher.bat` — Hybrid Batch/PowerShell launcher with SHA-256 self-check
- `src\app.ps1` — WinForms GUI and workflow logic
- `src\ui.cs` — Custom controls, async scanner/probe engine, and native SMTP client
- `src\service.cs` — 24/7 Windows Service (`NetPulseMonitorSvc.exe`)
- `src\lang\*.ini` — UI language files (`en.ini`, `tr.ini`)
- `src\report_lang\*.ini` — Localized HTML e-mail templates (`en.ini`, `tr.ini`)
- `src\build.ps1` — Compiles C# sources, embeds all languages, verifies syntax, and writes `NetPulse Monitor.cmd`

</details>

---

<div align="center">

Made with ❤️ by **[Abdullah ERTÜRK](https://github.com/abdullah-erturk)**

[🌐 erturk-dev.netlify.app](https://erturk-dev.netlify.app) · [☕ Buy me a coffee](https://buymeacoffee.com/abdullaherturk)

</div>
