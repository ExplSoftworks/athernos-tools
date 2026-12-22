# Athernos Tools para Windows (portable)

Paquete portable de **Athernos Tools** (motor LuaTools 1.3.4) con interfaz
grafica propia en PowerShell/WinForms, extraccion automatica y lanzador sin
las variables de proxy heredadas.

> Solo para juegos de un jugador / offline. Las funciones online validadas por
> servidor (multijugador, logros online, backend oficial) no se pueden falsear
> desde el cliente.

## Contenido

| Ruta | Que es |
|---|---|
| `AthernosTools.cmd` | Doble clic: abre la interfaz grafica de Athernos Tools |
| `AthernosTools-GUI.ps1` | Interfaz grafica (instalar/reparar, abrir, abrir carpeta; estado de .NET) y cambio de titulo de ventana |
| `AthernosTools/AthernosTools.exe` | Motor extraido (por dentro usa el binario LuaTools 1.3.4); se crea con `install.ps1` |
| `install.ps1` | Extrae Athernos Tools portable en `.\AthernosTools\` y renombra el lanzador visible |
| `Launch-AthernosTools.ps1` | Lanzador de consola alternativo; limpia proxies y cambia el titulo a Athernos Tools |
| `dist/AthernosTools-win-Portable.zip` | Release portable del motor (80 archivos) |
| `.github/workflows/release.yml` | Workflow que adjunta el paquete a una Release de GitHub al empujar un tag `v*` |

## Requisitos

- Windows 10/11 x64
- **.NET 8 Desktop Runtime (x64)** para el motor
- PowerShell 5.1 o superior

## Uso rapido

```powershell
# 1. Extraer Athernos Tools portable (crea .\AthernosTools\)
powershell -ExecutionPolicy Bypass -File .\install.ps1

# 2. Abrir la interfaz grafica (o doble clic en AthernosTools.cmd)
powershell -ExecutionPolicy Bypass -File .\AthernosTools-GUI.ps1

# Alternativa por consola
powershell -ExecutionPolicy Bypass -File .\Launch-AthernosTools.ps1
```

La interfaz permite instalar/reparar el motor, abrir Athernos Tools, abrir la
carpeta de instalacion y ver si falta .NET 8 Desktop Runtime. Mientras el motor
esta abierto, la interfaz cambia el titulo de su ventana a **Athernos Tools**.

## Notas

- El repo **no** incluye los `.lua` de juegos, backups de la raiz de Steam ni
  binarios propietarios de Steam.
- El motor portable LuaTools 1.3.4 es software de sus autores; este repo lo
  distribuye sin modificar bajo el nombre Athernos Tools junto con la interfaz y
  los scripts de lanzamiento/instalacion.
- Los nombres internos del motor (`current\LuaTools.exe`, `Update.exe`) se
  conservan porque el bootstrap de Velopack los busca por ese nombre exacto.

## Contribuidores

- **ExplSoftworks** (@ExplSoftworks) — creador y mantenedor.
- **DeepSeek** (@deepseek) — colaboracion en desarrollo y revision.

Ver `CONTRIBUTORS.md`.

## Release en GitHub

```bash
git tag v1.0.2
git push origin v1.0.2
```

El workflow `release.yml` empaqueta `AthernosTools-portable-win-x64.zip` y lo
adjunta a la Release.
