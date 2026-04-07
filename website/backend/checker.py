#checker.py
import socket
import ssl
import subprocess
from datetime import datetime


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
        


def check_ports(host, ports=[80, 443, 21, 22, 23, 25, 69, 135, 139, 445, 1433, 3389]):

    open_ports = []

    for port in ports:

        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.settimeout(1)

        if sock.connect_ex((host, port)) == 0:
            open_ports.append(port)

        sock.close()

    return ",".join(map(str, open_ports))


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

            return True, issuer, valid_from, valid_until

    except:
        return False, "", "0000-00-00 00:00:00", "0000-00-00 00:00:00"

def check_host(host):

    ping = check_ping(host)

    ssl_valid, issuer, valid_from, valid_until = check_ssl(host)

    ports = check_ports(host)

    return {
        "ping": ping,
        "ssl_valid": ssl_valid,
        "ssl_issuer": issuer,
        "ssl_valid_from": valid_from,
        "ssl_valid_until": valid_until,
        "open_ports": ports,
        "last_checked": datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    }