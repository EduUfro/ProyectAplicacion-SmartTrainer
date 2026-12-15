# SmartFit — base de migración Flutter

Versión inicial basada en el ZIP de Figma Make. No es una reproducción exacta ni una migración completa. No se ha compilado porque Flutter SDK no está instalado en el entorno de generación.

En una terminal con Flutter SDK instalado, dentro de esta carpeta:

```
flutter create --platforms=android .
flutter pub get
flutter analyze
flutter run
```

Si flutter create modifica pubspec.yaml, restaura el pubspec.yaml entregado antes de flutter pub get. Abre la carpeta en Android Studio. Usa un dispositivo o emulador Android.

Incluye catálogo original, navegación, perfil local, registro semanal, objetivos y peso, rutinas predefinidas, historial básico y carreras. El cuerpo es un icono provisional, no el SVG original. Pendientes: paridad visual, calendario gráfico, edición individual de rutina, métricas originales completas, animaciones, autenticación real, smartwatch y backend. Los datos nuevos se guardan localmente; no se copian registros de demostración del original. La tipografía Google Fonts puede requerir red en el primer uso. No se ha verificado la ejecución.
