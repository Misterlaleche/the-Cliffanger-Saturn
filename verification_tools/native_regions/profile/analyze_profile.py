#!/usr/bin/env python3
"""Summarize disjoint routes and exact code-region host counts; never infer ms."""
import argparse
import collections
import csv
import json
from pathlib import Path

REGIONS={
 'objects':[(0x60510,0x60608),(0x60640,0x60736),(0x6074a,0x60940),(0x60968,0x60aac),(0x60aec,0x60b88),(0x60ba8,0x60d92)],
 'movement_subset':[(0x6090a,0x60940),(0x60968,0x60aac),(0x60aec,0x60b88),(0x60ba8,0x60d92)],
 'graphics':[(0x9ae6,0x9b48)],
 'geometry':[(0x2902,0x2f1a)]}
def table(p):return list(csv.DictReader(p.open(),delimiter='\t'))
def counter(rows,keys,value):
    c=collections.Counter()
    for r in rows:c['/'.join(r[k] for k in keys)]+=int(r[value])
    return dict(c)
def main():
    p=argparse.ArgumentParser();p.add_argument('--results',required=True,type=Path);a=p.parse_args()
    result={'format':'cliffanger-current-host-residual-analysis-v1','scope':'Event counts and guest cycles only; no time shares or native milliseconds inferred.','code_regions':{k:[[hex(lo),hex(hi)] for lo,hi in v] for k,v in REGIONS.items()},'phases':{}}
    for phase in [5,6,7]:
        d=a.results/f'f{phase}';validation=json.loads((d/'validation.json').read_text());assert validation['passed']
        routes=table(d/'profile.routes.tsv');pcs=table(d/'profile.generic_pcs.tsv');outer=table(d/'profile.route_pcs.tsv')
        extras=json.loads((d/'profile.summary.json').read_text())['extras']
        named={}
        for name,ranges in REGIONS.items():
            rr=[r for r in pcs if any(lo<=int(r['pc'],16)<hi for lo,hi in ranges)]
            counts={k:sum(int(r[k]) for r in rr) for k in ['calls','single_retired','declined','delegated','single_guest_cycles']}
            counts['distinct_retired_pcs']=sum(int(r['single_retired'])>0 for r in rr)
            counts['share_of_generic_single_retirements_pct']=100*counts['single_retired']/extras['generic_single_retirements']
            named[name]=counts
        for row in table(d/'profile.region_decode.tsv'):
            named[row['code_region']]['decode_fetch']={k:int(v) for k,v in row.items() if k!='code_region'}
        for name in REGIONS:
            named[name]['observed_generic_accesses']=counter([r for r in table(d/'profile.region_accesses.tsv') if r['code_region']==name],['intent','address_region'],'requests')
        requested=extras['execute_requested_guest_cycles'];charged=sum(int(r['guest_charge_exclusive']) for r in routes)
        result['phases'][str(phase)]={
          'validated_joined_states':validation['joined_states'],'measured_jobs':600,
          'guest_cycles_requested':requested,'guest_charge_exclusive_sum':charged,
          'cycle_balance_delta':charged-requested,'extras':extras,'regions':named,
          'routes':{r['route']:{k:int(v) for k,v in r.items() if k!='route'} for r in routes},
          'observed_access_requests':counter(table(d/'profile.accesses.tsv'),['intent','region'],'requests'),
          'fetch_words_by_owner':counter(table(d/'profile.fetches.tsv'),['owner'],'requests'),
          'ea_resolution_calls':sum(int(r['calls']) for r in table(d/'profile.decode.tsv')),
          'ea_resolution_declines':sum(int(r['calls']) for r in table(d/'profile.decode.tsv') if r['succeeded']=='0'),
          'top_outer_dispatch_pcs_by_guest_charge':sorted([r for r in outer if r['route']=='outer_dispatch'],key=lambda r:int(r['guest_charge_inclusive']),reverse=True)[:30]}
    (a.results/'analysis.json').write_text(json.dumps(result,indent=2)+'\n')
    lines=['# Perfil residual del checkpoint 808d2ea','',
      'Observación host reproducible de las ventanas F5, F6 y F7: 40 estados de calentamiento y 600 medidos. Los 640 estados completos de cada ventana coinciden byte a byte con un control recién compilado y sus hashes coinciden con los del checkpoint aceptado. Los ERB finales y las once tablas por fase conservan sus expectativas fijadas. Los diez archivos seleccionados del motor y todos los inputs utilizados se fijan por SHA256 antes de compilar.',
      '', '## Regiones completas: retiros genéricos efectivos', '',
      'La tabla cuenta todos los PCs interiores observados. Movimiento es un subconjunto de objetos; no se suma otra vez. Los porcentajes son de instrucciones genéricas individuales, no de tiempo nativo.', '',
      '| Región | F5 retiros | F6 retiros | F7 retiros | F7 % genérico | F7 ciclos guest |',
      '|---|---:|---:|---:|---:|---:|']
    phases=result['phases']
    for name in REGIONS:
        r=phases['7']['regions'][name]
        lines.append(f"| {name} | {phases['5']['regions'][name]['single_retired']:,} | {phases['6']['regions'][name]['single_retired']:,} | {r['single_retired']:,} | {r['share_of_generic_single_retirements_pct']:.2f}% | {r['single_guest_cycles']:,} |")
    lines+=['','## Decode y accesos dentro de cada región de F7','',
      '| Región | Fetch opcode | Fetch extensiones | Resoluciones EA | Rechazos EA | Lecturas datos | Escrituras datos |',
      '|---|---:|---:|---:|---:|---:|---:|']
    for name in REGIONS:
        r=phases['7']['regions'][name];df=r['decode_fetch'];acc=r['observed_generic_accesses']
        reads=sum(v for k,v in acc.items() if k.startswith('data_read/'));writes=sum(v for k,v in acc.items() if k.startswith('data_write/'))
        lines.append(f"| {name} | {df['opcode_fetch_words']:,} | {df['extension_fetch_words']:,} | {df['ea_resolution_success']+df['ea_resolution_decline']:,} | {df['ea_resolution_decline']:,} | {reads:,} | {writes:,} |")
    lines+=['','## Separación del trabajo observado','',
      '| Evento de los 600 estados | F5 | F6 | F7 |','|---|---:|---:|---:|']
    fields=[('Entradas al dispatcher exterior',lambda x:x['routes']['outer_dispatch']['calls']),('Intentos genéricos',lambda x:x['routes']['generic_instruction']['calls']),('Retiros genéricos individuales',lambda x:x['extras']['generic_single_retirements']),('Lotes genéricos',lambda x:x['routes']['generic_run']['calls']),('Fetch de palabras observado',lambda x:sum(x['fetch_words_by_owner'].values())),('Resoluciones de EA',lambda x:x['ea_resolution_calls']),('Rechazos de EA',lambda x:x['ea_resolution_declines']),('Ciclos guest cargados, incl. polling',lambda x:x['guest_charge_exclusive_sum']),('Presupuesto guest cancelado por polling',lambda x:x['extras']['core_poll_cancelled_budget'])]
    for label,fn in fields:lines.append('| '+label+' | '+' | '.join(f'{fn(phases[str(ph)]):,}' for ph in [5,6,7])+' |')
    lines+=['','## Alcance y límites','',
      '- Los ciclos guest son la deuda temporal del 68000 emulado. Las cancelaciones de polling consumen presupuesto sin ejecutar ese número de ciclos físicos de SH-2. No se convierten en porcentajes de milisegundos.',
      '- Las rutas tienen cargos inclusivos y exclusivos. Se usa la columna exclusiva para evitar sumar dos veces un kernel llamado dentro del dispatcher. Las llamadas a funciones y los éxitos de lotes no equivalen a instrucciones retiradas.',
      '- Los contadores de helpers reflejan el camino host: en Saturn hay RAM directa, lectura ROM residente y resolución de página diferentes. No son tiempos ni números de fallos de caché de Saturn.',
      '- Los accesos de todo el motor son los observados en helpers y hooks. Algunas rutas legacy y del overlay acceden directamente a memoria sin pasar por esos puntos; por tanto no son un censo arquitectónico completo. La tabla de las regiones candidatas mide el camino genérico instrumentado y separa fetch de datos.',
      '- Las ventanas son las mismas 600+40 de los controles; no son medias de una fase completa ni prueba de continuidad nativa. El perfil no modifica las entradas, las expectativas de estado ni la publicación privada del callback.',
      '- La cadena de objetos tiene la mayor cobertura genérica común entre los tres candidatos. Su selección para optimizar necesita además la atribución y la medición nativa; estos contadores no predicen por sí solos la mejora de tiempo.',
      '', '## Reproducción','',
      'Usar `build_profile.py --source /ruta/checkpoint-completo --output /ruta/nueva/build`, seguido de `run_profile.py --profile /ruta/nueva/build/profile --output /ruta/nueva/results` y `analyze_profile.py --results /ruta/nueva/results`. El constructor genera frozen.o, un control nuevo y el perfil. El runner también admite el par explícito `--baseline-replay` / `--baseline-receipt` generado por native_regions/build_replay.py. Las salidas deben ser nuevas y quedar fuera del árbol de fuentes. ROM, fixtures y fuentes originales se leen en su ubicación. El README del bundle detalla la reconstrucción desde los dos ZIP R04 y el changes del checkpoint.','']
    (a.results/'REPORT.md').write_text('\n'.join(lines))
    print(json.dumps({'passed':True,'phases':list(phases),'analysis':str(a.results/'analysis.json'),'report':str(a.results/'REPORT.md')}))

if __name__=='__main__':main()
