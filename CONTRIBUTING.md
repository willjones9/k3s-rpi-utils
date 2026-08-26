# Contributing

Thanks for your interest in contributing! This repo is a collection of small utilities for running k3s on Raspberry Pi, and contributions — bug reports, fixes, new utilities, docs improvements — are welcome.

## Getting started

- Found a bug or have an idea? Open an [issue](../../issues), or just go ahead and open a PR directly — whichever is easier for you.
- For small fixes (typos, obvious bugs), a PR without a prior issue is totally fine.
- For bigger changes (new utilities, breaking changes to existing scripts), it's worth opening an issue first to discuss the approach before you put in the work.

## Making changes

- Keep PRs focused — one utility or fix per PR is easier to review than a big bundle of unrelated changes.
- If you're changing a script, please test it before submitting. Testing on real Pi hardware is preferred where relevant (e.g. anything touching GPIO, LEDs, hardware-specific behaviour), but if a change can be reasonably tested elsewhere (e.g. a pure bash/logic change), that's fine too. Just briefly note in your PR how you tested it.
- Try to match the style of the existing scripts (shellcheck-clean bash, comments explaining *why* not just *what*, especially for anything non-obvious like hardware quirks).

## Commit signing

This repo requires commits to be [cryptographically signed](https://docs.github.com/en/authentication/managing-commit-signature-verification) (GPG or SSH) so they show as "Verified" on GitHub. If you haven't set this up before, GitHub's docs above walk through generating a key and adding it to your account. Unsigned commits won't be merged.

## Commit sign-off (DCO)

This project also uses the [Developer Certificate of Origin](https://developercertificate.org/). Please sign off your commits to confirm you have the right to submit the work under this project's license:

```
git commit -s -m "Your commit message"
```

This adds a `Signed-off-by` line to your commit message. PRs with unsigned commits won't be merged until this is fixed.

Note: commit *signing* (above) and *sign-off* are different things and both are required — signing proves the commit came from you, sign-off is the legal attestation about your right to contribute the code.

## License headers

New source files should include an [SPDX license identifier](https://spdx.dev/) as a comment near the top of the file:

```
# SPDX-License-Identifier: Apache-2.0
```

For scripts with a shebang line, put it right after the shebang:

```bash
#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
```

## AI-generated contributions

AI-assisted code is welcome, but you're responsible for anything you submit, whether you wrote it yourself or generated it with a tool. That means checking it works, checking it doesn't lift someone else's copyrighted code or an incompatible license, and understanding what it does before you submit it. Please note in your PR description if a significant portion of a contribution was AI-generated.

## License

By contributing, you agree that your contributions will be licensed under the [Apache 2.0 License](LICENSE) that covers this project.