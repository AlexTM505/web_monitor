#checker.py
import socket
import ssl
import subprocess
from datetime import datetime, timezone
from urllib import request

import dns.resolver


def parse_cert_date(date_str):
    # Mysal format: 'Mar 10 12:00:00 2026 GMT'
    try:
        dt = datetime.strptime(date_str, '%b %d %H:%M:%S %Y %Z')
        return dt.strftime('%Y-%m-%d %H:%M:%S')
    except Exception as e:
        return '0000-00-00 00:00:00'


def check_ping(host):
    try:
        result = subprocess.run(
            ["ping", "-n", "1", host],
            capture_output=True
        )
        return result.returncode == 0
    except:
        return False

def check_http(host):
    candidates = []
    if host.startswith("http://") or host.startswith("https://"):
        candidates.append(host)
    else:
        candidates.extend([
            f"https://{host}/health",
            f"https://{host}",
            f"http://{host}/health",
            f"http://{host}",
        ])

    for url in candidates:
        try:
            start = datetime.now()
            with request.urlopen(url, timeout=5) as response:
                end = datetime.now()
                latency_ms = int((end - start).total_seconds() * 1000)
                final_url = response.geturl()
                redirect_count = 1 if final_url != url else 0
                return str(response.status), latency_ms, final_url, redirect_count
        except Exception:
            continue

    return "0", 0, "", 0


def check_dns(host):
    a_records = []
    aaaa_records = []
    mx_records = []
    ns_records = []
    ttl = 0

    try:
        a_answers = dns.resolver.resolve(host, "A")
        a_records = sorted(list({answer.to_text() for answer in a_answers}))
        ttl = a_answers.rrset.ttl if a_answers.rrset else 0
    except Exception:
        a_records = []

    try:
        aaaa_answers = dns.resolver.resolve(host, "AAAA")
        aaaa_records = sorted(list({answer.to_text() for answer in aaaa_answers}))
        if not ttl and aaaa_answers.rrset:
            ttl = aaaa_answers.rrset.ttl
    except Exception:
        aaaa_records = []

    try:
        mx_answers = dns.resolver.resolve(host, "MX")
        mx_records = sorted(list({answer.exchange.to_text().rstrip(".") for answer in mx_answers}))
        if not ttl and mx_answers.rrset:
            ttl = mx_answers.rrset.ttl
    except Exception:
        mx_records = []

    try:
        ns_answers = dns.resolver.resolve(host, "NS")
        ns_records = sorted(list({answer.to_text().rstrip(".") for answer in ns_answers}))
        if not ttl and ns_answers.rrset:
            ttl = ns_answers.rrset.ttl
    except Exception:
        ns_records = []

    return ",".join(a_records), ",".join(aaaa_records), ",".join(mx_records), ",".join(ns_records), ttl


def identify_service(port):
    known = {
        21: "ftp",
        22: "ssh",
        23: "telnet",
        25: "smtp",
        53: "dns",
        69: "tftp",
        80: "http",
        110: "pop3",
        143: "imap",
        443: "https",
        445: "smb",
        1433: "mssql",
        3306: "mysql",
        3389: "rdp",
    }
    return known.get(port, "unknown")


def get_banner(host, port):
    try:
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.settimeout(1.5)
        sock.connect((host, port))

        if port in [80, 443]:
            sock.sendall(b"HEAD / HTTP/1.0\r\nHost: %b\r\n\r\n" % host.encode())
        elif port == 25:
            sock.sendall(b"EHLO monitor.local\r\n")
        elif port == 21:
            sock.sendall(b"QUIT\r\n")
        elif port == 22:
            pass
        else:
            sock.sendall(b"\r\n")

        data = sock.recv(256)
        sock.close()
        return data.decode(errors="ignore").replace("\n", " ").replace("\r", " ").strip()[:120]
    except Exception:
        return ""


def check_ports(host, ports=[80, 443, 21, 22, 23, 25, 69, 135, 139, 445, 1433, 3389]):

    open_ports = []
    services = []
    banners = []

    for port in ports:

        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.settimeout(1)

        if sock.connect_ex((host, port)) == 0:
            open_ports.append(port)
            service_name = identify_service(port)
            services.append(f"{port}:{service_name}")
            banner = get_banner(host, port)
            if banner:
                banners.append(f"{port}:{banner}")

        sock.close()

    return ",".join(map(str, open_ports)), ";".join(services), ";".join(banners)


def check_ssl(host):
    try:
        ctx = ssl.create_default_context()
        with ctx.wrap_socket(socket.socket(), server_hostname=host) as s:
            s.settimeout(5)
            s.connect((host, 443))
            cert = s.getpeercert()

            issuer = str(cert["issuer"])
            valid_from = parse_cert_date(cert["notBefore"])
            valid_until = parse_cert_date(cert["notAfter"])
            valid_until_dt = datetime.strptime(cert["notAfter"], "%b %d %H:%M:%S %Y %Z").replace(tzinfo=timezone.utc)
            days_left = (valid_until_dt - datetime.now(timezone.utc)).days
            ssl.match_hostname(cert, host)
            hostname_match = True

            return True, issuer, valid_from, valid_until, days_left, hostname_match

    except:
        return False, "", "0000-00-00 00:00:00", "0000-00-00 00:00:00", 0, False


def parse_ports(port_str):
    if not port_str:
        return set()
    return {int(x) for x in port_str.split(",") if x.strip().isdigit()}


def diff_ports(previous_ports, current_ports):
    opened = sorted(list(current_ports - previous_ports))
    closed = sorted(list(previous_ports - current_ports))
    return ",".join(map(str, opened)), ",".join(map(str, closed))


def check_host(host, previous_open_ports="", previous_dns_a=""):

    ping = check_ping(host)

    ssl_valid, issuer, valid_from, valid_until, ssl_days_left, ssl_hostname_match = check_ssl(host)

    http_status, http_latency_ms, http_url_checked, http_redirect_count = check_http(host)
    dns_a_records, dns_aaaa_records, dns_mx_records, dns_ns_records, dns_ttl = check_dns(host)
    dns_ip_changed = bool(previous_dns_a and previous_dns_a != dns_a_records)

    ports, open_port_services, open_port_banners = check_ports(host)
    opened_ports, closed_ports = diff_ports(parse_ports(previous_open_ports), parse_ports(ports))

    return {
        "ping": ping,
        "ssl_valid": ssl_valid,
        "ssl_issuer": issuer,
        "ssl_valid_from": valid_from,
        "ssl_valid_until": valid_until,
        "ssl_days_left": ssl_days_left,
        "ssl_hostname_match": ssl_hostname_match,
        "http_status": http_status,
        "http_latency_ms": http_latency_ms,
        "http_url_checked": http_url_checked,
        "http_redirect_count": http_redirect_count,
        "dns_a_records": dns_a_records,
        "dns_aaaa_records": dns_aaaa_records,
        "dns_mx_records": dns_mx_records,
        "dns_ns_records": dns_ns_records,
        "dns_ttl": dns_ttl,
        "dns_ip_changed": dns_ip_changed,
        "open_ports": ports,
        "open_port_services": open_port_services,
        "open_port_banners": open_port_banners,
        "port_diff_opened": opened_ports,
        "port_diff_closed": closed_ports,
        "last_checked": datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    }
