# Hotel Dulcee — Django Conversion

This repository contains a minimal Django scaffold that serves the existing frontend and provides basic JSON API endpoints and admin registration for Purchase Orders, Request Payments, and Purchase Requisitions.

Quick start (Windows PowerShell):

1. Create a virtual environment and activate it:

```powershell
python -m venv .venv; .\.venv\Scripts\Activate.ps1
```

2. Install requirements:

```powershell
pip install -r requirements.txt
```

3. Run migrations and start server:

```powershell
python manage.py migrate
python manage.py runserver
```

4. Open http://127.0.0.1:8000/ to view the app.

Notes:
- Static `script.js` and `style.css` in the repo root are referenced by the template via Django's static system (DEBUG mode). You can move them into a `static/` directory if you prefer.
- API endpoints:
  - `GET /api/purchase_orders/`  (list)
  - `POST /api/purchase_orders/` (create JSON)
  - `GET/DELETE /api/purchase_orders/<id>/`
  - similarly for `request_payments` and `purchase_requisitions`

  Offline / vendorizing third-party assets (CDN -> local)
  ----------------------------------------------------

  This project previously referenced Google Fonts and two CDN JS assets (jsPDF and html2pdf). To make the app work offline or in an environment without external network access, there are two recommended approaches:

  1) Manual (quick):
    - Download the required files and place them under `static/vendor/` in the repo.
      - Example paths the project looks for: `static/vendor/inter/Inter-*.woff2`, `static/vendor/jspdf/jspdf.umd.min.js`, `static/vendor/html2pdf/html2pdf.bundle.min.js`.
    - Update templates to load those local files (already done in this repo). Remove any external `https://` references.

  2) Package manager (recommended for reproducibility):
    - Initialize a Node project and install the client libraries:

  ```powershell
  npm init -y
  npm install jspdf html2pdf.js @fontsource/inter --no-audit --no-fund
  ```

    - Copy the needed assets into `static/vendor/` (example Windows PowerShell):

  ```powershell
  # copy jsPDF and html2pdf bundles
  mkdir static/vendor/jspdf -Force; copy node_modules\jspdf\dist\jspdf.umd.min.js static/vendor/jspdf\
  mkdir static/vendor\html2pdf -Force; copy node_modules\html2pdf.js\dist\html2pdf.bundle.min.js static/vendor\html2pdf\

  # fonts (if using @fontsource, they are under node_modules/@fontsource/inter/files/) - copy the woff2 files you need
  mkdir static/vendor\inter -Force; copy node_modules\@fontsource\inter\files\* static/vendor\inter\
  ```

    - Commit `static/vendor/*` files to your repo so the app works offline.

  In this repository we've already updated `templates/index.html` to reference local versions and included placeholder vendor files under `static/vendor/` that you should replace with the real library files as described above.

PDF rendering / clipping fixes
-----------------------------

While vendorizing the client-side PDF tools we also tuned the in-browser PDF generation to avoid missing content near the bottom of long documents. If you saw portions of the lower page (tables / signatures) missing in generated PDFs when offline, the following changes were applied:

- Lowered html2canvas scale used by html2pdf to 1.0 (reduces overly-tall canvas images which can cause truncation).  
- Increased a short render delay before converting the DOM into a PDF so images and layout can settle.  
- Adjusted the PR signature CSS so signatures are kept together without always forcing a blank page (reduces edge-case truncation).

To balance clarity vs clipping we now auto-select an html2canvas scale dynamically when generating PDFs:

- Short documents will render with a higher scale (up to 2.0) and use PNG images so text/tables look crisp.  
- Longer documents fall back to smaller scales (1.4 or 1.0) to avoid producing extremely tall canvases which can cause clipping or heavy memory usage in the browser.

If PDF output is still blurry on your machine you can tweak the behavior in `static/script.js` by adjusting the chooseHtml2CanvasScale() thresholds and the max canvas height constant (default 14000px). Increasing the threshold will raise quality at the cost of larger canvas sizes and slower conversion time.

If you still see clipping after replacing the placeholder vendor bundles with the official minified files, try the steps under the "Manual (quick)" section above and re-generate a PDF. If a specific template (PO / RP / PR) still clips content, let me know which file + example data and I can further tweak the parameters (scale, margin, or break rules) for that template.
