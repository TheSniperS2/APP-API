# OpenRouter AI App

Aplicacion Flutter simple para consultar una IA mediante la API de
[OpenRouter](https://openrouter.ai/). Fue desarrollada como actividad practica
para consumir una API de IA desde una sola vista, con soporte de idioma en
espanol e ingles.

## Caracteristicas

- Campo para ingresar la API Key de OpenRouter.
- API Key censurada por defecto como contrasena.
- Boton de ojo para mostrar u ocultar la API Key.
- Campo de texto para escribir una pregunta o instruccion.
- Boton para enviar la consulta a la IA.
- Peticion `POST` a OpenRouter.
- Indicador de carga con el texto `Generando respuesta...`.
- Panel para mostrar la respuesta de la IA.
- Cambio de idioma entre espanol e ingles usando archivos `.arb`.
- Interfaz clara, simple y adaptable para celular o navegador web.

## Como Funciona

La app envia la pregunta escrita por el usuario al endpoint de chat completions
de OpenRouter:

```text
https://openrouter.ai/api/v1/chat/completions
```

El modelo configurado por defecto es:

```text
openrouter/free
```

Este router selecciona un modelo gratuito disponible en OpenRouter. La calidad,
velocidad y limites pueden variar segun la disponibilidad de modelos gratuitos.

## Requisitos

- Flutter instalado.
- Un dispositivo Android, emulador o navegador web.
- Una API Key de OpenRouter.

Para crear una API Key:

1. Entrar a https://openrouter.ai/
2. Crear una cuenta o iniciar sesion.
3. Ir a https://openrouter.ai/settings/keys
4. Crear una nueva API Key.
5. Copiarla y pegarla dentro de la app.

No publiques tu API Key en capturas, repositorios ni documentos.

## Instalacion

Clonar o descargar el proyecto y entrar a la carpeta:

```bash
cd openrouter_ai_app
```

Instalar dependencias:

```bash
flutter pub get
```

## Ejecutar la App

En navegador:

```bash
flutter run -d chrome
```

En Android conectado por USB:

```bash
flutter devices
flutter run -d <device-id>
```

Tambien se puede generar un APK:

```bash
flutter build apk
```

El archivo generado queda en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Idiomas

La internacionalizacion esta implementada con archivos `.arb`:

```text
lib/l10n/app_es.arb
lib/l10n/app_en.arb
```

Al cambiar el idioma, la app limpia la pregunta, la respuesta y los mensajes de
error para que las instrucciones se escriban en el idioma seleccionado. La API
Key se mantiene para no tener que volver a ingresarla.

## Pruebas

Analizar el proyecto:

```bash
flutter analyze
```

Ejecutar tests:

```bash
flutter test
```

## Estructura Principal

```text
lib/main.dart          Pantalla principal, logica de idioma y llamada a API
lib/l10n/              Archivos de traduccion .arb
test/widget_test.dart  Prueba basica de interfaz e idioma
```

## Notas

Esta app no guarda la API Key en disco. La clave solo se ingresa en el campo de
texto durante el uso de la aplicacion.
