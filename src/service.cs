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
        if (s == "ukr" || s == "ukrainian") return "uk";
        return s;
    }

    private static Dictionary<string, string> LoadReportStrings(string langCode, string baseDir)
    {
        Dictionary<string, Dictionary<string, string>> all = new Dictionary<string, Dictionary<string, string>>(StringComparer.OrdinalIgnoreCase);
        /* @@REPORT_LANG_CS@@ */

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

            List<TargetItem> grpDown = new List<TargetItem>();
            List<TargetItem> grpUp = new List<TargetItem>();
            List<TargetItem> grpPaused = new List<TargetItem>();
            List<TargetItem> grpUnknown = new List<TargetItem>();

            foreach (TargetItem t in targets)
            {
                StatEntry st = null;
                stats.TryGetValue(t.Host, out st);
                if (t.Paused)
                {
                    grpPaused.Add(t);
                }
                else if (st != null && string.Equals(st.LastStatus, "DOWN", StringComparison.OrdinalIgnoreCase))
                {
                    grpDown.Add(t);
                }
                else if (st != null && (string.Equals(st.LastStatus, "UP", StringComparison.OrdinalIgnoreCase) || st.TotalChecks > 0))
                {
                    grpUp.Add(t);
                }
                else
                {
                    grpUnknown.Add(t);
                }
            }

            Action<string, List<TargetItem>, string, string, string> appendGroup = delegate(string headerText, List<TargetItem> list, string bg, string fg, string icon)
            {
                if (list.Count == 0) return;
                rows.AppendFormat(
                    "<tr style='background:{0};border-top:2px solid #e2e8f0;border-bottom:1px solid #e2e8f0;'>" +
                    "<td colspan='5' style='padding:7px 10px;font-weight:700;font-size:12px;color:{1};'>{2} {3}</td></tr>",
                    bg, fg, icon, WebUtility.HtmlEncode(headerText));
                foreach (TargetItem t in list)
                {
                    StatEntry st = null;
                    stats.TryGetValue(t.Host, out st);
                    double upPct = (st != null && st.TotalChecks > 0) ? (st.OkChecks * 100.0 / st.TotalChecks) : (t.Paused ? 100.0 : 0.0);
                    if (!t.Paused && st != null && st.TotalChecks > 0) { sumUp += upPct; counted++; }
                    long outages = st != null ? st.Outages : 0;
                    string avgMs = (st != null && st.MsCount > 0) ? ((st.SumMs / st.MsCount) + " ms") : "—";
                    string pctColor = t.Paused ? "#64748b" : (st == null || st.TotalChecks == 0 ? "#64748b" : (upPct >= 99.0 ? "#16a34a" : (upPct >= 95.0 ? "#d97706" : "#dc2626")));
                    string pctTxt = t.Paused ? RT(rm, "sumPaused") : (st != null && st.TotalChecks > 0 ? string.Format("{0:F2}%", upPct) : "—");
                    string nameColor = t.Paused ? "#64748b" : "#1e293b";
                    rows.AppendFormat(
                        "<tr style='border-bottom:1px solid #e2e8f0;'>" +
                        "<td style='padding:8px 10px;color:{6};'><b>{0}</b></td>" +
                        "<td style='padding:8px 10px;color:#64748b;'>{1}</td>" +
                        "<td style='padding:8px 10px;font-weight:600;color:{2};'>{3}</td>" +
                        "<td style='padding:8px 10px;'>{4}</td>" +
                        "<td style='padding:8px 10px;'>{5}</td></tr>",
                        WebUtility.HtmlEncode(t.Display), WebUtility.HtmlEncode(t.Kind), pctColor, WebUtility.HtmlEncode(pctTxt), outages, WebUtility.HtmlEncode(avgMs), nameColor);
                }
            };

            appendGroup(RT(rm, "grpDown", grpDown.Count), grpDown, "#fef2f2", "#991b1b", "&#9679;");
            appendGroup(RT(rm, "grpUp", grpUp.Count), grpUp, "#f0fdf4", "#166534", "&#9679;");
            appendGroup(RT(rm, "grpPaused", grpPaused.Count), grpPaused, "#f1f5f9", "#475569", "&#10074;&#10074;");
            appendGroup(RT(rm, "grpUnknown", grpUnknown.Count), grpUnknown, "#f8fafc", "#475569", "&#9675;");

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
