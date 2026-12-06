"use client";

import Link from "next/link";
import { useParams, useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import AppShell from "@/components/AppShell";
import { Employee, deleteEmployee, getEmployee } from "@/lib/api";

export default function EmployeeDetailsPage() {
  const params = useParams<{ id: string }>();
  const router = useRouter();
  const [employee, setEmployee] = useState<Employee | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    getEmployee(Number(params.id))
      .then(setEmployee)
      .catch((err: Error) => setError(err.message));
  }, [params.id]);

  async function onDelete() {
    if (!employee || !confirm("Delete this employee?")) return;
    await deleteEmployee(employee.id);
    router.push("/employees");
  }

  return (
    <AppShell>
      {error ? <p className="error">{error}</p> : null}
      {!employee ? (
        <p className="muted">Loading employee...</p>
      ) : (
        <div className="card">
          <div className="topbar">
            <div>
              <h2>
                {employee.first_name} {employee.last_name}
              </h2>
              <p className="muted">{employee.title}</p>
            </div>
            <div className="actions">
              <Link className="btn secondary" href={`/employees/${employee.id}/edit`}>
                Edit
              </Link>
              <button className="btn danger" type="button" onClick={onDelete}>
                Delete
              </button>
            </div>
          </div>
          <div className="grid" style={{ gridTemplateColumns: "1fr 1fr" }}>
            <div>
              <p className="muted">Email</p>
              <p>{employee.email}</p>
            </div>
            <div>
              <p className="muted">Phone</p>
              <p>{employee.phone || "—"}</p>
            </div>
            <div>
              <p className="muted">Department</p>
              <p>{employee.department?.name || "—"}</p>
            </div>
            <div>
              <p className="muted">Hire date</p>
              <p>{employee.hire_date}</p>
            </div>
            <div>
              <p className="muted">Status</p>
              <p>
                <span className={`badge ${employee.is_active ? "active" : "inactive"}`}>
                  {employee.is_active ? "Active" : "Inactive"}
                </span>
              </p>
            </div>
          </div>
        </div>
      )}
    </AppShell>
  );
}
