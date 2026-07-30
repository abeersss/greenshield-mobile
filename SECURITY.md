# Security Policy

GreenShield Mobile handles sensitive personal data (photos, contacts, links, files, and WhatsApp-adjacent security content shared by users). We take security reports seriously.

## Reporting a vulnerability

Please do not open a public issue for a suspected vulnerability. Instead, contact the security team directly (contact channel to be finalized with the product owner before public launch) with:

- A description of the issue and its potential impact.
- Steps to reproduce, including affected app version/platform or backend endpoint.
- Any relevant logs or proof-of-concept (with personal data redacted).

## Scope

In scope: the `apps/mobile` client, all `services/*` backend components, and `infrastructure/*` deployment configuration.

Out of scope: third-party threat-intelligence providers' own infrastructure (report to the vendor directly), and social engineering of GreenShield staff.

## Engineering standards

This project follows OWASP MASVS and the OWASP Mobile Application Security Testing Guide for client code, and OWASP ASVS for backend services. All changes go through SAST, dependency/SCA scanning, secret scanning, and code review before merge. User-submitted files are never executed in the main API process — they are routed to isolated, ephemeral, network-restricted, resource-capped analysis workers only.

## Malware-analysis safety

The `services/file-analysis` worker pool exists specifically to contain the risk of analyzing untrusted, potentially malicious user-submitted content: zip-bomb and recursive-archive protection, archive-depth limits, execution timeouts, CPU/memory limits, file-size limits, quarantined encrypted object storage with automatic expiry, and audit logging of every analysis job.
