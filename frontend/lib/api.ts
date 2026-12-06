const API_URL =
  process.env.NEXT_PUBLIC_API_URL === undefined
    ? "http://localhost:8000"
    : process.env.NEXT_PUBLIC_API_URL;

export type Department = {
  id: number;
  name: string;
};

export type Employee = {
  id: number;
  first_name: string;
  last_name: string;
  email: string;
  phone?: string | null;
  title: string;
  department_id: number;
  hire_date: string;
  is_active: boolean;
  department?: Department | null;
  created_at?: string | null;
  updated_at?: string | null;
};

export type DashboardStats = {
  total_employees: number;
  active_employees: number;
  inactive_employees: number;
  department_summary: {
    department_id: number;
    department_name: string;
    employee_count: number;
  }[];
  recent_employees: Employee[];
};

export type EmployeePayload = {
  first_name: string;
  last_name: string;
  email: string;
  phone?: string;
  title: string;
  department_id: number;
  hire_date: string;
  is_active: boolean;
};

function getToken(): string | null {
  if (typeof window === "undefined") return null;
  return localStorage.getItem("ems_token");
}

export function setToken(token: string) {
  localStorage.setItem("ems_token", token);
}

export function clearToken() {
  localStorage.removeItem("ems_token");
}

export function isAuthenticated(): boolean {
  return Boolean(getToken());
}

async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  const headers = new Headers(options.headers || {});
  headers.set("Content-Type", "application/json");
  const token = getToken();
  if (token) {
    headers.set("Authorization", `Bearer ${token}`);
  }

  const response = await fetch(`${API_URL}${path}`, {
    ...options,
    headers,
  });

  if (response.status === 401) {
    clearToken();
    if (typeof window !== "undefined" && !window.location.pathname.startsWith("/login")) {
      window.location.href = "/login";
    }
    throw new Error("Unauthorized");
  }

  if (!response.ok) {
    let detail = "Request failed";
    try {
      const body = await response.json();
      detail = body.detail || detail;
    } catch {
      // ignore parse errors
    }
    throw new Error(typeof detail === "string" ? detail : JSON.stringify(detail));
  }

  if (response.status === 204) {
    return undefined as T;
  }

  return response.json() as Promise<T>;
}

export async function login(username: string, password: string) {
  const data = await request<{ access_token: string }>("/api/auth/login", {
    method: "POST",
    body: JSON.stringify({ username, password }),
  });
  setToken(data.access_token);
  return data;
}

export function getDashboard() {
  return request<DashboardStats>("/api/employees/dashboard");
}

export function listEmployees(params?: {
  search?: string;
  department_id?: number;
  is_active?: boolean;
}) {
  const query = new URLSearchParams();
  if (params?.search) query.set("search", params.search);
  if (params?.department_id != null) query.set("department_id", String(params.department_id));
  if (params?.is_active != null) query.set("is_active", String(params.is_active));
  const qs = query.toString();
  return request<Employee[]>(`/api/employees${qs ? `?${qs}` : ""}`);
}

export function getEmployee(id: number) {
  return request<Employee>(`/api/employees/${id}`);
}

export function createEmployee(payload: EmployeePayload) {
  return request<Employee>("/api/employees", {
    method: "POST",
    body: JSON.stringify(payload),
  });
}

export function updateEmployee(id: number, payload: Partial<EmployeePayload>) {
  return request<Employee>(`/api/employees/${id}`, {
    method: "PUT",
    body: JSON.stringify(payload),
  });
}

export function deleteEmployee(id: number) {
  return request<void>(`/api/employees/${id}`, { method: "DELETE" });
}

export function listDepartments() {
  return request<Department[]>("/api/departments");
}
