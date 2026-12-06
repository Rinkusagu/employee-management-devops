from sqlalchemy import func, select
from sqlalchemy.orm import Session, joinedload

from app.models.employee import Department, Employee
from app.schemas.employee import (
    DashboardStats,
    DepartmentSummary,
    EmployeeCreate,
    EmployeeOut,
    EmployeeUpdate,
)

DEFAULT_DEPARTMENTS = ["Engineering", "Human Resources", "Sales", "Finance", "Operations"]


def seed_departments(db: Session) -> None:
    existing = db.scalar(select(func.count()).select_from(Department))
    if existing and existing > 0:
        return
    for name in DEFAULT_DEPARTMENTS:
        db.add(Department(name=name))
    db.commit()


def list_departments(db: Session) -> list[Department]:
    return list(db.scalars(select(Department).order_by(Department.name)).all())


def list_employees(
    db: Session,
    *,
    search: str | None = None,
    department_id: int | None = None,
    is_active: bool | None = None,
) -> list[Employee]:
    stmt = select(Employee).options(joinedload(Employee.department)).order_by(Employee.id.desc())
    if search:
        pattern = f"%{search.lower()}%"
        stmt = stmt.where(
            func.lower(Employee.first_name).like(pattern)
            | func.lower(Employee.last_name).like(pattern)
            | func.lower(Employee.email).like(pattern)
            | func.lower(Employee.title).like(pattern)
        )
    if department_id is not None:
        stmt = stmt.where(Employee.department_id == department_id)
    if is_active is not None:
        stmt = stmt.where(Employee.is_active == is_active)
    return list(db.scalars(stmt).unique().all())


def get_employee(db: Session, employee_id: int) -> Employee | None:
    stmt = (
        select(Employee)
        .options(joinedload(Employee.department))
        .where(Employee.id == employee_id)
    )
    return db.scalars(stmt).unique().first()


def create_employee(db: Session, payload: EmployeeCreate) -> Employee:
    department = db.get(Department, payload.department_id)
    if department is None:
        raise ValueError("Department not found")
    employee = Employee(**payload.model_dump())
    db.add(employee)
    db.commit()
    db.refresh(employee)
    return get_employee(db, employee.id)  # type: ignore[return-value]


def update_employee(db: Session, employee: Employee, payload: EmployeeUpdate) -> Employee:
    data = payload.model_dump(exclude_unset=True)
    if "department_id" in data:
        department = db.get(Department, data["department_id"])
        if department is None:
            raise ValueError("Department not found")
    for key, value in data.items():
        setattr(employee, key, value)
    db.commit()
    db.refresh(employee)
    return get_employee(db, employee.id)  # type: ignore[return-value]


def delete_employee(db: Session, employee: Employee) -> None:
    db.delete(employee)
    db.commit()


def get_dashboard_stats(db: Session) -> DashboardStats:
    total = db.scalar(select(func.count()).select_from(Employee)) or 0
    active = (
        db.scalar(select(func.count()).select_from(Employee).where(Employee.is_active.is_(True)))
        or 0
    )
    inactive = total - active

    rows = db.execute(
        select(Department.id, Department.name, func.count(Employee.id))
        .outerjoin(Employee, Employee.department_id == Department.id)
        .group_by(Department.id, Department.name)
        .order_by(Department.name)
    ).all()
    summary = [
        DepartmentSummary(department_id=row[0], department_name=row[1], employee_count=row[2])
        for row in rows
    ]

    recent = list_employees(db)[:5]
    return DashboardStats(
        total_employees=total,
        active_employees=active,
        inactive_employees=inactive,
        department_summary=summary,
        recent_employees=[EmployeeOut.model_validate(emp) for emp in recent],
    )
