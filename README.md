# Ruboto 2

Ruboto 2 is a redesign based on a modern Android Gradle workflow.
JRuby and the Ruboto components integrate into the standard gradle tooling used
by regular Android projects.

## Modernization notes (2.0.0.dev)

The 2.x line targets a current Android toolchain. If you remember the old
Ant + JRuby 1.7 days, almost everything below is different.

  * JRuby 10.1.0.0 (was JRuby 1.7 / 9.x)
  * Temurin 25.0.3+9.0 LTS (was JDK 7 / 8)
  * Android Gradle Plugin 9.2.1 (Ant is gone)
  * Gradle 9.6.0
  * compileSdk / targetSdk 36, build-tools 36.0.0, minSdk 28
  * AGP 9 rejects `<uses-sdk>` in `AndroidManifest.xml`. SDK levels live in
    `defaultConfig` in `app/build.gradle` now.
  * `ruboto gen app` generates a Gradle project. No more Ant `build.xml`.

Two rough edges to know about while the dust settles:

  * `ruboto gen app` does not yet drop a gradle wrapper into the project.
    After running it, `cd` into the app and run
    `gradle wrapper --gradle-version 9.6.0` once. Tracked in issue #12.
  * `ruboto gen app --with-jruby` does not auto-invoke `update_jruby`.
    Run `ruboto gen jruby <version>` separately after gen. Tracked in
    issue #13.

## Prerequisites

  * Temurin 25 (or any JDK 25 build). `java -version` should say 25.
  * Android SDK with platform 36 and build-tools 36.0.0 installed.
    `ANDROID_HOME` (or `ANDROID_SDK_ROOT`) pointing at it.
  * Gradle 9.6.0 on your `PATH` (only needed once, to bootstrap the wrapper).
  * JRuby 10.1.0.0. A `.ruby-version` containing `jruby-10.1.0.0` is the
    easiest way if you use a Ruby version manager.

## Starting a new Ruboto project

Generate the project with `ruboto gen app`:

```bash
ruboto gen app --package com.example.hello --name Hello --target android-36
```

This lays down a Gradle project under `./Hello` with the Ruboto runtime
wired in. Then bootstrap the gradle wrapper (see caveat above):

```bash
cd Hello
gradle wrapper --gradle-version 9.6.0
```

Pull in JRuby. Pick the version you want:

```bash
ruboto gen jruby 10.1.0.0
```

Build and install:

```bash
./gradlew assembleDebug
./gradlew installDebug
```

That should put a `Hello` app on a connected device or emulator running
Android 9 (API 28) or newer.

### Using `gems.rb` for app dependencies

Add an `app/gems.rb` for the gems your app needs at runtime:

```ruby
source 'https://rubygems.org/'

gem 'activerecord', '~>7.0'
gem 'activerecord-jdbc-adapter', '~>70.1'
gem 'sqldroid', '~>1.0'
```

Then bundle them into the app:

```bash
bundle exec rake bundle
```

### Adding extra activities

```bash
bundle exec ruboto gen class Activity --name StartupActivity
```

Declare the new activity and the Ruboto components in
`app/src/main/AndroidManifest.xml`:

```xml
<activity android:name='StartupActivity' android:exported='true'>
    <intent-filter>
        <action android:name='android.intent.action.MAIN' />
        <category android:name='android.intent.category.LAUNCHER' />
        <action android:name='android.intent.action.VIEW' />
    </intent-filter>
</activity>

<activity android:name='org.ruboto.RubotoActivity' />
<activity android:name='org.ruboto.RubotoDialog'
    android:theme='@android:style/Theme.Dialog' />
<service
    android:name='org.ruboto.RubotoService'
    android:exported='false' />
<activity
    android:name='org.ruboto.SplashActivity'
    android:configChanges='orientation|screenSize'
    android:exported='false'
    android:noHistory='true' />
```

Do NOT add a `<uses-sdk>` element. AGP 9 refuses to build if you do.
Put `minSdkVersion`, `targetSdkVersion` and `compileSdkVersion` in
`app/build.gradle` under `defaultConfig` instead.

Resync gradle after manifest changes if your IDE caches it.

## Updating app gems

Edit `app/gems.rb` (or `app/Gemfile`) and run:

```bash
bundle exec rake bundle
```

## Adding Ruboto to an existing Android Studio project

HOWTO missing.  Pull requests welcome!

# Ruboto 1.x

Looking for Ruboto 1.x?  Switch to the [ruboto_1.x](https://github.com/ruboto/ruboto/tree/ruboto_1.x) branch.
