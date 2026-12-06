from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas.employee import DepartmentOut
from app.services import employee as employee_service
from app.services.auth import get_current_admin

router = APIRouter()


@router.get("", response_model=list[DepartmentOut])
def list_departments(
    db: Session = Depends(get_db),
    _: str = Depends(get_current_admin),
) -> list[DepartmentOut]:
    departments = employee_service.list_departments(db)
    return [DepartmentOut.model_validate(dept) for dept in departments]
