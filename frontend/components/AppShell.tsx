"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { ReactNode, useEffect } from "react";
import { clearToken, isAuthenticated } from "@/lib/api";

const links = [
  { href: "/dashboard", label: "Dashboard" },
  { href: "/employees", label: "Employees" },
  { href: "/employees/new", label: "Add Employee" },
];

export default function AppShell({ children }: { children: ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();

  useEffect(() => {
    if (!isAuthenticated()) {
      router.replace("/login");
    }
  }, [router]);

  function logout() {
    clearToken();
    router.replace("/login");
  }

  return (
    <div className="shell">
      <aside className="sidebar">
        <div className="brand">EMS</div>
        <nav className="nav">
          {links.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              className={pathname === link.href ? "active" : undefined}
            >
              {link.label}
            </Link>
          ))}
        </nav>
      </aside>
      <main className="content">
        <div className="topbar">
          <div>
            <h1>Employee Management</h1>
            <p className="muted">Full-stack DevOps demo application</p>
          </div>
          <button className="btn secondary" onClick={logout} type="button">
            Sign out
          </button>
        </div>
        {children}
      </main>
    </div>
  );
}
