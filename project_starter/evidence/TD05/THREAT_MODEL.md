# TD5 - Threat model

| Asset | Risk | Protection | Test |
|---|---|---|---|
| Docker daemon | Unauthorized control of containers | No Docker socket mounted in the scanner | Inspect scanner command |
| Database | Direct access from outside | Private network and no published port | Regression test |
| Password | Exposure of credentials | Protected read-only volume | Secret check |
| API filesystem | Unauthorized file modification | Read-only filesystem | Root write test |
| Nginx | Privilege escalation | Non-root user and no new privileges | Inspect process identity |
| Docker image | Unexpected image replacement | Immutable image digest | Image identity test |
| Runtime dependencies | Known vulnerabilities | SBOM and Trivy scan | Review scanner results |

PostgreSQL needs writable storage to keep its data. The API and Nginx only need limited temporary storage.

The Docker daemon still has privileged access to the host. Container hardening does not remove this risk.
