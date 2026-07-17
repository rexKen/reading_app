"""Essay 仓储"""
from typing import Optional

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.essay import Essay


class EssayRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def get(self, item_id: int) -> Optional[Essay]:
        result = await self.session.execute(
            select(Essay).where(Essay.id == item_id)
        )
        return result.scalar_one_or_none()

    async def list(self, limit: int = 20, offset: int = 0) -> list[Essay]:
        result = await self.session.execute(
            select(Essay).order_by(Essay.id.desc()).offset(offset).limit(limit)
        )
        return list(result.scalars().all())

    async def create(self, data: dict) -> Essay:
        item = Essay(**data)
        self.session.add(item)
        await self.session.flush()
        await self.session.refresh(item)
        return item
