# Contributing

Thanks for wanting to help with Sim Flights Tracker. Bug fixes, new features, translations and
docs are all welcome, and so are forks: the code is Apache 2.0, so you can take it in your own
direction too (see [NOTICE](NOTICE) for the name and logo).

## Before you start

- For anything bigger than a small fix, open an issue first and describe what you'd like to
  change. It saves you building something that doesn't fit.
- Get the project running on your computer with [Running locally](docs/running-locally.md).
  You don't need any of the original accounts.
- Each folder has its own docs: [sft-mobile/README.md](sft-mobile/README.md) for the app and
  [sft-api/docs](sft-api/docs/README.md) for the API.

## Making a change

1. Fork the repository and create a branch from `master`.
2. Keep each pull request to one change. Match the style of the code around it.
3. Run the checks before you push:

   ```sh
   make check-all
   ```

   That's the app's `flutter analyze` and tests, the API build and unit tests, the messaging
   typecheck and the landing site image. CI runs the same checks on every pull request. To run
   one project's checks only: `make check-mobile`, `check-api`, `check-messaging` or `check-web`.
4. Add or update tests for what you changed, and update the docs if behaviour changes.
5. Open a pull request that says what changed and why. For app changes, add a screenshot or a
   short screen recording.

## Things to keep in mind

- **Older app versions stay in use.** API changes must not need an app update: keep paths,
  methods and field names as they are, and add new fields rather than changing old ones.
- **Both networks.** Most features work for VATSIM and IVAO. If yours only works for one, say
  so in the pull request.
- **Translations.** The app is in English, Afrikaans, Setswana, Russian and Indonesian. Add new
  text to `sft-mobile/lib/l10n/app_en.arb`, then run `flutter gen-l10n`. Translations into the
  other languages, or new languages, are very welcome.
- **Light and dark themes, phones and tablets.** Check app UI changes in both themes, and on a
  tablet if it touches layout.
- **Data and privacy.** If a change collects or stores anything new about users, update the
  privacy policy (`sft-web/site/privacy.html`) in the same pull request.

## Never commit secrets

No keys, passwords, keystores, service account files or `.env` files. `.gitignore` covers the
usual ones, but check `git status` before committing. Use the `.env.example` files for new
settings, with empty or local values.

## Reporting a security problem

Please don't open a public issue. Use GitHub's private vulnerability reporting (the
**Security** tab → **Report a vulnerability**), or email appsupport@node-ninja.dev.

## License

By contributing, you agree that your contribution is licensed under the
[Apache License 2.0](LICENSE), the same as the rest of the project.
