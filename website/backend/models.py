#models.py
from sqlalchemy import Column, Integer, String, Boolean
from database import Base


class WebHost(Base):
    __tablename__ = "web_hosts"

    id = Column(Integer, primary_key=True, index=True)
    host = Column(String(255))
    ping = Column(Boolean, default=False)
    ssl_valid = Column(Boolean, default=False)
    ssl_issuer = Column(String(255))
    ssl_valid_from = Column(String(100))
    ssl_valid_until = Column(String(100))
    open_ports = Column(String(255))
    last_checked = Column(String(100))


class WebHostHistory(Base):
    __tablename__ = "web_hosts_history"

    id = Column(Integer, primary_key=True, index=True)
    host_id = Column(Integer)
    host = Column(String(255))
    ping = Column(Boolean, default=False)
    ssl_valid = Column(Boolean, default=False)
    ssl_issuer = Column(String(255))
    ssl_valid_from = Column(String(100))
    ssl_valid_until = Column(String(100))
    open_ports = Column(String(255))
    last_checked = Column(String(100))



class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True)
    password_hash = Column(String(255))