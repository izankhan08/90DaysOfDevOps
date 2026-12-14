# Day 14 – Networking Fundamentals & Hands-on Checks

**Date:** 14 December 2026  
**Environment:** Ubuntu 24.04 (WSL2)  
**Target:** google.com

## 1. Networking concepts

| OSI layer | TCP/IP layer | Examples / purpose |
|---|---|---|
| 7 – Application | Application | HTTP, HTTPS, DNS |
| 6 – Presentation | Application | Encoding, encryption |
| 5 – Session | Application | Session management |
| 4 – Transport | Transport | TCP, UDP, ports |
| 3 – Network | Internet | IP, ICMP, routing |
| 2 – Data Link | Link | Ethernet, MAC addresses |
| 1 – Physical | Link | Physical transmission |

- OSI is a seven-layer reference model; TCP/IP groups networking functions into four layers.
- IP handles addressing and routing. TCP provides reliable transport; UDP provides datagram transport. HTTP/HTTPS and DNS are application-layer protocols.
- Example: `curl https://example.com` normally uses HTTP over TLS over TCP over IP (HTTP/3 instead uses QUIC over UDP).

## 2. Network identity

```bash
hostname
hostname -I
ip addr show
ip route
```

**Observation:** Interface `eth0` was UP with private IPv4 address `172.31.255.196/20`. Default gateway: `172.31.240.1`. Loopback: `127.0.0.1`.

## 3. Reachability

```bash
ping -c 4 127.0.0.1
ping -c 4 172.31.240.1
ping -c 5 google.com
```

| Target | Average RTT | Packet loss |
|---|---:|---:|
| Loopback | 0.129 ms | 0% |
| Gateway | 0.839 ms | 0% |
| google.com | 16.479 ms | 0% |

**Observation:** All probes received replies. Google resolved to `142.250.143.101` during this test.

## 4. Network path

```bash
traceroute -4 -n -w 2 google.com
sudo traceroute -4 -T -p 443 -n -w 2 google.com
```

**Observation:** Both traces reached their respective destination at hop 9. The UDP trace had a timeout at hop 4 and destination RTT around 18 ms. The TCP trace had several nonresponding hops and destination RTT around 115–116 ms. The destination IPs differed, so the timings are not a controlled comparison. Intermediate timeouts do not necessarily indicate an outage.

## 5. Listening ports

```bash
sudo ss -tulpn
sudo ss -tlpn
sudo ss -ulpn
```

**Observation:** `systemd-resolved` listened on TCP and UDP port 53 at local resolver addresses including `127.0.0.53`.

## 6. DNS resolution

```bash
dig google.com
dig +short google.com
nslookup google.com
cat /etc/resolv.conf
```

**Observation:** DNS returned `NOERROR` with six IPv4 records, including `142.250.143.101` and `142.250.143.102`. The configured WSL resolver was `10.255.255.254`. The recorded query time was 1018 ms. DNS addresses may change between queries.

## 7. HTTP/HTTPS connectivity

```bash
curl -sSI https://google.com | grep -Ei '^(HTTP/|location:|server:|content-type:)'
curl -sSIL https://google.com | grep -Ei '^(HTTP/|location:|server:|content-type:)'
curl -sSI https://www.google.com | grep -Ei '^(HTTP/|location:|server:|content-type:)'
curl -o /dev/null -s -w 'HTTP Status: %{http_code}\nDNS Time: %{time_namelookup}s\nConnect Time: %{time_connect}s\nTLS Time: %{time_appconnect}s\nTotal Time: %{time_total}s\n' https://www.google.com
```

**Observation:** `google.com` returned HTTP/2 301, redirecting to `www.google.com`, which returned HTTP/2 200. Following the redirect succeeded.

| Timing metric | Seconds |
|---|---:|
| DNS lookup | 1.138105 |
| TCP connection (cumulative) | 1.156575 |
| TLS handshake (cumulative) | 1.188044 |
| Total | 1.608507 |

DNS lookup accounted for much of this particular request's duration.

## 8. Connections snapshot

```bash
netstat -an | head -20
netstat -ant | grep -c ESTABLISHED
netstat -ant | grep -c LISTEN
ss -s
```

**Observation:** At the time of the snapshot, there were 0 established TCP connections, 3 listening TCP sockets, 5 UDP sockets and 181 total sockets. Zero established TCP connections is normal for an idle system.

## 9. Mini task – Local port probe

```bash
sudo ss -tulpn | grep ':53'
nc -zv -w 3 127.0.0.53 53
systemctl is-active systemd-resolved
dig @127.0.0.53 google.com +short
```

**Result:** TCP connection to port 53 succeeded, the service was active, and the DNS query returned six IPv4 addresses, including `142.250.134.113`.

**Interpretation:** The local DNS port was reachable and DNS resolution worked. If unreachable, I would check service status, listening addresses and firewall rules.

## 10. Reflection

- **Fastest signal:** `ping -c 4 <target>` quickly tests ICMP reachability, latency and packet loss. For a specific web service, `curl` gives a more direct application-level signal.
- **DNS failure:** Start at OSI Layer 7 (TCP/IP Application), then inspect Layer 4 port 53 connectivity and Layer 3 routing if needed.
- **HTTP 500:** Inspect OSI Layer 7 (TCP/IP Application), especially server logs, application configuration and backend dependencies.
- **Follow-up checks:** `journalctl -u systemd-resolved -n 50 --no-pager` for DNS service logs; `ip route` and `ip route get <target-ip>` for routing issues.

## 11. Conclusion

Practiced network identification, connectivity, routing, DNS resolution, HTTP redirects, socket inspection and local port probing using real Linux command outputs. Learned to distinguish network reachability from application availability.

**Practical status:** Completed.
