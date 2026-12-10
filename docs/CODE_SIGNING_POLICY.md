# Code signing policy (proposed — not active)

SmashFrnds intends to apply for free code signing via SignPath.io using a certificate issued to SignPath Foundation. No such approval or signing service is currently in place. Published v1.5.0 is unsigned. Once accepted, update this page and download/release pages with the Foundation's required attribution.

Proposed roles: [TahashiburRahman](https://github.com/TahashiburRahman), repository owner, is the committer, reviewer and release approver. Confirm roles and MFA on GitHub and SignPath before enrollment. All outside contributions must be reviewed; each release signing request requires manual approval. Signing may only occur for artifacts built by trusted GitHub-hosted runners from reviewed project source. No arbitrary local or third-party binaries may be submitted.

Keep secrets in GitHub Actions secrets, restrict the signing policy to approved release revisions, enforce product metadata and verify Authenticode signatures and hashes after signing. Retest the signed export and publish only after explicit owner approval. Never replace an existing release.

Privacy: SmashFrnds is designed as a local game with CPU and local multiplayer modes. A full networking, dependency and telemetry audit has not been completed, so no blanket no-data-transfer claim is made yet. Confirm actual behavior before finalizing the privacy policy.

See [SignPath conditions](https://signpath.org/terms), [asset audit](ASSET_LICENSE_AUDIT.md) and [integration setup](SIGNPATH_SETUP.md).
