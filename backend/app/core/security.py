import os
from datetime import datetime, timedelta, timezone

import jwt
from pwdlib import PasswordHash

password_hasher = PasswordHash.recommended()


def create_access_token(user_id: int) -> str:
    secret = os.environ.get("SECRET_KEY", "")
    if len(secret) < 32:
        raise RuntimeError("Set SECRET_KEY to a random value of at least 32 characters")
    expires = datetime.now(timezone.utc) + timedelta(minutes=int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60")))
    return jwt.encode({"sub": str(user_id), "exp": expires}, secret, algorithm="HS256")
