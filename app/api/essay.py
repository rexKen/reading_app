"""Essay 路由"""
from typing import List

from fastapi import APIRouter, Depends

from app.dependencies import get_essay_service
from app.schemas.essay import EssayCreate, EssayOut
from app.services.essay_service import EssayService

router = APIRouter(prefix="/essays", tags=["Essay"])


@router.get("", response_model=List[EssayOut])
async def list_items(
    limit: int = 20,
    offset: int = 0,
    svc: EssayService = Depends(get_essay_service),
):
    return await svc.list(limit=limit, offset=offset)


@router.get("/{item_id}", response_model=EssayOut)
async def get_item(
    item_id: int,
    svc: EssayService = Depends(get_essay_service),
):
    return await svc.get(item_id)


@router.post("", response_model=EssayOut)
async def create_item(
    body: EssayCreate,
    svc: EssayService = Depends(get_essay_service),
):
    return await svc.create(body.model_dump())
