# Recruitment Portal – Application API (Task 02)

## 1. Project Introduction
This project is part of the Full Stack Development Internship (Task 02).
Building upon the Task 01 candidate workflow, this project implements a local REST-style HTTP API (`api.ps1`) supporting **create**, **list**, and **status** endpoints using synthetic recruitment records.

## 2. API Endpoints & Policy Rules
- **`GET /applications` (List):** Returns all synthetic application records (`count` and `data` array).
- **`POST /applications` (Create):** Validates and adds a new synthetic application record (`application_id`, `role`, `status`, `submitted_date`, `reviewer_role`). Rejects empty/missing fields with HTTP `400`.
- **`PATCH /applications/{id}/status` (Status):** Updates an application's status (`open`, `pending`, `closed`). Enforces role-based access control: `recruiter` is permitted, while `viewer` is blocked with HTTP `403 Access Denied`.

## 3. Input Data & Original-to-Output Workflow
- **Original Inputs (`practice-data.csv` & `data-dictionary.csv`):** Kept completely unmodified with 24 synthetic records and 5 fields.
- **Generated Outputs:** `api.ps1` (HTTP API server), `test-api.ps1` (automated test runner), `validation-template.csv`, `evidence.png`, and `README.md`.

## 4. Tools Used
- Visual Studio Code
- Windows PowerShell (`System.Net.HttpListener` & `Invoke-RestMethod`)
- JSON & CSV
- Markdown

## 5. Assumptions & Constraints
- **In-Memory Sandbox:** Records are loaded into memory from `practice-data.csv` at startup so the original input file remains untouched.
- **No Silent Replacement:** Missing or empty required fields trigger an HTTP `400` validation error and are never silently filled.
- **Synthetic Data Only:** No real candidate details, passwords, or external databases are used.

## 6. Setup & How to Reproduce
1. Open the `Recruitment-API-Task02` folder in Visual Studio Code.
2. Open the integrated PowerShell terminal.
3. Run the automated API test suite (which starts the local server on `http://localhost:8080/`, runs all 3 test cases, and stops the server cleanly):
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   .\test-api.ps1
   ```
4. Compare the terminal output with `validation-template.csv` and `evidence.png`.

## 7. Limitations
- Uses an in-memory local HTTP listener rather than a persistent database or production authentication token system.
