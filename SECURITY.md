# Security Policy

## Supported Versions

Security fixes and hotfixes are provided for the current major/minor release of **ccMerlin**:

| Version | Supported |
| :--- | :--- |
| `v1.3.x` | :white_check_mark: Supported |
| `< v1.3.0` | :x: Unsupported (please update via `ccmerlin` / WebUI) |

## Reporting a Vulnerability

Please **do not** open a public GitHub Issue for security vulnerabilities (such as firewall bypasses in **Admin Lock**, authentication issues in the **User Portal**, or credential exposure).

Instead, report vulnerabilities privately so they can be investigated and patched before public disclosure:

1. Go to the [**Security Advisories**](https://github.com) tab of this repository.
2. Click **Report a vulnerability** to open a private security report directly with the maintainer.
3. Include your router model, Asuswrt-Merlin firmware version, `ccMerlin` version, and steps to reproduce the issue.

## Security Design & Best Practices

* **Local Credentials & Keys:** Pushover tokens, portal password hashes (`sha256iter`), and Dropbear SSH keys (`id_dropbear_cc`) are stored locally on your router with `chmod 600` permissions and are automatically scrubbed from Debug Reports and Dev exports.
* **Checksum Verification:** All updates installed via the WebUI or CLI (`ccmerlin`) verify file integrity against `SHA256SUMS` and validate shell syntax (`sh -n`) before applying changes.
* **Backups:** Always keep a current JFFS & NVRAM backup (e.g., via `BACKUPMON` or Router WebUI → *Administration → Restore/Save/Upload Setting*) before making major configuration changes.
