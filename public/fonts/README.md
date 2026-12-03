# Pinned SailorPath web fonts

These are the unchanged Inter and Montserrat WOFF2 assets emitted by the successful Next.js build of the existing font configuration on 3 December 2026. All twelve existing Unicode subsets are retained, including the same Latin preload files. The corresponding font-face declarations, original weights, swap behavior and fallback metrics are in `src/app/brand-fonts.css`.

The assets are checked in to remove a deployment-time Google Fonts URL parsing failure in next/font/google. Browsers continue to load fonts from SailorPath, not Google. The binary font files were not modified.

The upstream licenses are retained alongside the assets:

- Inter: https://raw.githubusercontent.com/google/fonts/main/ofl/inter/OFL.txt
- Montserrat: https://raw.githubusercontent.com/google/fonts/main/ofl/montserrat/OFL.txt
