# #main.py
# from fastapi import FastAPI, Depends
# from sqlalchemy.orm import Session
# from database import SessionLocal
# import crud
# import models
# from scheduler import scheduler


# from fastapi import HTTPException
# from pydantic import BaseModel
# from werkzeug.security import generate_password_hash, check_password_hash
# from fastapi.middleware.cors import CORSMiddleware



# app = FastAPI() 



# app.add_middleware(
#     CORSMiddleware,
#     allow_origins=["*"],  # ähli originsi rugsat berýär, synag üçin
#     allow_credentials=True,
#     allow_methods=["*"],
#     allow_headers=["*"],
# )

# class UserBase(BaseModel):
#     username: str
#     password: str



# def get_db():

#     db = SessionLocal()

#     try:
#         yield db
#     finally:
#         db.close()

# @app.post("/register")
# def register(user: UserBase, db: Session = Depends(get_db)):
#     if db.query(models.User).filter(models.User.username == user.username).first():
#         raise HTTPException(status_code=400, detail="Username bardyr")
#     hashed_pw = generate_password_hash(user.password)
#     db.add(models.User(username=user.username, password_hash=hashed_pw))
#     db.commit()
#     return {"status": "user created", "username": user.username}

# @app.post("/login")
# def login(user: UserBase, db: Session = Depends(get_db)):
#     db_user = db.query(models.User).filter(models.User.username == user.username).first()
#     if not db_user:
#         raise HTTPException(status_code=400, detail="Username tapylmady")
#     if check_password_hash(db_user.password_hash, user.password):
#         return {"status": "login successful", "username": user.username}
#     raise HTTPException(status_code=400, detail="Password nädogry")


# @app.on_event("startup")
# def start_scheduler():
#     scheduler.start()


# @app.get("/hosts")
# def get_hosts(db: Session = Depends(get_db)):

#     return crud.get_hosts(db)




# #main.py
from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy.orm import Session
from database import SessionLocal
import crud
import models
from scheduler import start_scheduler, stop_scheduler, check_all_hosts
from pydantic import BaseModel
from werkzeug.security import generate_password_hash, check_password_hash
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

# =========================
# CORS middleware
# =========================
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# =========================
# Pydantic schemas
# =========================
class UserBase(BaseModel):
    username: str
    password: str

class HostCreate(BaseModel):
    host: str
    owner_team: str | None = None
    environment: str | None = None
    region: str | None = None
    criticality: str | None = None


class HostMetadataUpdate(BaseModel):
    owner_team: str | None = None
    environment: str | None = None
    region: str | None = None
    criticality: str | None = None

# =========================
# Database session helper
# =========================
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# =========================
# User endpoints
# =========================
@app.post("/register")
def register(user: UserBase, db: Session = Depends(get_db)):
    if db.query(models.User).filter(models.User.username == user.username).first():
        raise HTTPException(status_code=400, detail="Username bardyr")
    hashed_pw = generate_password_hash(user.password)
    db.add(models.User(username=user.username, password_hash=hashed_pw))
    db.commit()
    return {"status": "user created", "username": user.username}

@app.post("/login")
def login(user: UserBase, db: Session = Depends(get_db)):
    db_user = db.query(models.User).filter(models.User.username == user.username).first()
    if not db_user:
        raise HTTPException(status_code=400, detail="Username tapylmady")
    if check_password_hash(db_user.password_hash, user.password):
        return {"status": "login successful", "username": user.username}
    raise HTTPException(status_code=400, detail="Password nädogry")

# =========================
# Host endpoints
# =========================
@app.post("/hosts")
def add_host(host_data: HostCreate):
    db = SessionLocal()
    try:
        existing = db.query(models.WebHost).filter(models.WebHost.host == host_data.host).first()
        if existing:
            raise HTTPException(status_code=400, detail="Host already exists")
        new_host = models.WebHost(
            host=host_data.host,
            owner_team=host_data.owner_team,
            environment=host_data.environment,
            region=host_data.region,
            criticality=host_data.criticality
        )
        db.add(new_host)
        db.commit()
        db.refresh(new_host)
        return {
            "message": "Host added",
            "host": host_data.host,
            "owner_team": host_data.owner_team,
            "environment": host_data.environment,
            "region": host_data.region,
            "criticality": host_data.criticality
        }
    finally:
        db.close()

@app.delete("/hosts/{host_id}")
def delete_host(host_id: int):
    db = SessionLocal()
    try:
        host = db.query(models.WebHost).filter(models.WebHost.id == host_id).first()
        if not host:
            raise HTTPException(status_code=404, detail="Host not found")
        db.delete(host)
        db.commit()
        return {"message": "Host deleted"}
    finally:
        db.close()


@app.put("/hosts/{host_id}/metadata")
def update_host_metadata(host_id: int, metadata: HostMetadataUpdate):
    db = SessionLocal()
    try:
        host = db.query(models.WebHost).filter(models.WebHost.id == host_id).first()
        if not host:
            raise HTTPException(status_code=404, detail="Host not found")

        host.owner_team = metadata.owner_team
        host.environment = metadata.environment
        host.region = metadata.region
        host.criticality = metadata.criticality
        db.commit()

        return {
            "message": "Host metadata updated",
            "host_id": host_id,
            "owner_team": host.owner_team,
            "environment": host.environment,
            "region": host.region,
            "criticality": host.criticality
        }
    finally:
        db.close()

@app.get("/hosts")
def get_hosts():
    db = SessionLocal()
    try:
        return crud.get_hosts(db)
    finally:
        db.close()

# =========================
# Manual host check
# =========================
@app.post("/hosts/check")
def manual_check():
    check_all_hosts()
    return {"status": "Manual host check started"}

# =========================
# Scheduler endpoints
# =========================
@app.post("/scheduler/start")
def start_scheduler_endpoint():
    start_scheduler()
    return {"status": "Scheduler started"}

@app.post("/scheduler/stop")
def stop_scheduler_endpoint():
    stop_scheduler()
    return {"status": "Scheduler stopped"}


# =========================
# Get host history
# =========================
@app.get("/hosts/history")
def get_hosts_history(db: Session = Depends(get_db)):
    return db.query(models.WebHostHistory).order_by(models.WebHostHistory.last_checked.desc()).all()
