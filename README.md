# Homebrew tap

[Homebrew](https://brew.sh) formulae maintained by [Alvar01o](https://github.com/Alvar01o).

| Formula | Description | Install |
| --- | --- | --- |
| [guakaro](https://github.com/Alvar01o/guakaro) | Drop-down terminal for macOS | `brew install alvar01o/tap/guakaro` |

Please report problems in the repository of each project.

## Publish a new version

1. Create the tag and the release in the repository of the project.
2. Update `url` and `sha256` in the formula. This prints the checksum:

   ```sh
   curl -sL URL | shasum -a 256
   ```

3. Open a pull request, which installs and tests the formula on a clean Mac.
