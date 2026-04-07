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
    host_obj.open_ports = data["open_ports"]
    host_obj.last_checked = data["last_checked"]

    db.commit()

def save_host_history(db: Session, host_obj):
    history = models.WebHostHistory(
        host_id=host_obj.id,
        host=host_obj.host,
        ping=host_obj.ping,
        ssl_valid=host_obj.ssl_valid,
        ssl_issuer=host_obj.ssl_issuer,
        ssl_valid_from=host_obj.ssl_valid_from,
        ssl_valid_until=host_obj.ssl_valid_until,
        open_ports=host_obj.open_ports,
        last_checked=host_obj.last_checked
    )
    db.add(history)
    db.commit()





