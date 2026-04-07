# scheduler.py

from apscheduler.schedulers.background import BackgroundScheduler
from database import SessionLocal
import models
import crud
import checker

scheduler = BackgroundScheduler()

job = None


def check_all_hosts():

    print("Scheduler işläp başlady")

    db = SessionLocal()

    hosts = db.query(models.WebHost).all()

    for host in hosts:

        print(f"Barlaýar: {host.host}")

        result = checker.check_host(
            host.host,
            previous_open_ports=host.open_ports,
            previous_dns_a=host.dns_a_records
        )

        crud.update_host(db, host, result)

        crud.save_host_history(db, host)

        print(f"Täzelendi: {host.host}")

    db.close()

    print("Scheduler işini gutardy")


def start_scheduler():

    global job

    if not scheduler.running:
        scheduler.start()

    if not job:

        job = scheduler.add_job(
            check_all_hosts,
            "interval",
            minutes=3
        )
        

        print("Scheduler started")


def stop_scheduler():

    global job

    if job:
        scheduler.remove_job(job.id)
        job = None
        print("Scheduler stopped")
# scheduler.add_job(
#     check_all_hosts,
#     "interval",
#     minutes=5
# )
