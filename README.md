<p align="center">
  <img src="logo.png" alt="Centinela Suite" width="200">
</p>

<h1 align="center">Centinela Suite</h1>

Suite completa para jugar banda y mazmorra: avisos de jefes con voz, una interfaz nueva para todo el juego, marcos de banda y medidor. Todo se maneja desde un solo centro de control, con perfiles y modo edición.

![versión](https://img.shields.io/badge/versión-6.7.0-blue) ![WoW](https://img.shields.io/badge/WoW-3.3.5a-orange) ![idioma](https://img.shields.io/badge/idioma-español-green)

> [!NOTE]
> **[Descargar la versión 6.7.0](https://github.com/kiljaiden/CentinelaSuite/releases/latest)**

<p align="center">
  <img src="captura.png" alt="Centinela Suite en el juego" width="900">
</p>

## Funciones

### Centro de control

- Todas las opciones en una ventana con buscador.
- Perfiles que se guardan, se exportan y se importan como texto.
- Modo edición: mueve cualquier marco arrastrándolo.
- Instalador corto para empezar con un perfil ya preparado.
- Registro de errores listo para copiar.

### Boss Mods

- Avisos y temporizadores para jefes de Clásico, The Burning Crusade y Wrath of the Lich King.
- Dos voces en español para los avisos y la cuenta atrás, una de hombre y otra de mujer. Se eligen en Opciones > Voces.
- Círculos sobre la cabeza de los jugadores marcados, con icono y tiempo.
- Adds del encuentro dentro de los marcos de jefe: vida, marca y cuánta gente los tiene de objetivo.
- Barra central con los recursos especiales de cada jefe.
- Registro de fallos: daño evitable, muertes en orden y resumen al terminar.
- Cuenta atrás de pull y descanso, que también ven quienes usan DBM.

### Interfaz

- Barras de acción, marcos de unidad, placas, minimapa, mapa y bolsas.
- Personaje, libro de hechizos, talentos, profesiones, buscador de grupos, logros y social.
- Tres diseños: Dragonflight, Retail y Clásico de Blizzard.
- Inspección propia con pestañas de personaje, talentos, comparar y JcJ.
- Buzón con tarjetas, agenda de destinatarios y aviso de cartas que van a caducar.
- Comercio en dos columnas, con aviso si cambian la oferta e historial.

### Marcos de banda

- 20 indicadores que colocas donde quieras, cada uno con su lista de estados por prioridad.
- Unos 45 estados: vida, amenaza, alcance, perjuicios disipables, tus sanaciones en el tiempo y más.
- Perjuicios de banda por instancia y lista propia.
- Disposición distinta para grupo, 10, 25 y 40 jugadores.
- Clics para lanzar hechizos y modo de prueba.

### Medidor

- Daño, sanación y más, con gráfico, ficha propia e informe.
- Funciona solo o dentro de la suite.

## Comandos

| Comando | Qué hace |
|---|---|
| `/cen`, `/centinela` | Abre el centro de control |
| `/cen editar` | Modo edición: mover los marcos |
| `/cen perfiles` | Abre los perfiles |
| `/cen ajustes` | Abre los ajustes de la suite |
| `/cen instalar` | Vuelve a abrir el instalador |
| `/cen minimapa` | Muestra u oculta el botón del minimapa |
| `/cen errores` | Enseña los errores registrados |
| `/cen version` | Versión y estado de cada pieza |
| `/cen ayuda` | Lista de órdenes |
| `/cen jefes <id>` | Opciones de Boss Mods o de un jefe |
| `/pull N`, `/cen pull N` | Cuenta atrás de pull en segundos |
| `/descanso N`, `/cen descanso N` | Descanso en minutos |
| `/cpull`, `/cdescanso` | Lo mismo si otro addon ya usa /pull |
| `/cen prueba` | Prueba los avisos y barras |
| `/cen parar` | Detiene todos los temporizadores |
| `/cen fallos` | Resumen de fallos del encuentro |
| `/cen banda`, `/cbanda` | Marcos de banda |
| `/cbanda prueba 25` | Modo de prueba (10, 25 o 40) |
| `/cbanda mover` | Mueve los marcos de banda |
| `/finder` | Buscador de grupos |
| `/comercios` | Historial de comercios |
| `/logros` | Ventana de logros |
| `/social` | Ventana social |
| `/medidor` | Medidor (opciones, reset, nueva, grafico, yo, informe) |

## Instalación

1. Descarga el ZIP de la [última versión](https://github.com/kiljaiden/CentinelaSuite/releases/latest) y descomprímelo.
2. Copia estas carpetas en `World of Warcraft/Interface/AddOns`:
   - `Centinela`
   - `Centinela_BossMods`
   - `Centinela_UI`
   - `Centinela_UIOpciones`
   - `Centinela_Banda`
   - `Centinela_DamageMeter`
   - `!Centinela_Errores`
3. Reinicia el juego y activa el addon en la pantalla de personajes.

## Más addons de la Comunidad Wargames

Cada addon es independiente y funciona por separado.

[Arsenal BiS](https://github.com/kiljaiden/ArsenalBiS) · [Casa de Subastas](https://github.com/kiljaiden/CasaDeSubastas) · [Raid Roll Remix](https://github.com/kiljaiden/RaidRollRemix) · [RaiderPoints](https://github.com/kiljaiden/RaiderPoints) · [Campañas de Guerra](https://github.com/kiljaiden/Campanasdeguerrra)

Todos los addons están en el [perfil de KilJaiden](https://github.com/kiljaiden).

## Licencia

Las partes propias de Don Arequipa, el nombre Centinela y sus logos tienen todos los derechos reservados. **Centinela_UI** conserva la licencia MIT de DragonUI y las licencias de las demás piezas que incluye.

Texto completo en [LICENCIA.txt](LICENCIA.txt).

## Créditos

- Centinela_UI parte de **DragonUI**, de NeticSoul y colaboradores (MIT). Incluye piezas de otros autores, alguna con licencia GPL-2.0; sus avisos van dentro del addon.
- Los marcos de banda siguen las ideas de Grid2, con código propio.
- La voz de hombre es la del autor, recreada con inteligencia artificial (Chatterbox, MIT). La de mujer es una voz sintética de Kokoro-82M (Apache 2.0).

---

**Creado por Don Arequipa** (KilJaiden), líder de la Comunidad Wargames. [Canal de YouTube](https://www.youtube.com/@Comunidad-Wargames)

<sub>Proyecto de fans, no oficial. World of Warcraft pertenece a Blizzard Entertainment.</sub>
