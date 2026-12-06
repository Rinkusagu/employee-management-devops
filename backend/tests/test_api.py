from datetime import date


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "ok"


def test_login_and_employee_crud(client, auth_headers):
    departments = client.get("/api/departments", headers=auth_headers)
    assert departments.status_code == 200
    dept_id = departments.json()[0]["id"]

    create_payload = {
        "first_name": "Ada",
        "last_name": "Lovelace",
        "email": "ada@example.com",
        "phone": "555-0100",
        "title": "Engineer",
        "department_id": dept_id,
        "hire_date": date.today().isoformat(),
        "is_active": True,
    }
    created = client.post("/api/employees", json=create_payload, headers=auth_headers)
    assert created.status_code == 201
    employee_id = created.json()["id"]

    listed = client.get("/api/employees", headers=auth_headers)
    assert listed.status_code == 200
    assert any(emp["id"] == employee_id for emp in listed.json())

    detail = client.get(f"/api/employees/{employee_id}", headers=auth_headers)
    assert detail.status_code == 200
    assert detail.json()["email"] == "ada@example.com"

    updated = client.put(
        f"/api/employees/{employee_id}",
        json={"title": "Senior Engineer", "is_active": False},
        headers=auth_headers,
    )
    assert updated.status_code == 200
    assert updated.json()["title"] == "Senior Engineer"
    assert updated.json()["is_active"] is False

    dashboard = client.get("/api/employees/dashboard", headers=auth_headers)
    assert dashboard.status_code == 200
    stats = dashboard.json()
    assert stats["total_employees"] >= 1

    deleted = client.delete(f"/api/employees/{employee_id}", headers=auth_headers)
    assert deleted.status_code == 204


def test_login_failure(client):
    response = client.post("/api/auth/login", json={"username": "admin", "password": "wrong"})
    assert response.status_code == 401
