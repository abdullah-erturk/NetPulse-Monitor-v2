# Değişiklikler / Changelog

<details>
<summary><b>🇹🇷 Türkçe</b></summary>

## Sürüm Geçmişi

### v2.0 — NetPulse Monitor (Yeni Nesil Sürüm)

> **NetPulse Monitor v2**, eski **[Ping Monitor](https://github.com/abdullah-erturk/Ping-Monitor)** projesinin mimari, arayüz ve izleme motoru baştan tasarlanarak oluşturulan çok protokollü yeni nesil sürümüdür.

#### Yeni Özellikler

- **Çok Protokollü Ajansız İzleme:**
  - **`Otomatik (Akıllı)` (`auto://`):** Önce ICMP Ping dener; kapalıysa 12 yaygın portu (`3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100`) eşzamanlı kontrol eder ve çalışan ilk yöntemi önbelleğe alır (sticky fallback).
  - **`TCP Port` (`IP:Port`):** RDP, SMB, SSH, SQL, MySQL, PostgreSQL, RTSP, SMTP, Yazıcı ve özel port izleme.
  - **`HTTP / HTTPS` + SSL Sertifika İzleme:** Durum kodu doğrulaması ve sertifika bitişine belirlenen gün kala (varsayılan `14 gün`) uyarı e-postası.
  - **`DNS` (`dns://`):** IP adresleri için gerçek `UDP 53` DNS sunucu testi, alan adları için DNS çözümleme kontrolü.
- **Şeffaf Firewall Proxy Koruması (L7 Doğrulama):** Kurumsal güvenlik duvarlarının kapalı hedeflerin `80/443/8080` portlarına döndüğü sahte TCP `SYN-ACK` yanıtlarını eleyen gerçek HTTP `HEAD` ve TLS `ClientHello` doğrulaması eklendi.
- **Ultra Hızlı Ağ Keşfi / Subnet Tarama (`Araçlar ▾`):** Tam asenkron I/O ile `/24` alt ağ (254 IP + 5 temel port + ters DNS + dahili UDP NetBIOS isim çözümleme) ~2–3 saniyede taranır; yerel adaptör ve kayıtlı hedef VLAN hızlı seçicisi içerir.
- **Anlık Tek Hedef Port Tarayıcı:** **Hedef ekle / düzenle** penceresindeki **Port tara** düğmesi girilen hedefte 12 yaygın portu ~0,5 saniyede tarar, açık olanları yeşil `✓` ile öne çıkarır ve **`★ Tüm açık portlar`** ile çoklu ekleme sunar.
- **Uptime (%) İstatistikleri & Zamanlanmış Günlük Özet:** `uptime_stats.txt` tabanlı erişilebilirlik yüzdesi, kesinti sayısı, ortalama gecikme (`ms`), CSV dışa aktarma, anlık **Özeti şimdi gönder** ve zamanlanmış günlük HTML özet e-postası.
- **Hedef Bazlı Duraklatma & Akıllı Bakım Penceresi:** Sağ tıkla tekil veya toplu **Duraklat / Devam et** (`pause:` öneki) ve gece yarısını aşabilen sessiz saatler (`QuietStart` – `QuietEnd`) desteği; sessiz saatten önce kesinti uyarısı gitmiş hedefler sessiz saatte düzelirse kurtarma e-postası kuyruğa alınır ve pencere bittiğinde otomatik iletilir.
- **Akıllı İçe / Dışa Aktarma:** `.txt`, `.csv` ve `config.ini` dosyalarından hedef içe aktarma (belirsiz düz IP'ler otomatik `auto://` olarak eklenir) ve `.txt` / `.csv` dışa aktarma.
- **Hedef Takma Adları (Alias) & Canlı Durum Noktaları:** Her hedefe `-` / `|` / `#` / boşluk ayırıcılarıyla takma ad verme, interaktif hedef tablosu, toplu düzenleme, sağ tık hızlı yöntem değiştirme ve her satırın sonunda anlık yeşil/kırmızı/duraklatıldı durum göstergesi.
- **Canlı Hedef Durumu Penceresi:** İki renkli oransal ilerleme çubuğu, gecikme (`ms`), SSL kalan gün ve **Şimdi kontrol et** özet sonucu bildirimi.
- **Yerleşik Modern SMTP Motoru (`TcpClient + SslStream`):** Windows 11 / .NET 4.8 `SmtpClient` TLS hatalarını aşan, hem **Port 587 (STARTTLS)** hem **Port 465 (Implicit SSL/TLS)** destekli TLS 1.2 SMTP istemcisi.
- **Ayrı E-Posta Rapor Dil Şablonları (`src\report_lang\`):** Arayüz dilinden bağımsız yönetilebilen Türkçe ve İngilizce HTML e-posta şablonları (yerelleştirilmiş durum mesajları dahil).
- **Modüler `src\` Kaynak Yapısı & Tek Dosya Derleme (`src\build.ps1`):** Harici `Lang\` klasörü ihtiyacı kaldırıldı; tüm diller, C# kaynakları ve SHA-256 bütünlük denetimi tek `NetPulse Monitor.cmd` içine gömülür.

#### İyileştirmeler

- **Modern Koyu & Açık Tema:** WinBoot Studio çizgisinde yeniden tasarlanmış, yüksek DPI ölçeklemeli ve koyu/açık tema destekli arayüz.
- **Anlık Otomatik Kaydetme:** Hedef ve ayar değişiklikleri anında `config.ini`'ye kaydedilir; ana düğme doğrudan **İzlemeyi başlat** / **Durdur / Düzenle** akışını yönetir.
- **Tek Akıllı Servis Düğmesi:** Servisin kurulu olup olmamasına göre otomatik olarak **Hizmeti yükle** (mavi) veya **Hizmeti kaldır** (kırmızı) görünür.
- **Varsayılan Kontrol Aralığı:** Varsayılan kontrol aralığı `60 sn` yerine daha hızlı tepki veren `30 sn` yapıldı; hata eşiği ve tekrar uyarı süresi arayüzden yapılandırılabilir hale getirildi.
- **Güvenlik Sıkılaştırması:** `config.ini` dosya ACL izinleri otomatik olarak yalnızca `SYSTEM` ve `Administrators` ile sınırlandırılır; SMTP kimlik doğrulaması TLS aktif değilse iptal edilir (düz metin gönderim engellenir) ve SMTP şifreleri DPAPI (`LocalMachine`) ile korunur.

---

### v1.0 — Ping Monitor Enterprise (İlk Sürüm)

> Orijinal depo: [github.com/abdullah-erturk/Ping-Monitor](https://github.com/abdullah-erturk/Ping-Monitor)

- ICMP Ping tabanlı paralel hedef izleme (`Task Parallel Library`).
- Arka planda 7/24 çalışan C# Windows Servisi (`PingMonitorSvc.exe`) ve PowerShell WinForms arayüzü.
- 6 ardışık hata eşiği, 30 dakikalık tekrar uyarı bekleme süresi (anti-spam) ve düzelme (recovery) HTML e-postaları.
- Windows DPAPI ile şifrelenmiş SMTP parolası ve 1000 satırlık günlük (`service_log.txt`) yönetimi.
- Harici `Lang\Turkish.ini` ve `Lang\English.ini` dosyalarıyla Türkçe / İngilizce dil desteği.

</details>

---

<details>
<summary><b>🇬🇧 English</b></summary>

## Version History

### v2.0 — NetPulse Monitor (Next-Generation Release)

> **NetPulse Monitor v2** is the next-generation, multi-protocol evolution of **[Ping Monitor](https://github.com/abdullah-erturk/Ping-Monitor)**, redesigned from the ground up with a modern UI, expanded monitoring engine, and modular single-file build system.

#### New Features

- **Agentless Multi-Protocol Monitoring:**
  - **Auto (Smart) (`auto://`):** Tries ICMP Ping first; if blocked, concurrently probes 12 common ports (`3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100`) and caches the first working method (sticky failover).
  - **TCP Port (`IP:Port`):** Monitor RDP, SMB, SSH, SQL Server, MySQL, PostgreSQL, RTSP, SMTP, Printer, or any custom port.
  - **HTTP / HTTPS + SSL Expiry Monitoring:** Validates HTTP status codes and alerts ahead of HTTPS certificate expiration (default `14 days`).
  - **DNS (`dns://`):** Sends a live UDP 53 DNS query for IP targets or verifies DNS resolution for domain names.
- **Transparent Firewall Proxy Defense (L7 Verification):** Defeats corporate/campus firewall proxies that spoof TCP `SYN-ACK` on `80/443/8080` for offline hosts by verifying genuine HTTP response headers / TLS handshake bytes.
- **Ultra-Fast Subnet Discovery (`Tools ▾`):** Non-blocking async `/24` scanner (254 IPs + 5 core ports + reverse DNS + native UDP NetBIOS hostnames) completing in ~2–3 seconds, with an active adapter & configured target VLAN quick picker.
- **Instant Single-Host Port Scanner:** Click **Scan ports** in the Add/Edit Target dialog to probe 12 common ports in ~0.5s, highlighting open ports in green with a one-click **`★ All open ports`** option.
- **Uptime (%) Statistics & Scheduled Daily Summary:** Persistent `uptime_stats.txt` tracking availability %, outage counts, and average latency (`ms`), with CSV export, on-demand **Send summary now**, and scheduled daily HTML e-mail reports.
- **Per-Target Pause & Smart Maintenance Window:** Right-click **Pause / Resume** (`pause:` prefix) without removing targets, plus configurable quiet hours (`QuietStart` – `QuietEnd`, supporting overnight ranges) with deferred recovery e-mails once quiet hours end.
- **Smart Import / Export:** Import from `.txt`, `.csv`, and `config.ini` (plain IPs default to `auto://`) and export target lists to `.txt` or UTF-8 BOM `.csv`.
- **Target Aliases & Live Status Dots:** Friendly aliases (`IP - Alias`), selectable multi-edit target table, right-click quick method switching, and glowing green/red/paused status dots on every row.
- **Live Target Status Window:** Real-time table with two-tone proportional progress bar, latency (`ms`), SSL days left, and **Check now** summary popup.
- **Native TLS 1.2 SMTP Engine (`TcpClient + SslStream`):** Replaces `.NET 4.8 SmtpClient` to eliminate Windows 11 TLS errors and support both **Port 587 (STARTTLS)** and **Port 465 (Implicit SSL/TLS)**.
- **Dedicated E-Mail Report Localization (`src\report_lang\`):** Localized Turkish and English HTML report templates (including localized probe result texts).
- **Modular `src\` Architecture & Single-File Builder (`src\build.ps1`):** Eliminates external `Lang\` folder requirement; embeds all languages, C# sources, and SHA-256 self-integrity verification into one `NetPulse Monitor.cmd`.

#### Improvements

- **Modern Dark & Light Theme:** DPI-aware WinBoot Studio-inspired glassmorphic UI with instant theme switching.
- **Instant Auto-Save:** All target and configuration changes auto-save to `config.ini`; the primary button cleanly controls **Start monitoring** / **Stop / Edit**.
- **Single Smart Service Button:** Dynamically switches between primary **Install service** and danger **Uninstall service** based on live service status.
- **Default Check Interval:** Reduced default interval from `60s` to `30s` with configurable failure threshold and alert cooldown right in the GUI.
- **Hardened Config & SMTP Security:** Automatically restricts `config.ini` ACLs to `SYSTEM` and `Administrators`, refuses plaintext SMTP `AUTH` when TLS is inactive, and protects SMTP credentials via Windows DPAPI (`LocalMachine`).

---

### v1.0 — Ping Monitor Enterprise (Original Release)

> Original repository: [github.com/abdullah-erturk/Ping-Monitor](https://github.com/abdullah-erturk/Ping-Monitor)

- Parallel ICMP Ping monitoring using the .NET Task Parallel Library.
- 24/7 background Windows Service (`PingMonitorSvc.exe`) paired with a PowerShell WinForms GUI.
- 6 consecutive failure threshold, 30-minute anti-spam alert cooldown, and green recovery HTML e-mails.
- Windows DPAPI SMTP password encryption and 1000-line rotating log viewer (`service_log.txt`).
- Bilingual Turkish / English UI via external `Lang\Turkish.ini` and `Lang\English.ini` files.

</details>
