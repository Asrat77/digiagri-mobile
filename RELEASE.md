# How to release

## Setting new version

Modify the following file settings the right version number

* pubspeck.yaml

## Fastlane changelogs

Add new `.txt` file into `fastlane/metadata/android/en-US/changelogs`,
the name of `.txt` file is the sequential number of version, same as `pubspec.yaml` one

## Release tag

Create a new tag with the right version number and push it to the origin remote,
the tag version need to follow the following schema `v0.0.0`
(*this is important for the automated F-Droid compilation*)

```bash
git tag v0.3.0
git push --tags
```

## Update changelog

After the release of a new tag it is needed to update the changelog file.
To create the changelog automatically [git-changelog](https://github.com/pawamoy/git-changelog)
it is used. To update the changelog file run

```bash
git-changelog -io CHANGELOG.md
```

After this check the output file if it is correct, maybe some commits can be merged in a singular row.

### How to install git-changelog

To install `git-changelog` you can follow the [instructions](https://pawamoy.github.io/git-changelog/#installation),
you can also use `pipx` to install the package without a Python environment.

## Automated compilation

When a new tag is released F-Droid will compile it and release the newer version in their repository;
this is the main repository for DigiAgriApp Android version.
The F-Droid procedure can take up to 7 days to show the new release in their repository.

## Add packages to a Release

To add a new file to a release you need to upload the `zip` file of the
compiled version with the following command.

```bash
curl --header "PRIVATE-TOKEN: {TOKEN}" --form "file=@{FILE}" "https://gitlab.com/api/v4/projects/37401866/uploads"
```

Please replace `{TOKEN}` and `{FILE}` with the right values.
