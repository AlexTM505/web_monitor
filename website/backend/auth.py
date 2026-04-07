# auth.py
from fastapi import FastAPI, HTTPException, Depends
from pydantic import BaseModel
from sqlalchemy.orm import Session
from database import SessionLocal
import models
from werkzeug.security import generate_password_hash, check_password_hash

app = FastAPI()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

class UserBase(BaseModel):
    username: str
    password: str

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