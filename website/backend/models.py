#models.py
from sqlalchemy import Column, Integer, String, Boolean
from database import Base


class WebHost(Base):
    __tablename__ = "web_hosts"

    id = Column(Integer, primary_key=True, index=True)
    host = Column(String(255))
    owner_team = Column(String(255))
    environment = Column(String(50))
    region = Column(String(100))
    criticality = Column(String(20))
    ping = Column(Boolean, default=False)
    ssl_valid = Column(Boolean, default=False)
    ssl_issuer = Column(String(255))
    ssl_valid_from = Column(String(100))
    ssl_valid_until = Column(String(100))
    open_ports = Column(String(255))
    open_port_services = Column(String(1000))
    open_port_banners = Column(String(2000))
    port_diff_opened = Column(String(255))
    port_diff_closed = Column(String(255))
    http_status = Column(String(20))
    http_latency_ms = Column(Integer, default=0)
    http_url_checked = Column(String(512))
    http_redirect_count = Column(Integer, default=0)
    dns_a_records = Column(String(1000))
    dns_aaaa_records = Column(String(1000))
    dns_mx_records = Column(String(1000))
    dns_ns_records = Column(String(1000))
    dns_ttl = Column(Integer, default=0)
    dns_ip_changed = Column(Boolean, default=False)
    ssl_days_left = Column(Integer, default=0)
    ssl_hostname_match = Column(Boolean, default=False)
    last_checked = Column(String(100))


class WebHostHistory(Base):
    __tablename__ = "web_hosts_history"

    id = Column(Integer, primary_key=True, index=True)
    host_id = Column(Integer)
    host = Column(String(255))
    owner_team = Column(String(255))
    environment = Column(String(50))
    region = Column(String(100))
    criticality = Column(String(20))
    ping = Column(Boolean, default=False)
    ssl_valid = Column(Boolean, default=False)
    ssl_issuer = Column(String(255))
    ssl_valid_from = Column(String(100))
    ssl_valid_until = Column(String(100))
    open_ports = Column(String(255))
    open_port_services = Column(String(1000))
    open_port_banners = Column(String(2000))
    port_diff_opened = Column(String(255))
    port_diff_closed = Column(String(255))
    http_status = Column(String(20))
    http_latency_ms = Column(Integer, default=0)
    http_url_checked = Column(String(512))
    http_redirect_count = Column(Integer, default=0)
    dns_a_records = Column(String(1000))
    dns_aaaa_records = Column(String(1000))
    dns_mx_records = Column(String(1000))
    dns_ns_records = Column(String(1000))
    dns_ttl = Column(Integer, default=0)
    dns_ip_changed = Column(Boolean, default=False)
    ssl_days_left = Column(Integer, default=0)
    ssl_hostname_match = Column(Boolean, default=False)
    last_checked = Column(String(100))



class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True)
    password_hash = Column(String(255))
