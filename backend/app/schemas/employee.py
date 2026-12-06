from datetime import date, datetime

from pydantic import BaseModel, ConfigDict, EmailStr, Field


class DepartmentOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str


class EmployeeBase(BaseModel):
    first_name: str = Field(min_length=1, max_length=100)
    last_name: str = Field(min_length=1, max_length=100)
    email: EmailStr
    phone: str | None = Field(default=None, max_length=50)
    title: str = Field(min_length=1, max_length=150)
    department_id: int
    hire_date: date
    is_active: bool = True


class EmployeeCreate(EmployeeBase):
    pass


class EmployeeUpdate(BaseModel):
    first_name: str | None = Field(default=None, min_length=1, max_length=100)
    last_name: str | None = Field(default=None, min_length=1, max_length=100)
    email: EmailStr | None = None
    phone: str | None = Field(default=None, max_length=50)
    title: str | None = Field(default=None, min_length=1, max_length=150)
    department_id: int | None = None
    hire_date: date | None = None
    is_active: bool | None = None


class EmployeeOut(EmployeeBase):
    model_config = ConfigDict(from_attributes=True)

    id: int
    department: DepartmentOut | None = None
    created_at: datetime | None = None
    updated_at: datetime | None = None


class DepartmentSummary(BaseModel):
    department_id: int
    department_name: str
    employee_count: int


class DashboardStats(BaseModel):
    total_employees: int
    active_employees: int
    inactive_employees: int
    department_summary: list[DepartmentSummary]
    recent_employees: list[EmployeeOut]
