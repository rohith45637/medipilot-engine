# Security Policy

## Supported Versions

Security and dependency updates target the `main` branch.

| Version / Branch | Supported |
| :--- | :--- |
| `main` | Yes |

## Reporting a Vulnerability

Please report security issues—especially around medical document handling, prompt injection, or API key exposure—privately to:

- **Contact:** `rohiithsaravanakumar@gmail.com`
- **Subject Prefix:** `[SECURITY] medipilot-engine`
- **Include:** Steps to reproduce, affected endpoint/component, and potential impact.

## Repository Security Practices

- Never commit `.env` files or `GEMINI_API_KEY` values.
- Server-side file validation in `app_free.py` checks magic bytes (`detect_type`) and enforces size limits (`16 MB` images, `25 MB` PDFs).
- Frontend stores zero medical records in `localStorage`, `sessionStorage`, `IndexedDB`, or cookies.
- Restrict `CORSMiddleware` `allow_origins` in production deployments.
