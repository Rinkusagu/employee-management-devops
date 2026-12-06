"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import AppShell from "@/components/AppShell";
import { DashboardStats, getDashboard } from "@/lib/api";

export default function DashboardPage() {
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    getDashboard()
      .then(setStats)
      .catch((err: Error) => setError(err.message));
  }, []);

  return (
    <AppShell>
      {error ? <p className="error">{error}</p> : null}
      {!stats ? (
        <p className="muted">Loading dashboard...</p>
      ) : (
        <>
          <div className="grid stats" style={{ marginBottom: "1rem" }}>
            <div className="card">
              <div className="muted">Total employees</div>
              <div className="stat-value">{stats.total_employees}</div>
            </div>
            <div className="card">
              <div className="muted">Active</div>
              <div className="stat-value">{stats.active_employees}</div>
            </div>
            <div className="card">
              <div className="muted">Inactive</div>
              <div className="stat-value">{stats.inactive_employees}</div>
            </div>
          </div>

          <div className="grid" style={{ gridTemplateColumns: "1fr 1fr", gap: "1rem" }}>
            <div className="card">
              <h2>Departments</h2>
              <div className="table-wrap">
                <table>
                  <thead>
                    <tr>
                      <th>Name</th>
                      <th>Employees</th>
                    </tr>
                  </thead>
                  <tbody>
                    {stats.department_summary.map((row) => (
                      <tr key={row.department_id}>
                        <td>{row.department_name}</td>
                        <td>{row.employee_count}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
            <div className="card">
              <h2>Recent employees</h2>
              <div className="table-wrap">
                <table>
                  <thead>
                    <tr>
                      <th>Name</th>
                      <th>Title</th>
                      <th></th>
                    </tr>
                  </thead>
                  <tbody>
                    {stats.recent_employees.map((emp) => (
                      <tr key={emp.id}>
                        <td>
                          {emp.first_name} {emp.last_name}
                        </td>
                        <td>{emp.title}</td>
                        <td>
                          <Link href={`/employees/${emp.id}`}>View</Link>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        </>
      )}
    </AppShell>
  );
}
