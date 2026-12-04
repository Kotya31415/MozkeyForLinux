# Repository signing (planned / optional)

v0.1 publishes the dnf/apt repositories **unsigned**:

- `repo/mozkey.repo` sets `gpgcheck=0` / `repo_gpgcheck=0`.
- The apt repository must be added with `trusted=yes` (see README).

This is a starting point, not the end state. To enable signing:

## apt repository (supported by the workflow already)

1. Generate a dedicated repository key (do not reuse a personal key):

   ```sh
   gpg --quick-generate-key "MozkeyForLinux repo <mozkey-repo@example.invalid>" ed25519 sign never
   gpg --armor --export-secret-keys > repo-private.asc
   ```

2. Add the contents of `repo-private.asc` as the repository secret
   `REPO_GPG_PRIVATE_KEY` (Settings → Secrets and variables → Actions).

3. On the next publish run the workflow will:
   - sign `Release` → `Release.gpg` / `InRelease`,
   - publish the public key as `mozkey-archive-keyring.gpg` on the site.

4. Users then install with the signed-by form (see README), and
   `trusted=yes` is no longer needed.

## dnf repository

Still to do: sign the RPMs with `rpmsign` and the repodata with
`createrepo_c --gpg` (or sign repomd.xml separately), publish the public
key next to `mozkey.repo`, and flip `gpgcheck`/`repo_gpgcheck` to 1.
Tracked as a v0.2 item.
