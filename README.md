# Pulso

Juego hiper-casual de un solo toque hecho en Flutter. Toca cuando el punto pase por la zona brillante.
Especificación: `../Nueva carpeta/Pulso_Flutter_Spec.md`.

## Ejecutar
```
flutter pub get
flutter run            # Android / iOS conectado
flutter run -d chrome  # navegador
flutter test           # pruebas de la lógica
```

## Estructura
- `lib/game/` lógica (`game_controller.dart`), dibujo (`game_painter.dart`), partículas, audio sintetizado, vibración
- `lib/meta/` guardado, racha diaria, misiones, tienda
- `lib/ui/` menú, game over, HUD, tienda, paneles de misiones/diario/descanso
- `lib/theme/palette.dart` colores y fuente Rubik (incluida en `assets/fonts`, funciona sin internet)
- `lib/future/extensions.dart` contratos para extensiones futuras (ranking en línea, anuncios, modos)
