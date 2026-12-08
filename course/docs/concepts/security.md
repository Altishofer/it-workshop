# Security

Security is not one feature; it is many layers, so one mistake does not open everything.

- **OWASP Top 10:** a list by the non-profit OWASP (Open Worldwide Application Security Project) of the ten most common web security risks, such as broken access control and **injection**. Developers are often asked about it.
- **Layers we built:** HTTPS (encrypted connection), a web application firewall (WAF), a private network with firewall rules, least-privilege permissions, a secrets store for the database password, an ORM that keeps input out of SQL, and logs.
- **Penetration test:** experts attack a system on purpose, with permission, and report the weaknesses. Also called pentest or ethical hacking.
- **Secret scanning:** GitHub checks every push for passwords or keys and blocks them. It is switched on for this repository.
- **Dependency scanning:** tools warn when a package has a known weakness (Dependabot, Snyk). The container registry in this course scans every image.

**In a CV:** "security champion", "OWASP", "threat modeling" or certificates such as CISSP or OSCP point to security depth.
