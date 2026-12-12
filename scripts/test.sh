#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/Test.app/Contents/{MacOS,Resources}
ditto AoAo/Characters build/Test.app/Contents/Resources/Characters
sed -e "/^@main/d" -e "s/private let defaults = UserDefaults.standard/private let defaults = UserDefaults(suiteName:\"local.aoao.tests\")!/" AoAo/App.swift >build/TestApp.swift
cat scripts/BedChecks.inc >>build/TestApp.swift
swiftc -swift-version 6 -module-cache-path "$PWD/build/cache" AoAo/Pet.swift build/TestApp.swift scripts/PetTests.swift -o build/Test.app/Contents/MacOS/Test
build/Test.app/Contents/MacOS/Test
