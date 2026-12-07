# Agent Instructions

Before starting any task in this repository:

1. Run `make agents/sync`. It writes the shared Plus3 IT instructions for this repository's tardigrade-ci version to `.agents/plus3it/AGENTS.md`.
2. Read `.agents/plus3it/AGENTS.md` and follow it together with this file. If the sync fails, tell the user, and don't guess the conventions.

These rules always apply, even without the shared instructions:

- Don't push, open pull requests, publish releases, or apply infrastructure changes unless the user asks. List those steps for a person in your final report.
- Don't edit files under `.agents/plus3it/`; they are generated and overwritten by the sync.

@.agents/plus3it/AGENTS.md


## Repository-specific

### Purpose

This formula installs and configures the Postman API client on RedHat-family Linux and on Windows. The `postman-api` state includes `postman-api.package` and `postman-api.config`. On Linux, it extracts the Postman tar archive from `pkg:download_uri`, installs the library dependencies with `pkg.installed`, writes a wrapper script to `config:wrapper_bin`, and creates a desktop entry. It also sets SELinux file contexts and an fapolicyd rule (`config:whitelist_enabled`) and adds a `127.0.0.1` hosts entry for `dl.pstmn.io` to block automatic updates. On Windows, it runs `files/install_postman.ps1` to install Postman into `config:install_root`. It also adds the install directory to the system PATH and sets `POSTMAN_DISABLE_TELEMETRY`. Other `config` keys are `sandbox_enabled`, `ssl_min_version`, `selinux_fcontext`, `icon_source`, and `desktop_entry`. Other `pkg` keys are `download_sig` and `version`. Settings go in the `postman-api` pillar or the `postman-api:lookup` pillar. The `postman-api.clean`, `postman-api.package.clean`, and `postman-api.config.clean` states undo the changes. `test.yml` tests Linux on AlmaLinux 8 and 9, and Windows on `windows-2019`, `windows-2022`, and `windows-2025`.

### Formula-specific files

- `postman-api/files/install_postman.ps1`: the Windows install and idempotency-check script. `postman-api/package/win_install.sls` stages it to `C:\Windows\Temp` and calls it. CI lints it in the `lint_powershell` job.
- `postman-api/files/default/postman.desktop.jinja`: template for the Linux desktop entry, used by `postman-api/config/lin_file.sls`.
- `postman-api/package/lin_*.sls`, `win_*.sls` and `postman-api/config/lin_*.sls`, `win_*.sls`: the Linux and Windows implementations. `install.sls`, `file.sls`, and `clean.sls` include the one that matches `grains.kernel`. `config/win_readiness.sls` sets the PATH entry and the telemetry variable.
- `README_backrevs.md`: how to find and build download URLs for specific Postman versions.
- `postman-api/parameters/`: holds only `defaults.yaml`, `os_family/RedHat.yaml.jinja`, and `os_family/Windows.yaml`. `RedHat.yaml.jinja` picks the default `pkg:download_uri` by `osmajorrelease` (EL9 pins Postman 10.24.26).
- `tests/pillar/postman-api/`: the test pillar that both `test.yml` jobs use. `main.sls` sets `lookup` values for the RedHat family and nothing for Windows.

### Deviations from the salt-formula profile

- `.github/workflows/lint.yml`, not `test.yml`, holds the `lint_powershell` job (`PowerShell Linting`), next to the shared `lint` job. It runs PSScriptAnalyzer at `Warning` severity on every `*.ps1` file on `windows-latest`.
