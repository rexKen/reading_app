"""Essay Pydantic schemas"""
from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class EssayOut(BaseModel):
    id: int
    title: str
    content: str
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class EssayCreate(BaseModel):
    title: str
    content: str
