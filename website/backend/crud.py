#crud.py
from sqlalchemy.orm import Session
import models
from werkzeug.security import generate_password_hash, check_password_hash



def get_hosts(db: Session):
    return db.query(models.WebHost).all()


def update_host(db: Session, host_obj, data: dict):

    host_obj.ping = data["ping"]
    host_obj.ssl_valid = data["ssl_valid"]
    host_obj.ssl_issuer = data["ssl_issuer"]
    host_obj.ssl_valid_from = data["ssl_valid_from"]
    host_obj.ssl_valid_until = data["ssl_valid_until"]
    host_obj.ssl_days_left = data["ssl_days_left"]
    host_obj.ssl_hostname_match = data["ssl_hostname_match"]
    host_obj.http_status = data["http_status"]
    host_obj.http_latency_ms = data["http_latency_ms"]
    host_obj.http_url_checked = data["http_url_checked"]
    host_obj.http_redirect_count = data["http_redirect_count"]
    host_obj.dns_a_records = data["dns_a_records"]
    host_obj.dns_aaaa_records = data["dns_aaaa_records"]
    host_obj.dns_mx_records = data["dns_mx_records"]
    host_obj.dns_ns_records = data["dns_ns_records"]
    host_obj.dns_ttl = data["dns_ttl"]
    host_obj.dns_ip_changed = data["dns_ip_changed"]
    host_obj.open_ports = data["open_ports"]
    host_obj.open_port_services = data["open_port_services"]
    host_obj.open_port_banners = data["open_port_banners"]
    host_obj.port_diff_opened = data["port_diff_opened"]
    host_obj.port_diff_closed = data["port_diff_closed"]
    host_obj.last_checked = data["last_checked"]

    db.commit()

def save_host_history(db: Session, host_obj):
    history = models.WebHostHistory(
        host_id=host_obj.id,
        host=host_obj.host,
        owner_team=host_obj.owner_team,
        environment=host_obj.environment,
        region=host_obj.region,
        criticality=host_obj.criticality,
        ping=host_obj.ping,
        ssl_valid=host_obj.ssl_valid,
        ssl_issuer=host_obj.ssl_issuer,
        ssl_valid_from=host_obj.ssl_valid_from,
        ssl_valid_until=host_obj.ssl_valid_until,
        ssl_days_left=host_obj.ssl_days_left,
        ssl_hostname_match=host_obj.ssl_hostname_match,
        http_status=host_obj.http_status,
        http_latency_ms=host_obj.http_latency_ms,
        http_url_checked=host_obj.http_url_checked,
        http_redirect_count=host_obj.http_redirect_count,
        dns_a_records=host_obj.dns_a_records,
        dns_aaaa_records=host_obj.dns_aaaa_records,
        dns_mx_records=host_obj.dns_mx_records,
        dns_ns_records=host_obj.dns_ns_records,
        dns_ttl=host_obj.dns_ttl,
        dns_ip_changed=host_obj.dns_ip_changed,
        open_ports=host_obj.open_ports,
        open_port_services=host_obj.open_port_services,
        open_port_banners=host_obj.open_port_banners,
        port_diff_opened=host_obj.port_diff_opened,
        port_diff_closed=host_obj.port_diff_closed,
        last_checked=host_obj.last_checked
    )
    db.add(history)
    db.commit()



