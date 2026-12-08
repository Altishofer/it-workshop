# Login: who are you, and what may you do?

Our todo app has no login, on purpose: only one route, *delete all todos*, asks for an API key (session 3). Almost every real application has a login.

- **Authentication** answers *who are you?* Password, fingerprint, a code from a phone app (**MFA**, multi-factor authentication).
- **Authorization** answers *what may you do?* An HR employee may read CVs; a visitor may not. Usually decided by **roles**.
- **SSO** (single sign-on): you log in once at a central **identity provider** (for example Microsoft Entra ID, Okta, Keycloak) and every connected application trusts it. You know it from the office: one login for e-mail, the HR tool and the intranet.
- **OAuth** lets one app act for you in another without getting your password. "Sign in with Google" uses it, together with **OpenID Connect** (OIDC), which adds *who you are*.

**Seen in the course:** GitHub logs in to AWS with OpenID Connect in session 8. AWS checks *which repository and which stage* is asking, and no password is stored anywhere.

**In a CV:** "implemented OAuth2/OIDC with Keycloak" is a backend or security skill. "Configured SSO" can also be IT administration.
