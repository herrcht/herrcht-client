# 1. Valida e compila o release Linux
flutter analyze
flutter test
flutter build linux --release

# 2. Empacota o bundle gerado em build/linux/x64/release/bundle
mkdir -p dist
tar -czf dist/herrcht-client-*-linux-x64.tar.gz \
  -C build/linux/x64/release/bundle .