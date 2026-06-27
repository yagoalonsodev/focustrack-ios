# FocusTrack — iOS

## Ecosistema FocusTrack

Plataforma full-stack de **gestión de inventario y stock**. Proyecto del ciclo **DAM** (La Salle Gràcia), desarrollado en equipo.

| Repositorio | Rol | Stack |
|-------------|-----|-------|
| [**focustrack**](https://github.com/yagoalonsodev/focustrack) | Índice y arquitectura | — |
| [**focustrack-api**](https://github.com/yagoalonsodev/focustrack-api) | Backend REST | Laravel 11, PHP, Sanctum |
| [**focustrack-ios**](https://github.com/yagoalonsodev/focustrack-ios) | App iOS | Swift, SwiftUI, MVVM |

> **Este repositorio:** cliente iOS nativo — pantallas de autenticación (login / registro) y home conectadas a la API.

## Descripción

App iOS de FocusTrack desarrollada con SwiftUI y patrón MVVM. Consume la API Laravel mediante `AuthService` y tokens Bearer almacenados tras el login.

## Stack

- Swift / SwiftUI
- MVVM (`ViewModels`, `Services`, `Models`)
- URLSession + JSON
- Xcode 15+

## Configuración

Edita la URL base de la API en `FocusTrack/FocusTrack/Utilities/APIConfig.swift`:

```swift
static let baseURL = "http://127.0.0.1:8000/api"
```

Usa la IP de tu Mac si pruebas en dispositivo físico.

## Arranque

1. Levanta **focustrack-api** en local.
2. Abre `FocusTrack/FocusTrack.xcodeproj` en Xcode.
3. Ejecuta en simulador o dispositivo.

## Autor

**Yago Alonso** — [GitHub](https://github.com/yagoalonsodev)
