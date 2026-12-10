#!/bin/bash
set -e
dart run tool/sync_l10n.dart
flutter gen-l10n