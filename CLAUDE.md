# CLAUDE.md

## Project Overview

Ruboto 2 is a platform for developing Android apps using Ruby via JRuby. It provides CLI tools for generating, building, and managing Android projects written in Ruby instead of Java. Version 2.0.0.dev, MIT licensed.

This checkout follows the Largo fork (branch `largo-master`), which is ahead of `largo/master` with the modernization commits for JRuby 10, Temurin 25 and AGP 9.

## Toolchain

- JRuby 10.1.0.0 (Ruby 3.4 compat)
- Temurin 25.0.3+9.0 LTS
- Android Gradle Plugin 9.2.1
- Gradle 9.6.0
- Android SDK platform 36, build-tools 36.0.0
- minSdk 28, targetSdk 36

Versions are pinned in `.tool-versions` (asdf). The Gradle plugin version is set in `lib/ruboto/util/build.rb` (gen template).

## Key Commands

```bash
# Install dependencies
bundle install

# Build gem
rake gem

# Install gem locally
rake install

# Run tests
rake test

# Run specific test
rake test TEST=test/some_test.rb

# Lint
bundle exec rubocop
```

## Project Structure

- `bin/ruboto`: main CLI entry point
- `lib/ruboto/commands/base.rb`: CLI command definitions (the `main` gem DSL)
- `lib/ruboto/util/`: core utilities (`setup`, `update`, `build`, `verify`)
- `lib/ruboto/sdk_versions.rb`: Android API level mappings
- `lib/ruboto/version.rb`: `Ruboto::VERSION` plus `Ruboto::DEFAULT_JRUBY_VERSION`
- `assets/`: templates for generated Android apps (Java, Ruby, resources)
- `test/`: Minitest integration tests
- `test/activity/`: activity-specific tests (45 files)
- `rakelib/`: additional rake tasks (API generation, stdlib deps)
- `examples/`: example app archives (stale, see task list)

## Code Conventions

- Ruby version: 2.6+ target
- Indentation: 4 spaces
- Style: RuboCop enforced (see `.rubocop.yml` and `.rubocop_todo.yml`)
- Naming: snake_case for methods/files, CamelCase for classes
- Android naming: `*Activity`, `*Service`, `*BroadcastReceiver` suffixes
- Modules: `Ruboto::Util::Build`, `Ruboto::Util::Update`, `Ruboto::Util::Setup`, `Ruboto::Util::Verify`, `Ruboto::Commands::Base`

## Update path: Gradle vs Ant

`lib/ruboto/util/update.rb` has two code paths. `update_jruby` detects a Gradle project (presence of `build.gradle` or `settings.gradle`) and skips the legacy Ant surgery (`project.properties`, `dx.jar`, `reconfigure_jruby_libs`). On JRuby >= 9.4 the libs surgery is a no-op (PosixShim internals refactor broke it). The Gradle path just drops `jruby-core` and `jruby-stdlib` jars into `libs/`.

## Dependencies

- Runtime: `main` (~> 6.0), `rake` (>= 11.3, < 14), `rexml` (~> 3.2), `rubyzip` (>= 1.0, < 4)
- Dev/Test: `minitest`, `rubocop` + extensions

## Testing

- Framework: Minitest
- Test helper: `test/test_helper.rb` sets up temp dirs and bundles deps
- Matrix testing across Android API levels (current target: 36)
- Tests split into parts for CI parallelism (`TEST_PART=1of6` etc.)

Note: the test suite has not been re-validated against the JRuby 10 / AGP 9 stack yet (open task #16).

## CI

- `.travis.yml` is the historical CI; uses `openjdk17`, build-tools 36.0.0, API 35-36 matrix
- Travis is largely dead for OSS, migration to GitHub Actions is open (task #24)

## Verified workflow (end to end)

1. `ruboto gen app --package org.example.hello --name HelloApp`
2. `cd helloapp && gradle wrapper --gradle-version 9.6.0` (manual until task #12)
3. `ruboto gen jruby 10.1.0.0` (manual until task #13)
4. `./gradlew assembleDebug`

Produces `app/build/outputs/apk/debug/app-debug.apk` (~42 MB with stdlib).
