# Day 15 – Networking Concepts: DNS, IP, Subnets & Ports

**Challenge:** 90 Days of DevOps 2026 | **Date:** 15 December 2026  
**Environment:** Ubuntu 24.04 (WSL2)

## Task 1 – DNS

DNS translates domain names into IP addresses. When I enter `google.com`, the browser or operating system checks its cache and requests resolution if necessary. A recursive resolver can consult root, TLD and authoritative DNS servers when records are not cached. The browser then connects to the returned address to access the website.

| Record | Purpose |
|---|---|
| A | Maps a name to an IPv4 address |
| AAAA | Maps a name to an IPv6 address |
| CNAME | Creates an alias for another domain name |
| MX | Identifies mail servers and their priorities |
| NS | Identifies authoritative name servers |

### Practical DNS checks

```bash
dig google.com
dig google.com +short
dig google.com A +noall +answer
dig google.com AAAA +noall +answer
dig google.com MX +noall +answer
dig google.com NS +noall +answer
dig www.github.com CNAME +noall +answer
```

Observed A-record output:

```text
google.com. 182 IN A 142.250.146.113
google.com. 182 IN A 142.250.146.138
google.com. 182 IN A 142.250.146.101
google.com. 182 IN A 142.250.146.102
google.com. 182 IN A 142.250.146.139
google.com. 182 IN A 142.250.146.100
```

The initial query showed a TTL of 240 seconds on the visible A record, a query time of 11 ms and DNS resolver `10.255.255.254#53` over UDP. The later A-record query showed 182 seconds. TTL is the remaining time a cached record can normally be reused.

Other observed records:

| Type | Example result | TTL (seconds) |
|---|---|---:|
| AAAA | 2404:6800:4000:1025::66 | 201 |
| MX | 10 smtp.google.com. | 300 |
| NS | ns1.google.com. (also ns2, ns3, ns4) | 54460 |
| CNAME | www.github.com. → github.com. | 3335 |

## Task 2 – IP Addressing

IPv4 is a 32-bit address represented by four decimal octets, each ranging from 0 to 255, such as `192.168.1.10`. Public IP addresses can be globally routed on the Internet (subject to routing and security rules), while private addresses are intended for internal networks and are not globally routed. Examples: `8.8.8.8` (public), `192.168.1.10` (private).

| Private CIDR | Address range |
|---|---|
| 10.0.0.0/8 | 10.0.0.0 – 10.255.255.255 |
| 172.16.0.0/12 | 172.16.0.0 – 172.31.255.255 |
| 192.168.0.0/16 | 192.168.0.0 – 192.168.255.255 |

```bash
ip addr show
ip -4 addr show
ip -br addr
hostname -I
ip route
ip route get 8.8.8.8
```

Observed results:

| Address | Classification |
|---|---|
| 172.31.255.196/20 | Private IPv4 on eth0 |
| 10.255.255.254/32 | Private IPv4 on lo, used as DNS resolver |
| 127.0.0.1/8 | Loopback (not RFC 1918 private space) |
| 172.31.240.1 | Private default gateway |

```text
default via 172.31.240.1 dev eth0 proto kernel onlink
172.31.240.0/20 dev eth0 proto kernel scope link src 172.31.255.196
```

## Task 3 – CIDR and Subnetting

In `192.168.1.0/24`, the first 24 bits identify the network and the remaining 8 bits identify host addresses. Subnetting divides networks into smaller segments to improve address allocation, isolation, routing and broadcast management.

Total IPv4 addresses = 2^(32 − prefix). For conventional subnets such as these, usable hosts = total addresses − 2 (network and broadcast addresses).

| CIDR | Subnet mask | Total IPs | Usable hosts |
|---|---|---:|---:|
| /24 | 255.255.255.0 | 256 | 254 |
| /16 | 255.255.0.0 | 65536 | 65534 |
| /28 | 255.255.255.240 | 16 | 14 |
| /20 | 255.255.240.0 | 4096 | 4094 |

```bash
ipcalc 172.31.255.196/20
ipcalc 192.168.1.0/24
ipcalc 172.16.0.0/16
ipcalc 192.168.1.0/28
```

