# TD5 - Security observations

Date: November 30, 2026
Docker: 29.8.0
Docker Compose: 5.5.1
Trivy: 0.73.0

The same API image was used during the scan and runtime tests. Trivy successfully downloaded its vulnerability database.

The SBOM contains 101 components. The scan found 312 findings: 0 critical, 61 high, 142 medium, 91 low and 18 unknown.

Some packages have available fixes. A new image should be built with an approved updated base and scanned again before deployment. The current findings should be reviewed by December 7.

I configured the API and Nginx with read-only filesystems, dropped capabilities and no new privileges. Both services run as non-root users.

Nginx initially failed because its temporary directory was read-only. I moved its temporary paths to /tmp and the service started successfully.

The root write test returned exit code 1 because the filesystem was read-only. The application continued to work after this test.

The password was not found in the evidence files.

I restored the TD4 configuration and checked that the application was working. I then returned to the hardened configuration. All smoke and regression tests passed.

The image digest and scan checksums are recorded in scanned-digest.txt and scanner-artifacts.sha256.

PostgreSQL still requires writable storage. The Docker daemon and unresolved software vulnerabilities remain security risks.
