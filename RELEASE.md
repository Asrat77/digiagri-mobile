# How to release

## Setting new version

Modify the following file settings the right version number

* pubspeck.yaml
* lib/org/digiagriapp/widgets/about.dart

## Fastlane changelogs

Add new `.txt` file into `fastlane/metadata/android/en-US/changelogs`,
the name of `.txt` file is the sequential number of version, same as `pubspec.yaml` one

## Release tag

Create a new tag with the right version number and push it to the origin remote,
the tag version need to follow the following schema `v0.0.0`
(*this is important for the automated F-Droid compilation*)

    git tag v0.3.0
    git push --tags

## Automated compilation

When a new tag is released F-Droid will compile it and release the newer version in their repository;
this is the main repository for DigiAgriApp Android version.
The F-Droid procedure can take up to 7 days to show the new release in their repository.