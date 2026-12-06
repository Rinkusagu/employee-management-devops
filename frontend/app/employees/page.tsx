"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import AppShell from "@/components/AppShell";
import {
  Department,
  Employee,
  deleteEmployee,
  listDepartments,
  listEmployees,
} from "@/lib/api";

export default function EmployeesPage() {
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [departments, setDepartments] = useState<Department[]>([]);
  const [search, setSearch] = useState("");
  const [departmentId, setDepartmentId] = useState("");
  const [status, setStatus] = useState("");
  const [error, setError] = useState("");

  async function load() {
    try {
      const data = await listEmployees({
        search: search || undefined,
        department_id: departmentId ? Number(departmentId) : undefined,
        is_active: status === "" ? undefined : status === "active",
      });
      setEmployees(data);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load employees");
    }
  }

  useEffect(() => {
    listDepartments().then(setDepartments).catch(() => undefined);
    load().catch(() => undefined);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  async function onDelete(id: number) {
    if (!confirm("Delete this employee?")) return;
    try {
      await deleteEmployee(id);
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Delete failed");
    }
  }

  return (
    <AppShell>
      <div className="filters">
        <input
          placeholder="Search name, email, title"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />
        <select value={departmentId} onChange={(e) => setDepartmentId(e.target.value)}>
          <option value="">All departments</option>
          {departments.map((dept) => (
            <option key={dept.id} value={dept.id}>
              {dept.name}
            </option>
          ))}
        </select>
        <select value={status} onChange={(e) => setStatus(e.target.value)}>
          <option value="">All statuses</option>
          <option value="active">Active</option>
          <option value="inactive">Inactive</option>
        </select>
        <button className="btn" type="button" onClick={load}>
          Apply filters
        </button>
        <Link className="btn secondary" href="/employees/new">
          Add employee
        </Link>
      </div>

      {error ? <p className="error">{error}</p> : null}

      <div className="card table-wrap">
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Email</th>
              <th>Title</th>
              <th>Department</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {employees.map((emp) => (
              <tr key={emp.id}>
                <td>
                  {emp.first_name} {emp.last_name}
                </td>
                <td>{emp.email}</td>
                <td>{emp.title}</td>
                <td>{emp.department?.name || "—"}</td>
                <td>
                  <span className={`badge ${emp.is_active ? "active" : "inactive"}`}>
                    {emp.is_active ? "Active" : "Inactive"}
                  </span>
                </td>
                <td>
                  <div className="actions">
                    <Link className="btn secondary" href={`/employees/${emp.id}`}>
                      View
                    </Link>
                    <Link className="btn secondary" href={`/employees/${emp.id}/edit`}>
                      Edit
                    </Link>
                    <button className="btn danger" type="button" onClick={() => onDelete(emp.id)}>
                      Delete
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {employees.length === 0 ? <p className="muted">No employees found.</p> : null}
      </div>
    </AppShell>
  );
}
