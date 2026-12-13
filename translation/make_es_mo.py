# Genera txt/es.mo (gettext) con la traducción española de OpenSoldat.
# Las cadenas originales se extraen de _() en el código fuente.
import struct, os

T = {
'   Settings      : change% (present/default)': '   Ajustes       : cambio% (actual/por defecto)',
' %': ' %',
'% = Accuracy': '% = Precisión',
'%s is muted': '%s está silenciado',
'%s is unmuted': '%s ya no está silenciado',
'%s wins': '%s gana',
'(Updated every 10 seconds)': '(Se actualiza cada 10 segundos)',
'0 Player': '0 Jugador',
'Acc.': 'Prec.',
'Alpha': 'Alfa',
'Alpha Team': 'Equipo Alfa',
'Alpha team wins': 'Gana el equipo Alfa',
'Ammo': 'Munición',
'Ban': 'Banear',
'Berserker': 'Berserker',
'Bink': 'Bink',
'Bravo': 'Bravo',
'Bravo Team': 'Equipo Bravo',
'Bravo team wins': 'Gana el equipo Bravo',
'Can be thrown by holding throw weapon button': 'Se puede lanzar manteniendo el botón de lanzar arma',
'Change map': 'Cambiar mapa',
'Change team': 'Cambiar de equipo',
'Charlie': 'Charlie',
'Charlie Team': 'Equipo Charlie',
'Charlie team wins': 'Gana el equipo Charlie',
'Connection problem': 'Problema de conexión',
'Connection timed out.': 'La conexión ha caducado.',
'Connection timeout': 'Tiempo de conexión agotado',
'Copied chat contents to clipboard': 'Chat copiado al portapapeles',
'Could not find setup.sif. Loading default interface instead.': 'No se encontró setup.sif. Se carga la interfaz por defecto.',
'Could not initialize PhysFS. Try to reinstall the game.': 'No se pudo inicializar PhysFS. Reinstala el juego.',
'Could not initialize Steam API. Try to run the game directly through Steam': 'No se pudo inicializar la API de Steam. Ejecuta el juego desde Steam',
'Could not load base game archive (game directory).': 'No se pudo cargar el archivo base del juego (directorio).',
'Could not load base game archive (soldat.smod). Try to reinstall the game.': 'No se pudo cargar el archivo base (soldat.smod). Reinstala el juego.',
'Could not load map: ': 'No se pudo cargar el mapa: ',
'Damage': 'Daño',
'Deaths:': 'Muertes:',
'Default keys (shown for first 3 game runs)': 'Teclas por defecto (se muestran las 3 primeras partidas)',
'Delay': 'Retardo',
'Delta': 'Delta',
'Delta Team': 'Equipo Delta',
'Delta team wins': 'Gana el equipo Delta',
'Demo stopped': 'Demo detenida',
'ESC - return to game': 'ESC - volver al juego',
'End of round...': 'Fin de la ronda...',
'Exit to menu': 'Salir al menú',
'F12 - Yes   F11 - No': 'F12 - Sí   F11 - No',
'Failed copying chat to clipboard: %s': 'Error al copiar el chat: %s',
'Failed to load demo file: ': 'Error al cargar la demo: ',
'Failed to save screenshot on Steam': 'Error al guardar la captura en Steam',
'Flame God': 'Dios de las llamas',
'Following': 'Siguiendo',
'Free Camera': 'Cámara libre',
'Game paused': 'Juego en pausa',
'Graphics restart': 'Reinicio de gráficos',
'HS = Headshots': 'HS = Tiros a la cabeza',
'Hits:': 'Impactos:',
'Hold fire to shoot, inaccurate while moving': 'Mantén fuego para disparar, impreciso en movimiento',
'Hold fire to shoot, while crouching or prone': 'Mantén fuego para disparar, agachado o tumbado',
"Idle kick (didn't move mouse for > 3 minutes)": 'Expulsión por inactividad (sin mover el ratón > 3 minutos)',
'Inh. Speed': 'Vel. heredada',
'Initializing': 'Inicializando',
"It's a tie": 'Empate',
'Kick': 'Expulsar',
'Kick player': 'Expulsar jugador',
'Kills (HS):': 'Bajas (HS):',
'Kills:': 'Bajas:',
'Loading': 'Cargando',
'Loading Weapon Names from': 'Cargando nombres de armas desde',
'Map': 'Mapa',
'No map has been voted': 'No se ha votado ningún mapa',
'One of the fonts cannot be found. Please check your installation directory.': 'Falta una fuente. Revisa el directorio de instalación.',
'Ping:': 'Ping:',
'Player': 'Jugador',
'Players': 'Jugadores',
'Playing demo': 'Reproduciendo demo',
'Points:': 'Puntos:',
'Predator': 'Depredador',
'Press ESC to quit the game': 'Pulsa ESC para salir del juego',
'Press F4 to Save Screen Cap': 'Pulsa F4 para guardar la captura',
'Press F5 to Cancel': 'Pulsa F5 para cancelar',
'Press F5 to View Screen Cap': 'Pulsa F5 para ver la captura',
'Primary Weapon:': 'Arma principal:',
'Push': 'Empuje',
'Rate': 'Cadencia',
'Reason:': 'Motivo:',
'Recoil': 'Retroceso',
'Recording demo:': 'Grabando demo:',
'Reload': 'Recarga',
'Respawn in... %s': 'Reapareces en... %s',
'Secondary Weapon:': 'Arma secundaria:',
'Select': 'Seleccionar',
'Select Team:': 'Elige equipo:',
'Sensitivity:': 'Sensibilidad:',
'Server Redirect': 'Redirección de servidor',
'Server Website': 'Web del servidor',
'Shots:': 'Disparos:',
'Sniper Line disabled on this server': 'Línea de francotirador desactivada en este servidor',
'Spectator': 'Espectador',
'Speed': 'Velocidad',
'Spread': 'Dispersión',
'Style': 'Estilo',
'Succesfully saved screenshot on Steam': 'Captura guardada en Steam',
'The provided file is not valid: ': 'El archivo no es válido: ',
'Time': 'Tiempo',
'Time Left:': 'Tiempo restante:',
'Type reason for vote:': 'Motivo de la votación:',
'Voter:': 'Votante:',
'Weapon:': 'Arma:',
'Weapons Mod': 'Mod de armas',
'Weapons menu active': 'Menú de armas activo',
'Weapons menu disabled': 'Menú de armas desactivado',
'Welcome to OpenSoldat': 'Bienvenido a OpenSoldat',
'You have survived': 'Has sobrevivido',
'You have voted on %s': 'Has votado por %s',
'You have voted to kick': 'Has votado expulsar',
'You have voted to kick %s': 'Has votado expulsar a %s',
'[A]/[D] move left/right': '[A]/[D] moverse izquierda/derecha',
'[Left Mouse] fire!': '[Ratón izq.] ¡fuego!',
'[Q] change weapon / [F] throw weapon': '[Q] cambiar arma / [F] lanzar arma',
'[R] reloads weapon': '[R] recargar arma',
'[Right Mouse] jet boots': '[Ratón der.] botas cohete',
'[T] chat / [Y] team chat': '[T] chat / [Y] chat de equipo',
'[W]/[S]/[X] jump / crouch / lie down': '[W]/[S]/[X] saltar / agacharse / tumbarse',
'from the game': 'de la partida',
'hold [E] to toss grenade': 'mantén [E] para lanzar granada',
'minutes': 'minutos',
'players left': 'jugadores restantes',
'seconds': 'segundos',
'team players left': 'jugadores del equipo restantes',
}

