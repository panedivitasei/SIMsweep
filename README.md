# SIMsweep

iOS sometimes keeps showing a SIM or eSIM entry after it has been removed, usually as `Used as "..."` with `No SIM`. SIMsweep allows you to hide SIM entries you're not using. 

## Usage

Open **Settings > General > SIMsweep** to hide your SIM entries.

SIMsweep only hides entries. It does not delete an eSIM, delete an entry, turn off a line or change your cellular settings.

## Install

Add this source to Sileo:

https://panedivitasei.github.io/repo/

## Compatibility

- Requires iOS 18.0 or later
- Tested on iOS 18.2.1 with Dopamine
- Packages available for rootless and roothide

## Building

Requires [Theos](https://theos.dev) and Xcode.

    make package FINALPACKAGE=1

For roothide, use [roothide/theos](https://github.com/roothide/theos):

    make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=roothide