| Network | First host | Last host | Broadcast |
|---|---|---|---|
| 192.168.1.0/24 | 192.168.1.1 | 192.168.1.254 | 192.168.1.255 |
| 172.16.0.0/16 | 172.16.0.1 | 172.16.255.254 | 172.16.255.255 |
| 192.168.1.0/28 | 192.168.1.1 | 192.168.1.14 | 192.168.1.15 |
| 172.31.240.0/20 | 172.31.240.1 | 172.31.255.254 | 172.31.255.255 |

## Task 4 – Ports and Services

A port is a transport-layer number used to distinguish network endpoints and services on a host.

| Port | Common service |
|---:|---|
| 22 | SSH |
| 80 | HTTP |
| 443 | HTTPS |
| 53 | DNS (TCP/UDP) |
| 3306 | MySQL |
| 6379 | Redis |
| 27017 | MongoDB |

```bash
sudo ss -tulpn
sudo ss -tlpn
sudo ss -ulpn
systemctl is-active systemd-resolved
```

Selected observed socket output (columns condensed):

```text
udp UNCONN 127.0.0.54:53   systemd-resolve pid=108
udp UNCONN 127.0.0.53%lo:53 systemd-resolve pid=108
udp UNCONN 10.255.255.254:53
udp UNCONN 127.0.0.1:323
udp UNCONN [::1]:323
tcp LISTEN 10.255.255.254:53
tcp LISTEN 127.0.0.54:53   systemd-resolve pid=108
tcp LISTEN 127.0.0.53%lo:53 systemd-resolve pid=108
```

The DNS service was active. UDP port 323 was present, but its owning process was not identified and `systemctl is-active chrony` returned inactive.

### Temporary HTTP server verification

```bash
mkdir -p web-test
echo "Day 15 - Networking Port Test" > web-test/index.html
python3 -m http.server 8080 --bind 127.0.0.1 --directory web-test > web-server.log 2>&1 &
sleep 2
sudo ss -tulpn | grep -E ':(53|8080)[[:space:]]'
curl -I http://127.0.0.1:8080
curl http://127.0.0.1:8080
nc -zv 127.0.0.1 8080
```

Observed results (selected lines):

```text
tcp LISTEN 0 5 127.0.0.1:8080 0.0.0.0:* users:(("python3",pid=930,fd=3))
HTTP/1.0 200 OK
Server: SimpleHTTP/0.6 Python/3.12.3
Day 15 - Networking Port Test
Connection to 127.0.0.1 8080 port [tcp/http-alt] succeeded!
```

Two verified services: DNS on TCP/UDP 53 (`systemd-resolved`) and HTTP on TCP 8080 (`python3`). The HTTP server was bound to loopback for local testing.

Cleanup in the same shell:

```bash
kill %1
sleep 1
sudo ss -tlpn | grep ':8080' || echo "Port 8080 successfully closed"
```

The Python job terminated and the terminal reported `Port 8080 successfully closed`.

## Task 5 – Putting It Together

**What happens when I run `curl http://myapp.com:8080`?**

DNS resolves the hostname into an IP address. IP routing directs traffic to the destination, TCP establishes a connection to port 8080, and HTTP carries the request and response.

**What if an application cannot reach `10.0.1.50:3306`?**

I would first check routing and TCP connectivity from the application host using `ip route get 10.0.1.50` and `nc -zv -w 3 10.0.1.50 3306`. If unsuccessful, I would check the database service, listening address, firewall and applicable cloud security groups. These are hypothetical incident checks, not executed tests.

## Key Learnings

- DNS record types and TTL help explain name resolution and caching behavior.
- CIDR determines network size, host capacity and subnet boundaries.
- Combining `ss`, `curl` and `nc` helps distinguish listening services, TCP connectivity and application responses.

## Screenshots

Expected filenames (adjust if saved differently):

- `dns-records.png`
- `ip-addressing.png`
- `cidr-subnetting.png`
- `ports-and-services.png`
- `http-port-verification.png`

**Status:** Practical and conceptual tasks completed; GitHub submission pending.
