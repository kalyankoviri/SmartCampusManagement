# Smart Campus Management — User Guide

## 1. Accessing the Application

1. Log in to Salesforce Lightning Experience.
2. Open the **App Launcher** (9-dot grid icon) and select **Smart Campus** (`Smart_Campus`).
3. You will land on the **Smart Campus Home** page (`Smart_Campus_Home`), which hosts the unified `campusAppContainer` workspace.

---

## 2. User Roles & Permission Sets

| Role / Persona | Permission Set | Primary Capabilities |
| :--- | :--- | :--- |
| **Campus Director / Admin** | `Smart_Campus_Admin` | Full access to all 20 objects, executive dashboards, configurations, and approvals |
| **Faculty Member** | `Smart_Campus_Faculty`, `SmartCampusScheduleAccess` | View assigned subjects & class schedules, mark bulk student attendance, enter exam results |
| **Finance Officer** | `Smart_Campus_Finance` | Manage fee structures, student fee ledgers, record payments, monitor overdue balances |
| **Placement Officer** | `Smart_Campus_Placement` | Manage partner companies, submit job postings for approval, review applications, schedule interviews |
| **Student** | `Smart_Campus_Student` | View personal enrollments, attendance %, exam results, fee status, notifications, and apply for jobs |

---

## 3. Portal Workspaces

### 3.1 Executive Campus Dashboard (`campusDashboard`)
- View real-time KPIs: Active Students, Active Faculty, Open Job Postings, and Overdue Fees.
- Inspect department-level student and course distributions.
- Read published **Campus Announcements** (`Campus_Announcement__c`).
- Use **Global Search** to quickly find students, faculty, courses, or companies.

### 3.2 Student Portal (`studentPortal`)
- Select a student record to view their academic profile, course enrollments (`Student_Enrollment__c`), overall attendance percentage, exam results (`Exam_Result__c`), fee balances (`Student_Fee__c`), and notifications (`Notification__c`).
- Click **Mark as Read** on unread notifications.

### 3.3 Faculty Portal (`facultyPortal`)
- Select a faculty member to view their assigned `Course_Subject__c` records and upcoming `Class_Schedule__c` sessions.

### 3.4 Attendance Screen (`attendanceScreen`)
- Choose a **Class Schedule** and **Attendance Date**.
- Mark each enrolled student as `Present`, `Absent`, or `Late` with optional remarks.
- Click **Submit Attendance** to record bulk `Attendance__c` entries (check-in timestamps are captured automatically for Present/Late).

### 3.5 Finance Portal (`financePortal`)
- Filter student fee records by status (`Pending`, `Partially Paid`, `Paid`, `Overdue`).
- Record a new payment (`Payment__c`) against a `Student_Fee__c` record by entering amount, payment method, and transaction reference.

### 3.6 Placement Portal (`placementPortal`)
- Browse open `Job_Posting__c` opportunities.
- Run **Check Eligibility** against minimum CGPA and graduation year requirements.
- Submit a `Job_Application__c` with resume URL and cover letter, and track scheduled `Interview__c` records.

---

## 4. Reports & Dashboards

Navigate to the **Reports** or **Dashboards** tab and open:
- **Folder**: `Smart Campus Reports`
  - `Exam Result Performance`
  - `Faculty Department Distribution`
  - `Fee Collection Overview`
  - `Placement Pipeline Report`
  - `Student Attendance Summary`
  - `Student Enrollment Status`
- **Dashboard**: `Smart Campus Dashboards` → **Smart Campus Executive Dashboard**
