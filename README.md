# FocusTrack — iOS

## Ecosistema FocusTrack (c0k0mesta)

Plataforma full-stack de **gestión de inventario y stock**. Proyecto del ciclo **DAM** (La Salle Gràcia).

| Repositorio | Rol | Stack |
|-------------|-----|-------|
| [**c0k0mesta**](https://github.com/yagoalonsodev/c0k0mesta) | Índice y arquitectura | — |
| [**c0k0mesta-api**](https://github.com/yagoalonsodev/c0k0mesta-api) | Backend REST | Laravel 11, PHP, Sanctum |
| [**c0k0mesta-ios**](https://github.com/yagoalonsodev/c0k0mesta-ios) | App iOS | Swift, SwiftUI, MVVM |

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

1. Levanta **c0k0mesta-api** en local.
2. Abre `FocusTrack/FocusTrack.xcodeproj` en Xcode.
3. Ejecuta en simulador o dispositivo.

## Autor

**Yago Alonso** — [GitHub](https://github.com/yagoalonsodev)
