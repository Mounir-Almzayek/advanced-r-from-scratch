# Verified during preparation (2026-12-24)
- Official CRAN/Posit download URLs checked by HTTP HEAD: 8 macOS R packages (two architectures, four version branches), 4 macOS RStudio DMGs, current Windows EXE and current Linux DEB/RPM returned HTTP 200.
- Public course Git clone succeeded without authenticating; HEAD 392ee24998fef8880f96d86bc8c309d04b366e49, 25 actual lesson.R files. No package installation calls were found in lesson scripts.
- Unix Git workflow exercised against the actual repository: new clone, repeated run, directory with spaces, preserving untracked file, different branch, existing unrelated directory, local commit, wrong origin.
- PowerShell syntax checked in PowerShell 7.7.1, real Git clone/rerun/local-note preservation tested in the PowerShell runtime on Linux.
- Shell scripts pass Bash syntax check.
- Not yet verified: fresh full installations, GUI launches, or system-specific package installation on actual macOS/Windows/Linux desktops. OS and network choices are conservative; unsupported combinations stop with a clear message.

## Runtime selection update
- Resolves R.home() from the Rscript that passed the smoke test; verifies matching R/Rterm and supplies RSTUDIO_WHICH_R and PATH to the launched RStudio process.
- Existing RStudio preferences can override the environment (depending on version); the README contains a Console check and does not claim the GUI session has been tested on the student's machine.
- Windows PATH update is additive; no global R_HOME override.
- Runtime selector tested with mocked R executables and a path containing spaces; this is not a real RStudio GUI session test.

## macOS deep check (2026-12-24)
- Downloaded the full official R 4.6.2 installers for Apple Silicon and Intel. Both SHA-1 fingerprints exactly match CRAN's published values. Parsed the XAR package headers, distribution descriptors and signature presence; Apple trust verification itself runs on macOS.
- Downloaded the full Posit RStudio 2026.12.1-304 DMG (847,492,214 bytes); SHA-256 69823c2f86543ddf6cece2f5afecbc2ccd762fb3c588e2546d4e0b86a260f0c8 independently observed. Verified UDIF footer and partition metadata. Not an Apple code-signature verification; the installer uses hdiutil, codesign and spctl on the target.
- Six simulated Mac paths (native arm64 even under Rosetta, Intel legacy, missing Git, invalid signature, incompatible R architecture, declined legacy installation) with real Git clone for positive cases. Apple utilities, R and RStudio were mocked, no actual macOS host was available.
- The installer checks for early IDE exit and logs its output; a running process is not proof of a successful R console.
