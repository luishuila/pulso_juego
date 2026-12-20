# Publicar Pulso en Google Play

## Archivo para subir

`build/app/outputs/bundle/release/app-release.aab`

## Firma (keystore de subida)

| Dato | Valor |
|---|---|
| Keystore | `android/upload-keystore.jks` |
| Alias | `upload` |
| Algoritmo | RSA 2048 bits |
| Validez | 10 000 días (~27 años) |
| Contraseñas | En `android/key.properties` (no están en este archivo a propósito) |

Huellas del certificado (las piden Google y servicios como Firebase):

- **SHA1:** `BC:3F:D3:2B:69:5C:9D:0B:86:85:D9:B0:AF:C5:A5:27:AB:3B:4D:78`
- **SHA256:** `8E:F5:BB:71:5E:79:F5:8F:1D:3F:F6:E2:37:24:DD:C1:25:08:9C:37:AE:87:82:CE:8A:B9:49:10:44:C3:0D:49`

> ⚠️ **Copia de seguridad obligatoria:** guarda `android/upload-keystore.jks` y
> `android/key.properties` fuera del PC (gestor de contraseñas, USB, nube privada).
> Si los pierdes, no podrás subir actualizaciones hasta que Google restablezca la clave de subida.
> Git los ignora, así que **no** están en el repositorio.

## Cómo está configurada la firma

`android/app/build.gradle.kts` lee `android/key.properties` y firma el build `release`
con la keystore de subida. Formato de `key.properties`:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=../upload-keystore.jks
```

## Compilar

```powershell
.\build_release.ps1
```

Equivale a:

```powershell
flutter clean
flutter pub get
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Los símbolos de depuración quedan en `build/symbols`. Guárdalos por cada versión que subas
(sirven para leer errores del código ofuscado) y no los publiques.

## Subir a Play Console

1. Crear la app en [Play Console](https://play.google.com/console).
2. Ir a una pista (prueba interna, cerrada o producción) y crear una versión.
3. Aceptar la **firma de apps de Google Play**: Google guarda la clave final y la tuya queda como clave de subida.
4. Subir `app-release.aab`.

## Datos de la app

- **ID de aplicación:** `com.pulsogame.app`. No se puede cambiar después de publicar. (`com.pulso.pulso` estaba ocupado; el `namespace` interno de Kotlin sigue siendo `com.pulso.pulso`, eso no importa a Play.)
- **Versión actual:** `1.0.0+1` (en `pubspec.yaml`).

## Para cada actualización

1. Subir la versión en `pubspec.yaml`. El número tras `+` (versionCode) debe ser siempre mayor que el anterior.
   Ejemplo: `1.0.0+1` → `1.0.1+2`.
2. Ejecutar `.\build_release.ps1`.
3. Subir el nuevo `.aab` en Play Console.
