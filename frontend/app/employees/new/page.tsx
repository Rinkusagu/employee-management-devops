"use client";

import { useRouter } from "next/navigation";
import AppShell from "@/components/AppShell";
import EmployeeForm from "@/components/EmployeeForm";
import { createEmployee } from "@/lib/api";

export default function NewEmployeePage() {
  const router = useRouter();

  return (
    <AppShell>
      <h2 style={{ marginBottom: "1rem" }}>Add employee</h2>
      <EmployeeForm
        submitLabel="Create employee"
        onSubmit={async (payload) => {
          const created = await createEmployee(payload);
          router.push(`/employees/${created.id}`);
        }}
      />
    </AppShell>
  );
}
