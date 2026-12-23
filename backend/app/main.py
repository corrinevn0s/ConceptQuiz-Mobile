from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.v1.auth import router
from app.core.database import Base, engine
from app.models.user import User  # Registers the user table in metadata.


@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    yield


app = FastAPI(title="Concept Quiz API", lifespan=lifespan)
app.include_router(router, prefix="/api/v1")
