import os

os.environ["SECRET_KEY"] = "test-secret-key-at-least-32-characters"
os.environ["DATABASE_URL"] = "sqlite://"

from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.database import Base, get_db
from app.main import app
from app.models.user import User


def test_registration_and_login():
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    Base.metadata.create_all(engine)
    Session = sessionmaker(bind=engine)
    def override_db():
        with Session() as db:
            yield db
    app.dependency_overrides[get_db] = override_db
    try:
        with TestClient(app) as client:
            data = {"email": "Person@example.com", "password": "password123"}
            response = client.post("/api/v1/auth/register", json=data)
            assert response.status_code == 201
            assert response.json()["email"] == "person@example.com"
            assert "password_hash" not in response.json()
            assert client.post("/api/v1/auth/register", json=data).status_code == 409
            assert client.post("/api/v1/auth/login", json={**data, "password": "wrongpass"}).status_code == 401
            result = client.post("/api/v1/auth/login", json=data)
            assert result.status_code == 200 and result.json()["access_token"]
            with Session() as db:
                assert db.query(User).one().password_hash != data["password"]
    finally:
        app.dependency_overrides.clear()
        engine.dispose()
