"use client";

import { FormEvent, useEffect, useState } from "react";
import { Department, EmployeePayload, listDepartments } from "@/lib/api";

type Props = {
  initial?: Partial<EmployeePayload>;
  submitLabel: string;
  onSubmit: (payload: EmployeePayload) => Promise<void>;
};

export default function EmployeeForm({ initial, submitLabel, onSubmit }: Props) {
  const [departments, setDepartments] = useState<Department[]>([]);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const [form, setForm] = useState<EmployeePayload>({
    first_name: initial?.first_name || "",
    last_name: initial?.last_name || "",
    email: initial?.email || "",
    phone: initial?.phone || "",
    title: initial?.title || "",
    department_id: initial?.department_id || 0,
    hire_date: initial?.hire_date || new Date().toISOString().slice(0, 10),
    is_active: initial?.is_active ?? true,
  });

  useEffect(() => {
    listDepartments()
      .then((items) => {
        setDepartments(items);
        setForm((prev) => ({
          ...prev,
          department_id: prev.department_id || items[0]?.id || 0,
        }));
      })
      .catch((err: Error) => setError(err.message));
  }, []);

  async function handleSubmit(event: FormEvent) {
    event.preventDefault();
    setLoading(true);
    setError("");
    try {
      await onSubmit(form);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Save failed");
    } finally {
      setLoading(false);
    }
  }

  return (
    <form className="form card" onSubmit={handleSubmit}>
      <div className="form-row two">
        <div className="form-row">
          <label htmlFor="first_name">First name</label>
          <input
            id="first_name"
            required
            value={form.first_name}
            onChange={(e) => setForm({ ...form, first_name: e.target.value })}
          />
        </div>
        <div className="form-row">
          <label htmlFor="last_name">Last name</label>
          <input
            id="last_name"
            required
            value={form.last_name}
            onChange={(e) => setForm({ ...form, last_name: e.target.value })}
          />
        </div>
      </div>
      <div className="form-row two">
        <div className="form-row">
          <label htmlFor="email">Email</label>
          <input
            id="email"
            type="email"
            required
            value={form.email}
            onChange={(e) => setForm({ ...form, email: e.target.value })}
          />
        </div>
        <div className="form-row">
          <label htmlFor="phone">Phone</label>
          <input
            id="phone"
            value={form.phone || ""}
            onChange={(e) => setForm({ ...form, phone: e.target.value })}
          />
        </div>
      </div>
      <div className="form-row two">
        <div className="form-row">
          <label htmlFor="title">Title</label>
          <input
            id="title"
            required
            value={form.title}
            onChange={(e) => setForm({ ...form, title: e.target.value })}
          />
        </div>
        <div className="form-row">
          <label htmlFor="department_id">Department</label>
          <select
            id="department_id"
            required
            value={form.department_id}
            onChange={(e) => setForm({ ...form, department_id: Number(e.target.value) })}
          >
            {departments.map((dept) => (
              <option key={dept.id} value={dept.id}>
                {dept.name}
              </option>
            ))}
          </select>
        </div>
      </div>
      <div className="form-row two">
        <div className="form-row">
          <label htmlFor="hire_date">Hire date</label>
          <input
            id="hire_date"
            type="date"
            required
            value={form.hire_date}
            onChange={(e) => setForm({ ...form, hire_date: e.target.value })}
          />
        </div>
        <div className="form-row">
          <label htmlFor="is_active">Status</label>
          <select
            id="is_active"
            value={form.is_active ? "true" : "false"}
            onChange={(e) => setForm({ ...form, is_active: e.target.value === "true" })}
          >
            <option value="true">Active</option>
            <option value="false">Inactive</option>
          </select>
        </div>
      </div>
      {error ? <p className="error">{error}</p> : null}
      <button className="btn" disabled={loading} type="submit">
        {loading ? "Saving..." : submitLabel}
      </button>
    </form>
  );
}
