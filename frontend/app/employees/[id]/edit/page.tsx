"use client";

import { useParams, useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import AppShell from "@/components/AppShell";
import EmployeeForm from "@/components/EmployeeForm";
import { Employee, getEmployee, updateEmployee } from "@/lib/api";

export default function EditEmployeePage() {
  const params = useParams<{ id: string }>();
  const router = useRouter();
  const [employee, setEmployee] = useState<Employee | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    getEmployee(Number(params.id))
      .then(setEmployee)
      .catch((err: Error) => setError(err.message));
  }, [params.id]);

  return (
    <AppShell>
      <h2 style={{ marginBottom: "1rem" }}>Edit employee</h2>
      {error ? <p className="error">{error}</p> : null}
      {!employee ? (
        <p className="muted">Loading...</p>
      ) : (
        <EmployeeForm
          submitLabel="Save changes"
          initial={{
            first_name: employee.first_name,
            last_name: employee.last_name,
            email: employee.email,
            phone: employee.phone || "",
            title: employee.title,
            department_id: employee.department_id,
            hire_date: employee.hire_date,
            is_active: employee.is_active,
          }}
          onSubmit={async (payload) => {
            await updateEmployee(employee.id, payload);
            router.push(`/employees/${employee.id}`);
          }}
        />
      )}
    </AppShell>
  );
}
