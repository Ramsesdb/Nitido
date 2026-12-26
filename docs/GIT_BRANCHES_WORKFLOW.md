# Git/GitHub branches workflow

`main` is the only long-lived branch. Create your working branch from it (`feature/XXXX`, `fix/XXXX`...) and open a Pull Request back to `main` when it is ready. Working branches are deleted once they are merged.

Every pull request to `main` and every push to `main` or `claude/**` runs the checks of [`.github/workflows/ci.yml`](../.github/workflows/ci.yml): format, static analysis and tests. Each push to `main` also updates the draft release notes, grouped by the labels of the pull requests.

Only administrators can commit to `main` directly, for documentation or CI changes that do not affect the app.
