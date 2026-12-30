<p align="center">
  <img src="docs/assets/banner.svg" alt="medipilot-engine — Obsidian Copper Banner" width="100%" />
</p>

# medipilot-engine

**MediPilot Healthcare Copilot & Medical Document Reader** — a FastAPI + Google Gemini GenAI backend paired with a mobile-first React + TypeScript + Tailwind CSS frontend for parsing handwritten/printed prescriptions and lab reports, computing structured dosing schedules, and exporting iCalendar (`.ics`) medication reminders.

---

## Overview & Problem Statement

Patients frequently struggle to decipher handwritten prescriptions, unclear dosage abbreviations (`1-0-1`, `BD`, `TDS`, `AC`, `PC`, `HS`), and multi-column lab report reference ranges. `medipilot-engine` validates uploaded medical images or PDFs via magic bytes, extracts structured clinical JSON with confidence flags using Google Gemini models, builds a readable daily dosing schedule, and provides a document-scoped patient Q&A copilot without storing any medical records in browser storage.

---

## Key Features

- **Magic-Byte Validated Document Reader (`POST /analyze` in `app_free.py`):**
  - Sniffs file headers (`detect_type`) for PDF (`%PDF-`), JPEG, PNG, WEBP, GIF, and BMP with strict limits (`16 MB` images, `25 MB` PDFs).
  - Extracts structured `PatientInfo`, `Vitals`, `MedicineItem` (with `confidence: high | medium | low` and `uncertain_text`), and lab flags (`normal`, `high`, `low`, `critical`, `abnormal`) via Pydantic schemas.
  - Automatic Gemini model fallback chain (`GEMINI_MODEL`, default `gemini-3.5-flash` -> `gemini-3.5-flash-lite` -> `gemini-3.8-flash`).
- **Dosing Schedule Engine (`compute_schedule_rows`):**
  - Converts extracted frequency/timing into Morning, Afternoon, Evening, and Night schedule rows with food-relation and duration details.
- **Document-Scoped Healthcare Copilot (`POST /chat`):**
  - Answers patient questions grounded in the extracted document and schedule JSON, with prompt-injection guardrails treating document text as data.
- **Mobile-First Patient Frontend (`frontend/src/`):**
  - Guided workflow: `UploadStep` -> `ReviewStep` (`ScheduleGrid`, `LabTable`, `MedicineCard`) -> `CardView` (purchase/image reference cards with mandatory confirmation checkbox) -> `ChatPanel` (voice readout via `SpeechSynthesis`) -> `SummaryStep` (copy, print, `.txt` download, and `.ics` iCalendar reminder export via `utils/calendar.ts`).
  - **Standalone Mock Mode (`VITE_MOCK=1`):** Demo prescriptions and lab reports offline without a backend or API key.

---

## Tech Stack

<p align="center">
  <img src="docs/assets/tech-card.svg" alt="medipilot-engine — Verified Stack & Build Evidence" width="100%" />
</p>

| Layer | Technologies (Verified in Manifests) |
| :--- | :--- |
| **Backend (`app_free.py`)** | Python (`3.11.9` in `render.yaml`), FastAPI, Uvicorn, `google-genai`, Pydantic v2, `python-dotenv`, `python-multipart` |
| **Frontend (`frontend/`)** | React `18.3.1`, TypeScript `5.6.3`, Vite `5.4.11`, Tailwind CSS `3.4.15`, Lucide React `0.460.0` |
| **Deployment** | Render (`render.yaml` running `uvicorn app_free:app --host 0.0.0.0 --port $PORT`) |

---

## Verified Architecture

<p align="center">
  <img src="docs/assets/architecture.svg" alt="medipilot-engine — Verified Architecture" width="100%" />
</p>

---

## Verification & Build Evidence

Executed directly on `redesign/obsidian-copper`:

| Check | Command | Observed Result |
| :--- | :--- | :--- |
| **Frontend Typecheck & Build** | `npm run build` (`tsc && vite build` in `frontend/`) | **Passed** (`1590 modules transformed`, `dist/` built in `6.28s`) |
| **Python Syntax Check** | `ast.parse` on `app_free.py` | **0 syntax errors** (`581` lines) |
| **Automated Tests** | *(None configured)* | `0` Python or frontend unit test files present in repository |

---

## Development Timeline (`git log`)

| Date | Commit | Author | Summary |
| :--- | :--- | :--- | :--- |
| `2026-10-24` | `c8a79ae` | `Rohith` | Initial commit for Render deployment (`app_free.py`, `frontend/`, `render.yaml`, Windows `.bat` launchers) |

---

## Installation & Usage

### Prerequisites
- Python `3.11+`
- Node.js `20+` and `npm`

### 1. Start the Backend (`app_free.py`)
> **Note on entrypoint:** The backend module at the repository root is `app_free.py` (not `main.py`). Match the port to `frontend/vite.config.ts` (`8080` by default in `vite.config.ts`, or run `python app_free.py` which defaults to `127.0.0.1:8080`).

```bash
python -m venv .venv
# Windows PowerShell: .\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
# Set GEMINI_API_KEY in .env (do not commit .env)
python -m uvicorn app_free:app --host 127.0.0.1 --port 8080 --reload
```
- Health check: `GET http://127.0.0.1:8080/health`

### 2. Start the Frontend (`frontend/`)
```bash
cd frontend
npm ci
npm run dev
```
- Open `http://localhost:5173`. Vite proxies `/analyze`, `/chat`, `/links`, `/summary`, and `/health` to `http://127.0.0.1:8080` (configured in `frontend/vite.config.ts`).
- For offline demo mode without a backend: run `VITE_MOCK=1 npm run dev` or toggle **Mock: ON** in the UI header.

### 3. Production Frontend Build
```bash
cd frontend
npm run build
```

---

## Troubleshooting

- **`uvicorn main:app` fails (`ModuleNotFoundError: No module named 'main'`):** `frontend/README.md` mentions `main:app`, but the actual root FastAPI entrypoint is `app_free.py` (`uvicorn app_free:app`), matching `render.yaml`.
- **Vite proxy connection refused on port `8000` vs `8080`:** `frontend/vite.config.ts` proxies API routes to `http://127.0.0.1:8080` (matching `python app_free.py`). If running `uvicorn` manually, pass `--port 8080`.
- **API key errors (`500` / `502`):** Ensure `GEMINI_API_KEY` is exported in your environment or stored in a local untracked `.env` file.

---

## Security Considerations

- See [SECURITY.md](SECURITY.md) for reporting vulnerabilities (`rohiithsaravanakumar@gmail.com`).
- **Zero browser persistence:** Frontend does not write medical document payloads to `localStorage`, `sessionStorage`, `IndexedDB`, or cookies.
- **Hardening note:** `app_free.py` currently configures `CORSMiddleware(allow_origins=["*"])`; restrict `allow_origins` to your deployed frontend domain in production.
- Automated CI (`python -m compileall` + `tsc && vite build`) and Dependabot are configured in [`.github/workflows/ci.yml`](.github/workflows/ci.yml) and [`.github/dependabot.yml`](.github/dependabot.yml).

---

## Attribution

- Created and maintained by **Rohith S.** (`rohith45637`).
