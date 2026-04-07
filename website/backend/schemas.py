#schemas.py
from pydantic import BaseModel

class HostBase(BaseModel):
    host: str


class HostResponse(BaseModel):
    id: int
    host: str
    ping: bool
    ssl_valid: bool
    ssl_issuer: str
    ssl_valid_from: str
    ssl_valid_until: str
    open_ports: str
    last_checked: str

    class Config:
        orm_mode = True