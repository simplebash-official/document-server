<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-dark.svg">
  <img alt="SimpleBash Document Server: JSON in, print-ready PDF out" src="docs/readme/hero-light.svg" width="100%">
</picture>

<h1>SimpleBash Document Server: JSON to PDF invoices, receipts and labels with Typst</h1>

[![CI](https://github.com/simplebash-official/document-server/actions/workflows/ci.yml/badge.svg)](https://github.com/simplebash-official/document-server/actions/workflows/ci.yml)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL_v3-blue.svg)](LICENSE)
![Rust](https://img.shields.io/badge/Rust-stable-dea584?logo=rust&logoColor=white)
![Typst](https://img.shields.io/badge/Typst-in--process-239dad?logo=typst&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-0f80cc?logo=sqlite&logoColor=white)

**[Templates](#-included-templates)** ·
**[How it works](#-how-it-works)** ·
**[Run it](#-run-it-locally)** ·
**[API](#-api)** ·
**[Configuration](#%EF%B8%8F-configuration)** ·
**[Your own designs](#-adding-a-template-or-a-design)**

</div>

<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/documents-showcase-dark.png">
  <img alt="A stack of documents rendered by document-server: an A4 invoice, a thermal receipt, a job slip and product labels" src="docs/readme/documents-showcase-light.png" width="100%">
</picture>

A small Rust service that turns JSON into **PDF documents** using
[Typst](https://typst.app) templates, plus **barcodes and QR codes** as SVG.
It renders the invoices, receipts, credit notes, job slips, warranty cards,
reports and product labels for
[SimpleBash POS](https://github.com/simplebash-official/pos-backend), but it
isn't tied to the POS: any app can publish a template here and send it data.

- **Fast and self-contained**: Typst is compiled in-process (no external
  `typst` binary, no headless browser). Templates and fonts ship with the image.
- **Every template has a contract**: a JSON Schema next to the `.typ` file.
  Payloads are validated before rendering and rejected with field-level errors.
- **New designs without a restart**: a design package is published over the
  API as a new, unchangeable version, test-rendered before it is accepted.

Use it as a self-hosted PDF generator for invoices, thermal printer receipts
and barcode labels. It is free and open source (AGPL-3.0) and made in
Sri Lanka as part of [SimpleBash POS](https://pos.simplebash.com).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/stats-dark.svg">
  <img alt="10 bundled templates, 26 API operations, 130+ tests, 4 barcode types, 0 browsers spawned" src="docs/readme/stats-light.svg" width="100%">
</picture>

## 🧩 The SimpleBash POS family

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/family-dark.svg">
  <img alt="The four SimpleBash POS repositories, with document-server highlighted" src="docs/readme/family-light.svg" width="100%">
</picture>

| Repository | What it is |
| --- | --- |
| [pos-backend](https://github.com/simplebash-official/pos-backend) | REST API: Rust / Axum, SQLite or MongoDB |
| [pos-frontend](https://github.com/simplebash-official/pos-frontend) | The cashier & back-office UI: React / Vite / Mantine |
| **document-server** (this repo) | Renders invoices, receipts, reports and labels to PDF: Rust / Typst |
| [pos-desktop](https://github.com/simplebash-official/pos-desktop) | Windows / macOS / Linux app (Tauri) that bundles all three |

## ✨ What's inside

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/features-dark.svg">
  <img alt="Feature overview: in-process Typst, schema contracts, versioned design packages, SVG barcodes, QR codes, render history, shared template data, designs per shop, careful image handling" src="docs/readme/features-light.svg" width="100%">
</picture>

## 🖨 What it prints

Real output, rendered by this service for a demo shop.

<table>
<tr>
<td width="50%" align="center">
<img alt="A4 invoice" src="docs/readme/screenshots/a4-invoice.png">
<p><b>A4 invoice</b>: line items, payments received and the amount in words</p>
</td>
<td width="50%" align="center">
<img alt="Thermal receipt" src="docs/readme/screenshots/thermal-receipt.png" width="70%">
<p><b>Thermal receipt</b>: 58 or 80 mm till rolls</p>
</td>
</tr>
<tr>
<td align="center">
<img alt="Job slip for a repair" src="docs/readme/screenshots/job-receipt.png">
<p><b>Job slip</b>: what the customer left with the shop</p>
</td>
<td align="center">
<img alt="Product price labels with barcodes" src="docs/readme/screenshots/labels.png">
<p><b>Labels</b>: data-driven stickers with barcodes, any size</p>
</td>
</tr>
</table>

## 📄 Included templates

| Template | Kind | Use |
| --- | --- | --- |
| A4 Invoice | `a4-invoice` | A4 invoice with an optional shop logo (the default) |
| A4 Invoice Modern | `a4-invoice` | A second, more branded A4 layout |
| Thermal Receipt | `thermal-receipt` | 58 mm / 80 mm till receipts |
| Credit Note | `credit-note` | Returns and refunds |
| Quotation | `quotation` | Price quotes |
| Job Receipt | `job-receipt` | Slip for repairs and print jobs left with the shop |
| Warranty Card | `warranty-card` | A printed warranty for a sold item |
| Z-Report | `z-report` | End-of-shift cash summary |
| Analytics Report | `analytics-report` | Sales / profit report for printing |
| Product Sticker Label | `product-label` | Shelf / product stickers, laid out by the caller in mm |

They live in [`templates/documents/`](templates/documents) and
[`templates/labels/`](templates/labels): each is a `.typ` file, a
`.schema.json` contract and a `.json` sample. Every kind has exactly one
default (`x-default` in its schema).

> [!NOTE]
> The `.typ` files here are **plain examples**. SimpleBash's own designs are
> kept in a private repo and laid over these at build time (same filenames):
> `scripts/assemble-templates.sh <your-templates-dir> <out-dir>`, then point
> `TEMPLATES_DIR` at `<out-dir>`. Use the same mechanism for your own designs.
> The documents pictured above were rendered with SimpleBash's designs.

## 🧠 How it works

### Where it sits

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/diagrams/system-map-dark.png">
  <img alt="System map: pos-backend calls document-server for every PDF, on the server and inside the desktop app" src="docs/readme/diagrams/system-map-light.png" width="100%">
</picture>

### From JSON to PDF

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/diagrams/render-pipeline-dark.png">
  <img alt="Render pipeline: find the template, merge stored data, validate against the schema, fetch the logo, compile with Typst, record the document" src="docs/readme/diagrams/render-pipeline-light.png" width="100%">
</picture>

For each `POST /api/render/{templateKey}`:

1. find the published template the caller may use (otherwise 404),
2. merge any stored template data underneath the request (**the request wins**),
3. validate the result against the template's JSON Schema
   (422 `RENDER_VALIDATION_FAILED`, naming the fields),
4. if there is a `logoUrl`, download or decode it into a temporary file,
5. compile with Typst and return the PDF,
6. record the render, so the same document can be reprinted later with the
   same design.

### Where templates come from

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/diagrams/template-overlay-dark.png">
  <img alt="Bundled templates come from this repo with your own designs laid over them; design packages are published over the API as new versions and granted to shops" src="docs/readme/diagrams/template-overlay-light.png" width="100%">
</picture>

> [!TIP]
> Every diagram here is a real [Excalidraw](https://excalidraw.com) drawing. Open
> any `.excalidraw` file in [`docs/readme/diagrams/`](docs/readme/diagrams) at
> excalidraw.com to edit it.

## 🚀 Run it locally

### Prerequisites

- [Rust](https://rustup.rs) stable (1.85 or newer)

### With Cargo

```bash
git clone https://github.com/simplebash-official/document-server.git
cd document-server
cp .env.example .env
# set INTERNAL_API_KEY, e.g. to the output of: openssl rand -hex 32
cargo run                 # http://localhost:8090
```

Open **http://localhost:8090/docs** for the interactive API reference.

### Or with Docker

```bash
export INTERNAL_API_KEY=$(openssl rand -hex 32)
docker compose up -d      # http://localhost:8090
```

### Render something

```bash
# List templates and copy a template key (tpl_…) from the response
curl http://localhost:8090/api/templates -H "X-Internal-Api-Key: $INTERNAL_API_KEY"

# Render it to a PDF
curl -X POST "http://localhost:8090/api/render/<templateKey>" \
  -H "X-Internal-Api-Key: $INTERNAL_API_KEY" \
  -H "Content-Type: application/json" \
  -d @templates/documents/<template-name>.json \
  -o out.pdf

# Barcodes and QR codes need no key
curl "http://localhost:8090/api/barcodes/generate?content=SKU-9900&symbology=code128" -o code.svg
```

<img alt="Swagger UI of document-server" src="docs/readme/screenshots/swagger-light.png" width="100%">

## 📡 API

<details open>
<summary><b>All routes</b></summary>

| Route | Auth | Purpose |
| --- | --- | --- |
| `GET /api/health` | none | Health and version |
| `GET /api/templates`, `GET /api/templates/{key}` | key | The templates this caller may use, with their schema and sample data |
| `POST /api/render/{templateKey}` | key | Render JSON to a PDF |
| `GET /api/documents`, `GET /api/documents/{key}`, `GET /api/documents/{key}/pdf` | key | Render history and reprints |
| `PUT / GET / DELETE /api/template-data/{template}/{dataKey}`, `GET /api/template-data/{template}` | key | Store shared data (shop profile, bank details) merged into every render |
| `GET / POST /api/packages` | key | List every template and package; publish a design package (zip) as a new version |
| `GET / PUT /api/packages/{name}` | key | One package; install an exported archive under its own identity |
| `GET /api/packages/{name}/archive` | key | Export a package's zip |
| `POST /api/packages/{name}/preview` | key | Render a package's own sample |
| `PUT /api/packages/families/{family}/grants` | key | Choose which shops may use a design family |
| `POST /api/packages/families/{family}/retire` | key | Stop new renders of a family (reprints keep working) |
| `POST/GET /api/barcodes/generate`, `POST/GET /api/qrcodes/generate` | none | SVG barcodes (Code128, Code39, EAN-8, EAN-13) and QR codes |
| `GET /docs`, `GET /api-docs/openapi.json` | none | Swagger UI and OpenAPI spec |

</details>

"key" means the `X-Internal-Api-Key` header, equal to the server's
`INTERNAL_API_KEY`. Multi-tenant callers may also send `X-Tenant-Key`, so each
tenant's stored template data stays separate and each tenant sees only the
designs granted to it.

A payload field named `logoUrl` can be an `http(s)` URL or a `data:image/…`
URI. Remote images are size-capped, time-limited, must really be images, and
by default may not point at private or internal addresses.

## ⚙️ Configuration

<details>
<summary><b>All environment variables</b></summary>

| Variable | Default | Purpose |
| --- | --- | --- |
| `INTERNAL_API_KEY` | **required** | Shared secret (16+ characters, not a placeholder) |
| `PORT` / `BIND_ADDR` | `8090` / `0.0.0.0` | Listener. The desktop app uses `127.0.0.1` |
| `DATABASE_URL` | `sqlite://document_server.db` | SQLite file for template metadata and render history |
| `TEMPLATES_DIR` / `FONTS_DIR` | `templates` / `fonts` | Where templates and fonts are read from |
| `MAX_RENDER_BODY_BYTES` | `5242880` (5 MiB) | Largest render request |
| `MAX_PACKAGE_BYTES` | `20971520` (20 MiB) | Largest design package upload |
| `RATE_LIMIT_BURST` / `RATE_LIMIT_REFILL_PER_SEC` | `60` / `20` | Per-client request bucket (client = nginx `X-Real-IP`) |
| `RATE_LIMIT_RENDER_BURST` / `RATE_LIMIT_RENDER_REFILL_PER_SEC` | `20` / `5` | Tighter per-client bucket for `/api/render` |
| `REMOTE_IMAGE_FETCH_ENABLED` | `true` | Allow `logoUrl` downloads |
| `REMOTE_IMAGE_MAX_BYTES` / `REMOTE_IMAGE_TIMEOUT_SECS` | 5 MiB / `10` | Limits for those downloads |
| `ALLOW_PRIVATE_IP_IMAGES` | `false` | Allow downloads from private / internal addresses (local development only) |
| `APP_ENV` | `development` | Reported by `/api/health` |
| `RUST_LOG`, `LOG_FORMAT`, `LOG_HTTP_BODIES`, `LOG_SQL` | none | Logging |

</details>

See [`.env.example`](.env.example).

## 🎨 Adding a template or a design

**A bundled template** (available to every caller) is three files in this repo:

1. `templates/documents/<name>.typ` (or `templates/labels/`). Inputs
   arrive as Typst `sys.inputs`.
2. `<name>.schema.json`: a JSON Schema whose `title` becomes the template's
   display name, with `x-document-kind` saying what it is for.
3. `<name>.json`: sample data that satisfies the schema.

Bundled templates are read at start-up; a bad one stops the server with a
clear error.

**A design package** (for chosen shops, no restart) is a zip holding
`manifest.json`, `template.typ`, `schema.json`, `sample.json` and optional
`assets/`. Check it offline first, then publish it:

```bash
cargo run --bin validate_package -- my-design.zip --pdf preview.pdf   # nothing is published

curl -X POST http://localhost:8090/api/packages \
  -H "X-Internal-Api-Key: $INTERNAL_API_KEY" \
  -H "Content-Type: application/zip" \
  --data-binary @my-design.zip
```

The server checks the package, renders its sample, and stores it as a new
version. A published version is never edited: a change is a new version, so a
reprint always looks like the original. Grant the design's family to shops with
`PUT /api/packages/families/{family}/grants`.

## 🧪 Development

```bash
make check     # cargo fmt --check, clippy -D warnings, cargo test
cargo test     # no external services needed: each test uses its own temp database
```

Project layout:

```
src/
  app.rs              router, CORS, Swagger
  clients/            SQLite, Typst render engine, remote image fetching
  core/               config, API-key middleware, errors, logging
  modules/            render, templates, packages, documents, template_data, barcodes, qrcodes
  bin/                validate_package (offline package check)
templates/            Typst templates, schemas and samples (+ lib/ for shared Typst packages)
fonts/                bundled fonts (Noto Sans, SIL Open Font License)
tests/                integration tests
```

## ❓ FAQ

### What does it do?
It turns JSON into print-ready PDFs (invoices, receipts, credit notes,
quotations, job slips, warranty cards, reports and product labels) using
Typst templates, and it makes barcodes and QR codes as SVG.

### Does it need a headless browser or wkhtmltopdf?
No. Typst is compiled inside the service, so there is no browser, no external
`typst` binary and no HTML-to-PDF step.

### Can I use it without SimpleBash POS?
Yes. Any app can publish a template and send it JSON over the HTTP API. See
[Adding a template or a design](#-adding-a-template-or-a-design).

### Does it print on thermal receipt printers?
The thermal receipt template is laid out for 58 mm and 80 mm paper; send the
PDF to the printer like any other document.

### Which barcodes does it make?
Code128, Code39, EAN-8 and EAN-13, plus QR codes, all as SVG.

## 🤝 Contributing

Issues and pull requests are welcome. Run `make check` before opening a PR and
add a test for your change. New or changed templates need an up-to-date
`.schema.json` and sample.

## 🔒 Security

Please report vulnerabilities privately through
[GitHub's "Report a vulnerability"](https://github.com/simplebash-official/document-server/security/advisories/new),
not in a public issue.

## 📄 License

[GNU Affero General Public License v3.0](LICENSE). Bundled third-party
assets keep their own licences: Noto Sans ([`fonts/OFL.txt`](fonts/OFL.txt))
and the Typst packages under [`templates/lib/`](templates/lib).

<div align="center">
<sub>Made in Sri Lanka for the shops that fix our phones and print our photos.</sub>
</div>
