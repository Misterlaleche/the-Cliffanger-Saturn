# Continuar The Cliffanger / Edward Randy para Sega Saturn

Tienes un paquete autónomo de recuperación. Lee primero LEEME_PRIMERO.md,
RECOVERY_STATUS.json, R09_RECOVERY_CHECKPOINT.md y los inventarios bajo
recovery_r09/. Verifica MANIFEST_SHA256.json con verificar_paquete.py.

## Identidades que debes conservar

- Base completa realmente entregada: R08, commit publicado
  a687ad396d78c8fc5dd50f3ed2b84970feebbfcc.
- Control global de rendimiento: 808d2ea8141cf960d965a2dd16e493b5a01f7258.
- Referencia semántica R06: 9d0293255f759e2ef538429827c405714d16f093.
- El checkpoint R09 relata una compilación y pruebas previas cuyos archivos
  temporales se perdieron. No da por existente ni por validada una R09 completa
  en este paquete.
- Los archivos R09 recuperados que coincidan con su SHA antiguo recuperan esa
  identidad individual. Los fragmentos/transcripciones restantes no están
  integrados ni heredan la verificación antigua.

## Trabajo solicitado

1. Comprueba que las 47 entradas de repo/CHANGES_SHA256.json concuerdan con
   source/. Compila una copia con build_late_perf.py --disc, en salida nueva.
   Mantén los gates originales de fuente, memoria, recursos, ISO y CDDA.
2. Comprueba el inventario R09 recuperado. No sustituyas archivos completos por
   fragmentos parciales. Conserva el BIN R08 de reference_disc/ como referencia.
3. Recupera la apertura original: logo Data East, puntuaciones e introducción
   narrativa. Usa los archivos exactos rescatados cuando estén identificados;
   vuelve a capturar del ROM los estados/raster/audio que falten. El checkpoint
   conserva cronología, tamaños, hashes, límites de memoria y parámetros de
   audio. No simules los gráficos ni recortes la música para ocultar faltantes.
4. Corrige la visibilidad durante cambios de recursos: HUD/créditos deben quedar
   ocultos mientras se carga la siguiente fase. Al pulsar Start desde attract
   no deben mostrarse sprites antiguos con VRAM nueva. Comprueba la fuente del
   menú, la propiedad de las vistas y los tags que realmente se presentan.
5. Restablece las cuatro páginas de diagnóstico R09: rendimiento; RAW/caché/SDK;
   escena/vídeo; CPU 68000. Distingue peticiones gráficas de transferencias. Para
   BGON/PRISA/PRISB usa sombras de los últimos valores escritos, capturadas antes
   de ocultar el juego. X abre/cierra, izquierda/derecha navega y Y reinicia las
   estadísticas dentro del panel sin vaciar caché ni alterar la partida.
6. Mantén las siete fases y verifica recursos dentro del BIN real. Prueba
   apertura completa y salto, attract→Start→partida nueva, cambio F1→F2 y panel.
   Distingue esos tramos de una campaña continua completa F1→F7→créditos→regreso
   y nueva partida, que sigue siendo un criterio de cierre pendiente.
7. Conserva los doce audios R08. La apertura completa recuperada usaba una pista
   de audio adicional (física14); no cambies las rutas musicales de las fases
   para integrarla. Comprueba muestras, índices y rellenos en el disco final.
8. Una vez restaurada y verificada la presentación, continúa el rendimiento
   hacia53–55 estados nuevos/s mediante cuerpos nativos de lógica medidos.
   No atribuyas mejora a contadores nuevos ni a tiempos del anfitrión.

## Entrega y conservación

- Mantén separados código, pruebas nuevas, evidencia histórica y límites.
- Publica código/texto/checkpoints en la rama correspondiente del repositorio
  Misterlaleche/the-Cliffanger-Saturn; conserva privados ROM, BIOS y recursos
  derivados. No mezcles automáticamente con la rama principal.
- Guarda checkpoints de código y recursos durante el trabajo. No dejes como
  única copia una carpeta temporal.
- Entrega BIN/CUE y fuentes reproducibles con hashes, instrucciones y el alcance
  exacto de las pruebas. MODE y SAROO aceptan la imagen BIN/CUE de base; consulta
  device_format_audit.md antes de cambiar gaps, regiones o parámetros.
- No declares compatibilidad física ni velocidad objetivo sin haberla medido.
