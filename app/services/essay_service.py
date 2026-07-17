"""Essay 服务层"""
from typing import Optional

from app.models.essay import Essay
from app.repositories.essay_repo import EssayRepository


class EssayService:
    def __init__(self, repo: EssayRepository):
        self.repo = repo

    async def get(self, item_id: int) -> Optional[Essay]:
        return await self.repo.get(item_id)

    async def list(self, limit: int = 20, offset: int = 0) -> list[Essay]:
        return await self.repo.list(limit=limit, offset=offset)

    async def create(self, data: dict) -> Essay]:
        return await self.repo.create(data)