def write_mo(path, messages):
    keys = sorted(messages.keys())
    offsets = []
    data = b''
    for k in keys:
        offsets.append((len(data), len(k.encode('utf-8'))))
        data += k.encode('utf-8') + b'\x00'
    value_offsets = []
    for k in keys:
        v = messages[k].encode('utf-8')
        value_offsets.append((len(data), len(v)))
        data += v + b'\x00'
    n = len(keys)
    # Tabla hash obligatoria: el TMOFile de FreePascal hace
    # 'AHash mod HashTableSize' sin comprobar cero, y un .mo sin tabla
    # (HashTableSize=0, válido en GNU gettext) provoca EDivByZero al
    # arrancar. Hash PJW de gettext/FPC (objpas Hash) y sondeo abierto
    # idéntico al de TMOFile.Translate.
    def pjw(s):
        h = 0
        for b in s.encode('utf-8'):
            h = ((h << 4) + b) & 0xffffffff
            g = h & 0xf0000000
            if g:
                h ^= g >> 24
                h ^= g
        return h if h else 0xffffffff
    def is_prime(x):
        i = 2
        while i * i <= x:
            if x % i == 0:
                return False
            i += 1
        return True
    hash_size = max(3, (n * 4) // 3)
    while not is_prime(hash_size):
        hash_size += 1
    hash_table = [0] * hash_size
    for idx, k in enumerate(keys):
        h = pjw(k)
        pos = h % hash_size
        incr = 1 + (h % (hash_size - 2))
        while hash_table[pos] != 0:
            pos = pos - (hash_size - incr) if pos >= hash_size - incr else pos + incr
        hash_table[pos] = idx + 1
    key_start = 28
    value_start = key_start + n * 8
    hash_start = value_start + n * 8
    data_start = hash_start + hash_size * 4
    out = struct.pack('IIIIIII', 0x950412de, 0, n, key_start, value_start,
                      hash_size, hash_start)
    for off, ln in offsets:
        out += struct.pack('II', ln, data_start + off)
    for off, ln in value_offsets:
        out += struct.pack('II', ln, data_start + off)
    for entry in hash_table:
        out += struct.pack('I', entry)
    out += data
    with open(path, 'wb') as f:
        f.write(out)

if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__))
    write_mo(os.path.join(here, 'es.mo'), T)
    # también .po legible para quien quiera corregirla
    with open(os.path.join(here, 'es.po'), 'w', encoding='utf-8') as f:
        for k in sorted(T):
            f.write('msgid "%s"\nmsgstr "%s"\n\n' % (k.replace('"','\\"'), T[k].replace('"','\\"')))
    print(len(T), 'cadenas')
