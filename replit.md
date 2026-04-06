# PNETLab

A network emulation platform (fork of UnetLab/EVE-NG) for creating, sharing, and running network labs.

## Architecture

- **Backend:** PHP 8.2 with Slim Framework v2 (API) + Laravel 5.5 (store)
- **Frontend:** AngularJS (main dashboard) + React (header/nav, pre-compiled) + vanilla JS (lab page)
- **Database:** MySQL 8.0 (`pnetlab_db`, user `pnetlab`, password `pnetlab`)
- **Socket:** `/home/runner/mysql.sock`

## Project Structure

```
/
├── api.php               # Slim API entry point
├── router.php            # PHP dev server router (Replit)
├── start.sh              # Startup script (MySQL + PHP server)
├── includes/             # Core PHP classes and API route handlers
│   ├── init.php          # Global constants and includes
│   ├── functions.php     # Core utilities (MySQL connection, etc.)
│   └── models/           # Database model classes
├── devices/              # Network device drivers (QEMU, Docker, IOL, etc.)
├── templates/            # YAML device templates (intel/ and amd/ platforms)
├── themes/               # Frontend themes
│   └── default/          # Main lab page UI
│       ├── index.html    # Lab topology page (entry point)
│       ├── css/          # Stylesheets (style.css, unetlab.css, ebs.css)
│       └── js/           # JavaScript (functions.js, actions.js, etc.)
└── store/                # Laravel 5.5 application
    ├── public/
    │   ├── assets/auth/  # Login page assets (CSS: main.css, images)
    │   ├── main/         # AngularJS dashboard app
    │   │   ├── js/angularjs/  # AngularJS controllers and app.js
    │   │   └── pages/    # HTML templates (main.html, modals/, etc.)
    │   └── react/        # Pre-compiled React components (header/nav)
    └── resources/views/  # Laravel Blade templates
        └── main/         # main.blade.php (dashboard HTML shell)
```

## Key UI Files for Customization

| Page | Key Files |
|------|-----------|
| **Login page** | `store/public/assets/auth/css/main.css`, `store/resources/views/` |
| **Dashboard** | `store/resources/views/main/main.blade.php`, `store/public/main/pages/`, `store/public/main/js/angularjs/` |
| **Lab/Topology** | `themes/default/index.html`, `themes/default/css/style.css`, `themes/default/css/unetlab.css`, `themes/default/css/ebs.css` |

## Running Locally

The startup script `start.sh`:
1. Initializes MySQL data dir at `/home/runner/mysql_data` (if needed)
2. Starts MySQL on port 3306 with socket `/home/runner/mysql.sock`
3. Creates `pnetlab_db` database and `pnetlab` user
4. Starts PHP built-in server on `0.0.0.0:5000`

## UI Theme — Ops Center

The frontend uses a consistent "Network Ops Center" dark theme across all pages:

| Token | Value |
|-------|-------|
| Primary background | `#0d1117` |
| Card/surface | `#141c13` / `#111916` |
| Sidebar bg | `#0b0e0b` |
| Accent green | `#00c47a` |
| Monospace font | Space Mono |
| Sans-serif font | Space Grotesk |

Fonts are loaded from Google Fonts. All color tokens are defined as CSS custom properties (`--accent`, `--bg`, `--bg-card`, etc.) at the `:root` level in each stylesheet.

A visual preview of all three pages is available at `/preview.html`.

## Important Notes

- The `/opt/unetlab` path is hardcoded throughout but is read-only in Replit. A custom `includes/config.php` can override constants before `init.php` processes them.
- `store/public/index.php` is **ionCube-encoded** — the Laravel app's PHP backend cannot run without the ionCube Loader extension. Static assets (CSS/JS/images) from the store are served directly.
- The lab page (`themes/default/index.html`) is fully static HTML and loads correctly.
- Network virtualization features (QEMU, Docker nodes, etc.) require a dedicated Linux server environment with KVM support.
