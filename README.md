# E2E Android con Maestro sobre Auxio

[![Maestro E2E Tests](https://github.com/maller993/maestro-auxio-e2e/actions/workflows/maestro.yml/badge.svg)](https://github.com/maller993/maestro-auxio-e2e/actions)

**María Aller** · QA Automation Engineer (SR) · [LinkedIn](https://www.linkedin.com/in/maria-aller/) · [aller.maru@gmail.com](mailto:aller.maru@gmail.com)

## Sobre este proyecto

Tests end-to-end de Android con [Maestro](https://maestro.dev/) sobre [Auxio](https://github.com/OxygenCobalt/Auxio), un reproductor de música open source (GPLv3).

Elegí Auxio porque funciona sin conexión, sin cuenta y sin servidores externos: los tests solo pueden fallar por la app o por el test, no por factores ajenos. Auxio es un proyecto de terceros y este repositorio no tiene relación con sus autores ni incluye su APK.

## Stack

| Herramienta | Rol |
| --- | --- |
| Maestro 2.12.1 | Framework de automatización E2E mobile |
| Emulador Android API 34 (Pixel 8) | Entorno de ejecución |
| adb | Preparación del emulador (carga de fixtures) |
| Bash | Scripts de preparación y ejecución de la suite |
| Auxio 4.1.5 | App bajo prueba |

## Flows cubiertos

| Flow | Qué verifica |
| --- | --- |
| `01-launch` | La app abre con datos limpios |
| `02-empty-state` | Usuario nuevo: pestañas Songs, Albums, Artists, Genres y Playlists, mensaje de biblioteca vacía y botón de fuentes |
| `03-music-sources-dialog` | El diálogo "Music sources" muestra sus elementos y al cancelar vuelve al estado anterior sin cambios |
| `04-music-sources-modes` | Con "No folders", Save está deshabilitado. Al elegir System, la sección de carpetas desaparece y Save se habilita. Al volver a File picker, todo se restaura |
| `05-load-music-system` | Carga de música en la biblioteca usando la fuente System |
| `06-library-tabs-without-metadata` | Las pestañas de la biblioteca con un archivo de audio sin metadatos |
| `07-playback-bar` | Estado de la barra de reproducción al reproducir |

## Estructura

```
maestro-auxio-e2e/
├── .maestro/
│   ├── subflows/                      # pasos reutilizables entre flows
│   ├── 01-launch.yaml
│   ├── 02-empty-state.yaml
│   ├── 03-music-sources-dialog.yaml
│   ├── 04-music-sources-modes.yaml
│   ├── 05-load-music-system.yaml
│   ├── 06-library-tabs-without-metadata.yaml
│   └── 07-playback-bar.yaml
├── fixtures/                          # audios de prueba con metadatos controlados
├── scripts/
│   ├── setup-emulator.sh              # deja en el emulador solo el fixture indicado
│   └── run-all.sh                     # corre todos los flows en orden
└── README.md
```

## Cómo correrlo

### Requisitos

- Java 17 o superior
- Maestro 2.12.1
- Android SDK Platform-Tools (`adb`)
- Emulador Android API 34 (Pixel 8)
- Auxio 4.1.5 instalado en el emulador (APK desde las releases del proyecto)

### Comandos

```bash
# Con el emulador encendido

# Toda la suite (prepara el emulador automáticamente según cada flow)
./scripts/run-all.sh

# Un flow suelto
maestro test .maestro/02-empty-state.yaml

# Preparar el emulador a mano con un fixture
./scripts/setup-emulator.sh no-metadata      # audio sin metadatos
./scripts/setup-emulator.sh full-metadata    # audio con metadatos completos
```

## Datos de prueba (fixtures)

Los flows que necesitan música no dependen de lo que haya en el emulador: usan archivos de audio propios, versionados en `fixtures/`, para que cada corrida parta exactamente del mismo estado.

| Fixture | Para qué sirve |
| --- | --- |
| `no-metadata.mp3` | Audio sin etiquetas, para verificar cómo Auxio muestra una canción sin título, artista ni álbum |
| `full-metadata.mp3` | Audio con metadatos completos, para el caso normal |

`scripts/setup-emulator.sh` deja en `/sdcard/Music` **únicamente** el fixture pedido: borra la música anterior, avisa a Android para que la saque de su índice, copia el archivo nuevo y lo indexa. Así un flow nunca ve restos del anterior.

### Cómo se asocia un fixture a un flow

Un flow declara el fixture que necesita con un comentario en una de sus primeras líneas:

```yaml
# fixture: no-metadata
```

`run-all.sh` lee ese comentario y prepara el emulador antes de correr el flow. Si la preparación falla, el flow se cuenta como fallido y la suite sigue con el siguiente.

## Decisiones de diseño

- **Estado limpio en cada flow:** todos arrancan con `clearState: true`, así ningún test depende del resultado de otro.
- **Textos visibles en vez de coordenadas:** los flows buscan elementos por el texto que ve el usuario, lo que los hace legibles y resistentes a cambios de layout.
- **Se prueba comportamiento, no solo presencia:** por ejemplo, el estado habilitado o deshabilitado de un botón según el contexto.
- **Fixtures reproducibles:** el entorno se prepara por script, no a mano, y el audio de prueba vive en el repo.
- **Ejecución secuencial:** los flows comparten un único emulador, así que `run-all.sh` los corre de a uno y en orden. Si uno falla, sigue con el resto e informa al final cuántos fallaron.
- **Límite conocido de Maestro:** no puede verificar que el audio suene. Los tests de reproducción validan el estado de la interfaz (título, botón de pausa, progreso).
- **Limitación del script:** `setup-emulator.sh` asume nombres de archivo sin espacios.

## Otros proyectos

- [playwright-api-testing](https://github.com/maller993/playwright-api-testing): tests de API REST con Playwright y TypeScript, con CI en GitHub Actions.
- [playwright-2fa-e2e](https://github.com/maller993/playwright-2fa-e2e): E2E web de un login con 2FA por email, leyendo el código desde un buzón real (Mailpit).
