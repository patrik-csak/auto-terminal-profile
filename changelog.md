# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased](https://github.com/patrik-csak/auto-terminal-profile/compare/v8.3.1...HEAD)

auto-terminal-profile has been rewritten in Swift to improve performance and decrease permission prompts

### Added

- Shell completions

### Changed

- **BREAKING** Requires a Mac with Apple silicon running macOS 15 Sequoia or later

- **BREAKING** `config set` now uses `--dark` and `--light` options instead of positional arguments:

  ```diff
  - config set dark <profile>
  + config set --dark <profile>
  ```

- Configuration has moved:

  ```diff
  - ~/Library/Preferences/auto-terminal-profile-nodejs/config.json
  + ~/Library/Application Support/auto-terminal-profile/config.json
  ```

### Removed

- **BREAKING** auto-terminal-profile is no longer distributed on npm. If you installed auto-terminal-profile with Homebrew, you are unaffected. If you installed with npm, run `npm uninstall --global auto-terminal-profile`, then [install with Homebrew](readme.md#homebrew).

### Fixed

- auto-terminal-profile now updates Terminal's startup profile, which should fix failed profile switches in certain circumstances

## [8.3.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v8.2.2...v8.3.0) – 2026-10-19

### Added

- Update the profile on watch start

### Fixed

- Unhandled error during profile update
- Watcher process left running after `watch` is stopped
- `watch` not updating profile when run as child process of Terminal.app

## [8.2.2](https://github.com/patrik-csak/auto-terminal-profile/compare/v8.2.1...v8.2.2) – 2026-10-10

### Fixed

- Crash on unhandled error during profile update

## [8.2.1](https://github.com/patrik-csak/auto-terminal-profile/compare/v8.2.0...v8.2.1) – 2026-10-04

### Fixed

- Homebrew install

## [8.2.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v8.1.0...v8.2.0) – 2026-10-04

### Added

- Support for Node.js v26

## [8.1.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v8.0.0...v8.1.0) – 2026-06-20

### Added

- `watch` command so that the Homebrew formula doesn't need to depend on [cormacrelf/dark-notify](https://github.com/cormacrelf/dark-notify), which is a non-core formula

## [8.0.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v7.0.1...v8.0.0) – 2026-04-19

### Changed

- **BREAKING**: Update minimum supported Node.js version from 20 to 22
- Updated and removed dependencies

## [7.0.1](https://github.com/patrik-csak/auto-terminal-profile/compare/v7.0.0...v7.0.1) – 2025-11-17

### Changed

- Updated dependencies

## [7.0.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v6.0.0...v7.0.0) – 2025-09-21

### Changed

- **BREAKING**: auto-terminal-profile is now a Homebrew formula
  - To migrate from the npm package to the new Homebrew formula:
    1. Disable automatic switching:
       ```shell
       auto-terminal-profile disable
       ```
    1. Uninstall the auto-terminal-profile npm package:
       ```shell
       npm uninstall --global auto-terminal-profile
       ```
    1. Follow the new install and usage instructions in the [readme](readme.md)

## [6.0.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v5.0.0...v6.0.0) – 2025-05-27

### Added

- Support for Node.js v22–24

### Removed

- **BREAKING**: Support for Node.js versions before v20

## [5.0.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v4.0.0...v5.0.0) – 2024-11-27

### Changed

- **BREAKING**: `enable` and `set-(dark|light)-profile` now set the Terminal profile
- Updated dependencies

## [4.0.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v3.0.2...v4.0.0) – 2024-03-25

### Added

- Documentation explaining how to automatically update Terminal profile when opening Terminal

### Changed

- **BREAKING**: `update-profile` gets appearance mode from OS instead of from `DARKMODE` environment variable

## [3.0.2](https://github.com/patrik-csak/auto-terminal-profile/compare/v3.0.1...v3.0.2) – 2024-02-21

### Fixed

- Fix Terminal opening when closed

## [3.0.1](https://github.com/patrik-csak/auto-terminal-profile/compare/v3.0.0...v3.0.1) – 2024-02-20

### Fixed

- Fix broken post-install compilation step

## [3.0.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v2.1.0...v3.0.0) – 2024-02-19

### Changed

- **BREAKING**: `update-profile` gets appearance mode from `DARKMODE` environment variable instead of from OS

### Removed

- Support for Node.js versions before 18

### Fixed

- Fix issue causing `auto-terminal-profile` to silently fail on macOS Sonoma

## [2.1.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v2.0.0...v2.1.0) – 2023-07-04

### Changed

- Update dependencies

## [2.0.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v1.1.1...v2.0.0) – 2023-05-10

### Added

- Support for Node.js v20

### Removed

- **BREAKING**: Support for Node.js v14

## [1.1.1](https://github.com/patrik-csak/auto-terminal-profile/compare/v1.1.0...v1.1.1) – 2023-03-22

### Changed

- Update dependencies with security vulnerabilities

## [1.1.0](https://github.com/patrik-csak/auto-terminal-profile/compare/v1.0.1...v1.1.0) – 2023-03-15

### Added

- Update Terminal’s default profile on appearance mode switch so that Terminal will use the correct profile when opened after appearance mode switch.

## [1.0.1](https://github.com/patrik-csak/auto-terminal-profile/compare/v1.0.0...v1.0.1) – 2022-12-03

### Added

- Support for Node.js v18 and v19
- Changelog
