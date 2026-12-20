# Compila Pulso para Google Play con el código Dart OFUSCADO.
# Los símbolos para leer errores quedan en build/symbols (NO subirlos a ningún lado).
flutter clean
flutter pub get
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
Write-Host "Listo: build/app/outputs/bundle/release/app-release.aab"
