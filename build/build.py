# -*- coding: utf-8 -*-
"""
Générateur Morrowveil : content.py -> SQL (cap 80 et cap 60), script Lua, documentation.

    python build/build.py

Sorties :
    sql/cap80/morrowveil_world.sql      installation (niveau max 80)
    sql/cap60/morrowveil_world.sql      installation (niveau max 60)
    sql/morrowveil_locale_frFR.sql      copie optionnelle vers les tables *_locale
    sql/morrowveil_uninstall.sql        désinstallation complète
    sql/manifest.tsv                    colonnes utilisées (vérifiées avant installation)
    lua_scripts/morrowveil/morrowveil.lua
    docs/02_carte_et_ids.md, docs/03_pnj.md, docs/04_quetes.md
"""
import math
import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
import content as C  # noqa: E402

VERSION = '1.0.0'
CAPS = (80, 60)
MANIFEST = set()          # (fichier, table, colonne)
_current_file = ['world']


# =============================================================================
#  Outils SQL
# =============================================================================
def s(v):
    """Littéral SQL."""
    if v is None:
        return 'NULL'
    if isinstance(v, bool):
        return '1' if v else '0'
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        r = f'{v:.4f}'.rstrip('0').rstrip('.')
        return r if r not in ('', '-0') else '0'
    if isinstance(v, Raw):
        return v.sql
    txt = str(v).replace('\\', '\\\\').replace("'", "''")
    return f"'{txt}'"


class Raw:
    def __init__(self, sql):
        self.sql = sql


# Colonnes qui changent selon la version d'AzerothCore. Le SQL est écrit avec le premier nom ;
# deploy/morrowveil.sh lit ta base et adapte le fichier avant de l'appliquer.
#   variant  : la colonne existe sous l'un de ces noms (creature.id1 est devenu creature.id)
#   optional : la colonne peut ne plus exister ; ses lignes « UPDATE ... SET `col` » sont alors retirées
SCHEMA_VARIANTS = {('creature', 'id1'): ['id1', 'id', 'entry']}
SCHEMA_OPTIONAL = {('item_template', 'StatsCount')}


def use(table, cols):
    for c in cols:
        if (table, c) in SCHEMA_VARIANTS or (table, c) in SCHEMA_OPTIONAL:
            continue
        MANIFEST.add((_current_file[0], table, c))


def insert(table, row, verb='INSERT INTO'):
    cols = list(row.keys())
    use(table, cols)
    return f"{verb} `{table}` ({', '.join('`%s`' % c for c in cols)}) VALUES ({', '.join(s(row[c]) for c in cols)});"


def q_tables(table, col):
    use(table, [col])


def lvl(v, cap):
    if isinstance(v, int):
        return v
    if v == 'CAP':
        return cap
    if v.startswith('CAP+'):
        return cap + int(v[4:])
    if v.startswith('CAP-'):
        return cap - int(v[4:])
    raise ValueError(v)


def exp_for(level):
    # 0 = table classique, 2 = table WotLK (PNJ niveau 70+ et contenu de niveau maximum 80)
    return 2 if level >= 70 else 0


def by_cap(v, cap):
    return v[cap] if isinstance(v, dict) else v


CRE = {c['key']: c for c in C.CREATURES}
GOK = {g['key']: g for g in C.GOS}
ITM = {i['entry']: i for i in C.ITEMS}
ANC = {a['key']: a for a in C.ANCHORS}


# =============================================================================
#  Équilibrage des objets
# =============================================================================
SLOT = {'head': 1.0, 'chest': 1.0, 'legs': 1.0, '2h': 1.0, 'shoulder': 0.75, 'hands': 0.75, 'feet': 0.75,
        'waist': 0.75, 'wrist': 0.56, 'neck': 0.56, 'finger': 0.56, 'back': 0.56, 'trinket': 0.6,
        '1h': 0.45, 'offhand': 0.56, 'shield': 0.56}
QF = {1: 0.35, 2: 0.45, 3: 0.6, 4: 0.8}
# DPS d'une arme à deux mains de qualité rare, par niveau requis (1M x0.77, dague x0.72)
DPS_POINTS = [(1, 3), (10, 10), (20, 18), (30, 27), (40, 36), (50, 45), (58, 53), (60, 60), (70, 120), (80, 470)]
ARMOR_SLOT = {'head': 0.8, 'shoulder': 0.75, 'chest': 1.0, 'waist': 0.55, 'legs': 0.9, 'feet': 0.65,
              'wrist': 0.45, 'hands': 0.6, 'back': 0.35}
ARMOR_TYPE = {1: 1.0, 2: 1.9, 3: 4.2, 4: 7.5}
DURABILITY = {'head': 50, 'shoulder': 60, 'chest': 100, 'waist': 35, 'legs': 75, 'feet': 50, 'wrist': 35,
              'hands': 35, 'shield': 100, '2h': 100, '1h': 75}
MATERIAL = {1: 7, 2: 8, 3: 5, 4: 6}


def stat_budget(level, slot, quality):
    base = 0.35 * level + 0.009 * level * level
    return base * QF[quality] * SLOT[slot]


def dps_at(level):
    pts = DPS_POINTS
    if level <= pts[0][0]:
        return pts[0][1]
    for (l1, d1), (l2, d2) in zip(pts, pts[1:]):
        if level <= l2:
            return d1 + (d2 - d1) * (level - l1) / (l2 - l1)
    return pts[-1][1]


def item_numbers(it, cap):
    """Niveau requis, niveau d'objet, stats, dégâts, armure, prix."""
    req = lvl(it.get('req', 0), cap) if it.get('req') is not None else 0
    q = it['quality']
    if it.get('req') == 'CAP':
        ilvl = 219 if cap == 80 else 70
    else:
        ilvl = max(1, req + {1: 0, 2: 5, 3: 8, 4: 12}[q])
    out = dict(req=req, ilvl=ilvl, stats=[], dmg=None, armor=0, block=0, dura=0)
    slot = it.get('slot')
    if slot and it.get('stats'):
        b = stat_budget(max(req, 1), slot, q)
        if it.get('req') == 'CAP' and cap == 80:
            b *= 2.2   # niveau d'objet 219 : budget des objets du Colisée / Ulduar
        out['stats'] = [(t, max(1, round(b * w))) for t, w in it['stats']]
    if it.get('weapon'):
        f = {'2h': 1.0, '1h': 0.77, 'dagger': 0.72}[it['weapon']]
        dps = dps_at(max(req, 1)) * f * {2: 0.85, 3: 1.0, 4: 1.15}[q]
        avg = dps * it['delay'] / 1000.0
        out['dmg'] = (max(1, math.floor(avg * 0.75)), max(2, math.ceil(avg * 1.25)))
        out['dura'] = DURABILITY['2h' if it['weapon'] == '2h' else '1h']
    if it['cls'] == 4 and slot in ARMOR_SLOT and it['sub'] in ARMOR_TYPE:
        a = 2.2 * req + 0.012 * req * req
        out['armor'] = max(1, round(a * ARMOR_SLOT[slot] * ARMOR_TYPE[it['sub']] * {2: 0.9, 3: 1.0, 4: 1.15}[q]))
        if slot != 'back':
            out['dura'] = DURABILITY[slot]
    if it.get('armortype') == 'shield':
        a = 2.2 * req + 0.012 * req * req
        out['armor'] = round(a * 28 * {2: 0.9, 3: 1.0, 4: 1.15}[q])
        out['block'] = round(req * 1.6 * {2: 0.9, 3: 1.0, 4: 1.15}[q])
        out['dura'] = DURABILITY['shield']
    qm = {0: 0.5, 1: 1.0, 2: 2.0, 3: 4.0, 4: 8.0}[q]
    out['sell'] = by_cap(it['sell'], cap) if 'sell' in it else (round(max(req, 1) ** 2 * 3 * qm) if slot else 0)
    out['buy'] = it.get('buy', out['sell'] * 4)
    return out


# =============================================================================
#  Résolution à l'installation (modèles, apparences, équipement, ancres)
# =============================================================================
def resolve_creature_model(c):
    lines = ['SET @m := NULL;']
    for n in c.get('models', []):
        lines.append("SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m "
                     f"ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` = {s(n)} AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));")
    type_filter = f" AND t.`type` = {c['ctype']}" if c.get('like_type') or c['ctype'] in (5,) else ''
    for pat in c.get('like', []):
        lines.append("SET @m := COALESCE(@m, (SELECT m.`CreatureDisplayID` FROM `creature_template` t JOIN `creature_template_model` m "
                     f"ON m.`CreatureID` = t.`entry` AND m.`Idx` = 0 WHERE t.`name` LIKE {s(pat)}{type_filter} AND t.`entry` < 900000 ORDER BY t.`entry` LIMIT 1));")
    use('creature_template', ['entry', 'name', 'type'])
    use('creature_template_model', ['CreatureID', 'Idx', 'CreatureDisplayID'])
    if c.get('models') or c.get('like'):
        lines.append(f"INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'modele', {s(c['name'])}, {s('aucun modele candidat trouve : modele de secours %d' % c['fb'])} FROM DUAL WHERE @m IS NULL;")
    return lines


def resolve_equip(var, sel):
    if sel is None:
        return [f'SET {var} := 0;']
    spec = C.EQUIP[sel]
    lines = [f'SET {var} := NULL;']
    for pat in spec.get('like', []):
        lines.append(f"SET {var} := COALESCE({var}, (SELECT `entry` FROM `item_template` WHERE `name` LIKE {s(pat)} AND `entry` < 900000 ORDER BY `entry` LIMIT 1));")
    if spec.get('cls') is not None:
        subs = ', '.join(str(x) for x in spec['sub'])
        lines.append(f"SET {var} := COALESCE({var}, (SELECT `entry` FROM `item_template` WHERE `class` = {spec['cls']} AND `subclass` IN ({subs}) AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));")
    use('item_template', ['entry', 'name', 'class', 'subclass', 'displayid'])
    return lines


def resolve_item_display(it):
    lines = ['SET @d := NULL;']
    for e in it.get('disp', []):
        lines.append(f"SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `entry` = {e} AND `displayid` > 0));")
    for pat in it.get('dlike', []):
        lines.append(f"SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `name` LIKE {s(pat)} AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));")
    if it['cls'] == 12:
        lines.append("SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = 12 AND `displayid` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));")
    else:
        inv = f" AND `InventoryType` = {it['inv']}" if it['inv'] else ''
        lines.append(f"SET @d := COALESCE(@d, (SELECT `displayid` FROM `item_template` WHERE `class` = {it['cls']} AND `subclass` = {it['sub']}{inv} AND `displayid` > 0 AND `entry` < 900000 ORDER BY `Quality` DESC, `entry` LIMIT 1));")
    lines.append(f"INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', {s(it['name'])}, 'aucune apparence trouvee' FROM DUAL WHERE @d IS NULL;")
    use('item_template', ['entry', 'name', 'class', 'subclass', 'InventoryType', 'Quality', 'displayid'])
    return lines


def resolve_go_display(g):
    look = g['look']
    types = C.GO_LOOK_TYPES.get(look)
    tf = f" AND `type` IN ({', '.join(map(str, types))})" if types else ''
    lines = ['SET @gd := NULL;']
    for pat in C.GO_LOOKS[look]:
        op = 'LIKE' if '%' in pat else '='
        lines.append(f"SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` {op} {s(pat)}{tf} AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));")
    for pat in ('%Brazier%', '%Campfire%'):
        lines.append(f"SET @gd := COALESCE(@gd, (SELECT `displayId` FROM `gameobject_template` WHERE `name` LIKE {s(pat)} AND `displayId` > 0 AND `entry` < 900000 ORDER BY `entry` LIMIT 1));")
    lines.append(f"INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'apparence', {s(g['name'])}, 'aucun modele de GO trouve' FROM DUAL WHERE @gd IS NULL;")
    use('gameobject_template', ['entry', 'name', 'type', 'displayId'])
    return lines


def resolve_anchor(a):
    k = a['key']
    v = f'@a_{k}'
    lines = [f'-- ancre « {k} »', f'SET {v}_x := NULL, {v}_y := NULL, {v}_z := NULL, {v}_o := NULL, {v}_src := NULL;']
    for name in a.get('npc', []):
        lines.append("SET @t := (SELECT c.`guid` FROM `creature` c JOIN `creature_template` t ON t.`entry` = c.`id1` "
                     f"WHERE t.`name` = {s(name)} AND c.`map` = 0 ORDER BY c.`guid` LIMIT 1);")
        for ax, col in (('x', 'position_x'), ('y', 'position_y'), ('z', 'position_z'), ('o', 'orientation')):
            lines.append(f"SET {v}_{ax} := IF({v}_src IS NULL AND @t IS NOT NULL, (SELECT `{col}` FROM `creature` WHERE `guid` = @t), {v}_{ax});")
        lines.append(f"SET {v}_src := IF({v}_src IS NULL AND @t IS NOT NULL, {s('pnj ' + name)}, {v}_src);")
        use('creature', ['guid', 'id1', 'map', 'position_x', 'position_y', 'position_z', 'orientation'])
    for name in a.get('tele', []):
        lines.append(f"SET @t := (SELECT `id` FROM `game_tele` WHERE `name` = {s(name)} AND `map` = 0 ORDER BY `id` LIMIT 1);")
        for ax, col in (('x', 'position_x'), ('y', 'position_y'), ('z', 'position_z'), ('o', 'orientation')):
            lines.append(f"SET {v}_{ax} := IF({v}_src IS NULL AND @t IS NOT NULL, (SELECT `{col}` FROM `game_tele` WHERE `id` = @t), {v}_{ax});")
        lines.append(f"SET {v}_src := IF({v}_src IS NULL AND @t IS NOT NULL, {s('tele ' + name)}, {v}_src);")
        use('game_tele', ['id', 'name', 'map', 'position_x', 'position_y', 'position_z', 'orientation'])
    if 'base' in a:
        b = f"@a_{a['base']}"
        dx, dy, dz = a['off']
        lines.append(f"INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', {s(k)}, {s('repere introuvable : position relative au bourg (a ajuster en jeu)')} FROM DUAL WHERE {v}_src IS NULL;")
        lines += [f"SET {v}_x := COALESCE({v}_x, {b}_x + {s(float(dx))});",
                  f"SET {v}_y := COALESCE({v}_y, {b}_y + {s(float(dy))});",
                  f"SET {v}_z := COALESCE({v}_z, {b}_z + {s(float(dz))});",
                  f"SET {v}_o := COALESCE({v}_o, {b}_o);"]
    else:
        x, y, z, o = a['fb']
        lines.append(f"INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'position', {s(k)}, {s('teleport introuvable : coordonnees de secours')} FROM DUAL WHERE {v}_src IS NULL;")
        lines += [f"SET {v}_x := COALESCE({v}_x, {s(x)});", f"SET {v}_y := COALESCE({v}_y, {s(y)});",
                  f"SET {v}_z := COALESCE({v}_z, {s(z)});", f"SET {v}_o := COALESCE({v}_o, {s(o)});"]
    return lines


def pos(anchor, dx, dy, dz):
    v = f'@a_{anchor}'
    return (Raw(f'ROUND({v}_x + {s(float(dx))}, 3)'), Raw(f'ROUND({v}_y + {s(float(dy))}, 3)'),
            Raw(f'ROUND({v}_z + {s(float(dz))}, 3)'))


# =============================================================================
#  Génération du SQL d'installation
# =============================================================================
R = (C.ID_MIN, C.ID_MAX)


def cleanup_sql():
    lo, hi = R
    rows = [
        ('creature', 'id1'), ('creature_template', 'entry'), ('creature_template_model', 'CreatureID'),
        ('creature_template_addon', 'entry'), ('creature_template_movement', 'CreatureId'),
        ('creature_equip_template', 'CreatureID'), ('creature_loot_template', 'Entry'),
        ('creature_queststarter', 'quest'), ('creature_questender', 'quest'),
        ('creature_queststarter', 'id'), ('creature_questender', 'id'),
        ('gameobject', 'id'), ('gameobject_template', 'entry'), ('gameobject_loot_template', 'Entry'),
        ('item_template', 'entry'), ('npc_vendor', 'entry'),
        ('quest_template', 'ID'), ('quest_template_addon', 'ID'), ('quest_offer_reward', 'ID'),
        ('quest_request_items', 'ID'), ('gossip_menu', 'MenuID'), ('gossip_menu_option', 'MenuID'),
        ('npc_text', 'ID'), ('game_tele', 'id'),
    ]
    out = []
    for t, c in rows:
        use(t, [c])
        out.append(f'DELETE FROM `{t}` WHERE `{c}` BETWEEN {lo} AND {hi};')
    return out


def creature_sql(cap):
    out = []
    for c in C.CREATURES:
        lo_l, hi_l = (lvl(x, cap) for x in c['lvl'])
        hp = by_cap(c.get('hp', 1.0), cap)
        dmg = by_cap(c.get('dmg', 1.0), cap)
        has_loot = any(CRE[l[0]]['entry'] == c['entry'] for l in C.LOOT)
        out.append(f"-- {c['name']}" + (f" <{c['sub']}>" if c.get('sub') else ''))
        out.append(insert('creature_template', {
            'entry': c['entry'], 'KillCredit1': c.get('killcredit', 0), 'name': c['name'], 'subname': c.get('sub') or '',
            'gossip_menu_id': c.get('gossip', 0), 'minlevel': lo_l, 'maxlevel': hi_l, 'exp': exp_for(hi_l),
            'faction': c['faction'], 'npcflag': c.get('npcflag', 0), 'speed_walk': c.get('walk', 1.0),
            'speed_run': 1.14286, 'detection_range': 20.0, 'rank': c.get('rank', 0), 'dmgschool': 0,
            'DamageModifier': float(dmg), 'BaseAttackTime': 2000, 'RangeAttackTime': 2000,
            'unit_class': c.get('cls', 1), 'unit_flags': c.get('unit_flags', 0), 'unit_flags2': 0,
            'type': c['ctype'], 'family': c.get('family', 0), 'type_flags': c.get('type_flags', 0),
            'lootid': c['entry'] if has_loot else 0, 'mingold': c.get('gold', (0, 0))[0], 'maxgold': c.get('gold', (0, 0))[1],
            'AIName': '', 'MovementType': 0, 'HealthModifier': float(hp), 'ManaModifier': 1.0,
            'ArmorModifier': 1.0, 'ExperienceModifier': 1.0, 'RegenHealth': 1,
            'flags_extra': 128 if c.get('trigger') else 0, 'ScriptName': '', 'VerifiedBuild': 0}))
        out += resolve_creature_model(c)
        out.append(insert('creature_template_model', {'CreatureID': c['entry'], 'Idx': 0,
                                                      'CreatureDisplayID': Raw(f"COALESCE(@m, {c['fb']})"),
                                                      'DisplayScale': float(c.get('scale', 1.0)), 'Probability': 1.0,
                                                      'VerifiedBuild': 0}))
        equip = c.get('equip')
        if equip:
            for i, sel in enumerate(equip, 1):
                out += resolve_equip(f'@e{i}', sel)
            out.append(f"INSERT INTO mv_report (`kind`, `ref`, `detail`) SELECT 'equipement', {s(c['name'])}, 'aucune arme/objet trouve' FROM DUAL WHERE @e1 IS NULL OR @e2 IS NULL;")
            out.append(insert('creature_equip_template', {'CreatureID': c['entry'], 'ID': 1,
                                                          'ItemID1': Raw('COALESCE(@e1, 0)'), 'ItemID2': Raw('COALESCE(@e2, 0)'),
                                                          'ItemID3': Raw('COALESCE(@e3, 0)'), 'VerifiedBuild': 0}))
        if equip or c.get('kneel') or c.get('auras') or c.get('visibility'):
            out.append(insert('creature_template_addon', {
                'entry': c['entry'], 'path_id': 0, 'mount': 0, 'bytes1': 8 if c.get('kneel') else 0,
                'bytes2': 1 if equip else 0, 'emote': 0, 'visibilityDistanceType': c.get('visibility', 0),
                'auras': c.get('auras', '')}))
        if c.get('rooted') or c['key'] == 'ONDE':
            out.append(insert('creature_template_movement', {
                'CreatureId': c['entry'], 'Ground': 1, 'Swim': 1, 'Flight': 1 if c['key'] == 'ONDE' else 0,
                'Rooted': 1 if c.get('rooted') else 0}))
        out.append('')
    return out


def material(it):
    """1 métal, 2 bois, 4 bijou, 5 mailles, 6 plaques, 7 tissu, 8 cuir, -1 consommable."""
    if it['cls'] == 0:
        return -1
    if it['cls'] == 2:
        return 2 if it['sub'] == 10 else 1
    if it['cls'] == 4:
        if it.get('armortype') == 'shield':
            return 1
        return MATERIAL.get(it['sub'], 4)
    return 0


def item_sql(cap):
    out = []
    for it in C.ITEMS:
        n = item_numbers(it, cap)
        out.append(f"-- {it['name']}")
        out += resolve_item_display(it)
        row = {
            'entry': it['entry'], 'class': it['cls'], 'subclass': it['sub'], 'SoundOverrideSubclass': -1,
            'name': it['name'], 'displayid': Raw('COALESCE(@d, 1)'), 'Quality': it['quality'], 'Flags': 0,
            'BuyCount': 1, 'BuyPrice': n['buy'], 'SellPrice': n['sell'], 'InventoryType': it['inv'],
            'AllowableClass': -1, 'AllowableRace': -1, 'ItemLevel': n['ilvl'], 'RequiredLevel': n['req'],
            'maxcount': it.get('maxcount', 0), 'stackable': it.get('stack', 1),
            'bonding': it.get('bonding', 1 if it['cls'] in (2, 4) else 0),
            'description': it.get('desc', ''),
            'Material': material(it),
            'MaxDurability': n['dura'],
        }
        if n['stats']:
            for i, (t, v) in enumerate(n['stats'], 1):
                row[f'stat_type{i}'] = t
                row[f'stat_value{i}'] = v
        if n['dmg']:
            row['dmg_min1'] = float(n['dmg'][0])
            row['dmg_max1'] = float(n['dmg'][1])
            row['dmg_type1'] = 0
            row['delay'] = it['delay']
            row['sheath'] = {'2h': 2 if it['sub'] == 10 else 1, '1h': 3, 'dagger': 3}[it['weapon']]
        if it.get('armortype') == 'shield':
            row['sheath'] = 4
            row['block'] = n['block']
        if n['armor']:
            row['armor'] = n['armor']
        if it.get('spell'):
            sp, charges, cd = it['spell']
            row.update({'spellid_1': sp, 'spelltrigger_1': 0, 'spellcharges_1': charges,
                        'spellcooldown_1': cd if cd else -1, 'spellcategory_1': 0, 'spellcategorycooldown_1': -1})
        row['ScriptName'] = ''
        row['VerifiedBuild'] = 0
        out.append(insert('item_template', row))
        if n['stats']:
            # une seule ligne : retirée par le déploiement si la colonne n'existe plus
            out.append(f"UPDATE `item_template` SET `StatsCount` = {len(n['stats'])} WHERE `entry` = {it['entry']};")
        out.append('')
    return out


def go_sql():
    out = []
    for g in C.GOS:
        out.append(f"-- {g['name']}")
        out += resolve_go_display(g)
        row = {'entry': g['entry'], 'type': g['type'], 'displayId': Raw('COALESCE(@gd, 0)'), 'name': g['name'],
               'IconName': '', 'castBarCaption': '', 'unk1': '', 'size': float(g['size'])}
        data = [0] * 11
        if g['type'] == 10:      # goober : Data1 = quête, Data3 = fermeture auto (ms)
            data[1] = g.get('quest', 0)
            data[3] = 3000
        elif g['type'] == 3:     # coffre : Data1 = butin, Data3 = consommable, Data8 = quête
            data[1] = g['entry']
            data[3] = 1
            data[8] = g.get('quest', 0)
        for i, v in enumerate(data):
            row[f'Data{i}'] = v
        row.update({'AIName': '', 'ScriptName': '', 'VerifiedBuild': 0})
        out.append(insert('gameobject_template', row))
        for item, chance, mn, mx in g.get('loot', []):
            out.append(insert('gameobject_loot_template', {
                'Entry': g['entry'], 'Item': item, 'Reference': 0, 'Chance': float(chance), 'QuestRequired': 1,
                'LootMode': 1, 'GroupId': 0, 'MinCount': mn, 'MaxCount': mx, 'Comment': 'Morrowveil'}))
        out.append('')
    return out


def loot_sql():
    out = []
    for key, item, chance, qreq, mn, mx in C.LOOT:
        e = CRE[key]['entry']
        if item < C.ID_MIN:
            out.append(f"INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) "
                       f"SELECT {e}, `entry`, 0, {s(float(chance))}, {qreq}, 1, 0, {mn}, {mx}, 'Morrowveil' FROM `item_template` WHERE `entry` = {item};")
        else:
            out.append(insert('creature_loot_template', {
                'Entry': e, 'Item': item, 'Reference': 0, 'Chance': float(chance), 'QuestRequired': qreq, 'LootMode': 1,
                'GroupId': 0, 'MinCount': mn, 'MaxCount': mx, 'Comment': 'Morrowveil'}))
    use('creature_loot_template', ['Entry', 'Item', 'Reference', 'Chance', 'QuestRequired', 'LootMode', 'GroupId', 'MinCount', 'MaxCount', 'Comment'])
    return out


def vendor_sql():
    out = []
    for key, items in C.VENDORS:
        e = CRE[key]['entry']
        for slot, item in enumerate(items):
            out.append(f"INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) "
                       f"SELECT {e}, {slot}, `entry`, 0, 0, 0, 0 FROM `item_template` WHERE `entry` = {item};")
    use('npc_vendor', ['entry', 'slot', 'item', 'maxcount', 'incrtime', 'ExtendedCost', 'VerifiedBuild'])
    return out


def gossip_sql():
    out = []
    for g in C.GOSSIP:
        row = {'ID': g['menu']}
        n = len(g['texts'])
        for i, t in enumerate(g['texts']):
            row[f'text{i}_0'] = t
            row[f'text{i}_1'] = t
            row[f'BroadcastTextID{i}'] = 0
            row[f'lang{i}'] = 0
            row[f'Probability{i}'] = round(1.0 / n, 4)
        row['VerifiedBuild'] = 0
        out.append(insert('npc_text', row))
        out.append(insert('gossip_menu', {'MenuID': g['menu'], 'TextID': g['menu']}))
        for oid, opt in enumerate(g['options']):
            if opt[0] == 'VENDOR':
                icon, otype, flag, target, text = 1, 3, 128, 0, opt[1]
            elif opt[0] == 'REPAIR':
                icon, otype, flag, target, text = 1, 15, 4096, 0, opt[1]
            elif opt[0] == 'INN':
                icon, otype, flag, target, text = 5, 8, 65536, 0, opt[1]
            else:
                icon, otype, flag, target, text = 0, 1, 1, opt[1], opt[0]
            out.append(insert('gossip_menu_option', {
                'MenuID': g['menu'], 'OptionID': oid, 'OptionIcon': icon, 'OptionText': text, 'OptionBroadcastTextID': 0,
                'OptionType': otype, 'OptionNpcFlag': flag, 'ActionMenuID': target, 'ActionPoiID': 0, 'BoxCoded': 0,
                'BoxMoney': 0, 'BoxText': '', 'BoxBroadcastTextID': 0, 'VerifiedBuild': 0}))
    for tid, t in C.LUA_TEXTS:
        out.append(insert('npc_text', {'ID': tid, 'text0_0': t, 'text0_1': t, 'BroadcastTextID0': 0, 'lang0': 0,
                                       'Probability0': 1.0, 'VerifiedBuild': 0}))
    return out


def quest_money(level):
    return int(10 * level * level)


def quest_sql(cap):
    out = []
    for q in C.QUESTS:
        level = lvl(q['level'], cap)
        mn = lvl(q['min'], cap)
        flags = 8
        if q.get('raid'):
            flags |= 64
        if q.get('daily'):
            flags |= 4096
        row = {'ID': q['id'], 'QuestType': 2, 'QuestLevel': level, 'MinLevel': mn, 'QuestSortID': q['sort'],
               'QuestInfoID': 62 if q.get('raid') else 0, 'SuggestedGroupNum': q.get('group', 0), 'RewardNextQuest': 0,
               'RewardXPDifficulty': q['xp'], 'RewardMoney': quest_money(level), 'Flags': flags}
        for i in range(4):
            it = q['rewards'][i] if i < len(q['rewards']) else (0, 0)
            row[f'RewardItem{i + 1}'] = it[0]
            row[f'RewardAmount{i + 1}'] = it[1]
        for i in range(6):
            it = q['choices'][i] if i < len(q['choices']) else (0, 0)
            row[f'RewardChoiceItemID{i + 1}'] = it[0]
            row[f'RewardChoiceItemQuantity{i + 1}'] = it[1]
        row.update({'AllowableRaces': 0, 'LogTitle': q['title'], 'LogDescription': q['objectives'],
                    'QuestDescription': q['details'], 'AreaDescription': '', 'QuestCompletionLog': q['completion']})
        objs = q.get('obj', [])
        for i in range(4):
            if i < len(objs):
                kind, ref, cnt, txt = objs[i]
                e = (CRE[ref]['entry'] if kind == 'npc' else -GOK[ref]['entry'])
                row[f'RequiredNpcOrGo{i + 1}'] = e
                row[f'RequiredNpcOrGoCount{i + 1}'] = cnt
            else:
                row[f'RequiredNpcOrGo{i + 1}'] = 0
                row[f'RequiredNpcOrGoCount{i + 1}'] = 0
        items = q.get('items', [])
        for i in range(6):
            it = items[i] if i < len(items) else (0, 0)
            row[f'RequiredItemId{i + 1}'] = it[0]
            row[f'RequiredItemCount{i + 1}'] = it[1]
        for i in range(4):
            row[f'ObjectiveText{i + 1}'] = (objs[i][3] or '') if i < len(objs) else ''
        row['VerifiedBuild'] = 0
        out.append(f"-- Quête {q['id']} : {q['title']}")
        out.append(insert('quest_template', row))
        out.append(insert('quest_template_addon', {'ID': q['id'], 'MaxLevel': 0, 'AllowableClasses': 0, 'SourceSpellID': 0,
                                                   'PrevQuestID': q['prev'], 'NextQuestID': 0, 'ExclusiveGroup': 0,
                                                   'SpecialFlags': 1 if q.get('daily') else 0}))
        out.append(insert('quest_offer_reward', {'ID': q['id'], 'Emote1': 1, 'RewardText': q['reward'], 'VerifiedBuild': 0}))
        out.append(insert('quest_request_items', {'ID': q['id'], 'EmoteOnComplete': 1, 'EmoteOnIncomplete': 1,
                                                  'CompletionText': q['request'], 'VerifiedBuild': 0}))
        for g in q['giver']:
            out.append(insert('creature_queststarter', {'id': CRE[g]['entry'], 'quest': q['id']}))
        for g in q['ender']:
            out.append(insert('creature_questender', {'id': CRE[g]['entry'], 'quest': q['id']}))
        out.append('')
    return out


def scatter_points(seed, n, radius):
    rnd = random.Random(seed)
    pts = []
    tries = 0
    while len(pts) < n and tries < 5000:
        tries += 1
        r = radius * math.sqrt(rnd.random())
        a = rnd.random() * 2 * math.pi
        p = (r * math.cos(a), r * math.sin(a))
        if all((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 > 36 for q in pts):
            pts.append((round(p[0], 2), round(p[1], 2), round(rnd.random() * 2 * math.pi, 3)))
    return pts


def creature_spawn(key, anchor, d, o, spawntime, wander):
    c = CRE[key]
    x, y, z = pos(anchor, *d)
    return ['SET @g := @g + 1;', insert('creature', {
        'guid': Raw('@g'), 'id1': c['entry'], 'map': 0, 'spawnMask': 1, 'phaseMask': 1,
        'equipment_id': 1 if c.get('equip') else 0, 'position_x': x, 'position_y': y, 'position_z': z,
        'orientation': float(o), 'spawntimesecs': spawntime, 'wander_distance': float(wander),
        'MovementType': 1 if wander > 0 else 0})]


def go_spawn(key, anchor, d, o, spawntime):
    g = GOK[key]
    x, y, z = pos(anchor, *d)
    return insert('gameobject', {
        'id': g['entry'], 'map': 0, 'spawnMask': 1, 'phaseMask': 1, 'position_x': x, 'position_y': y, 'position_z': z,
        'orientation': float(o), 'rotation0': 0.0, 'rotation1': 0.0, 'rotation2': round(math.sin(o / 2), 6),
        'rotation3': round(math.cos(o / 2), 6), 'spawntimesecs': spawntime, 'animprogress': 100, 'state': 1})


def spawn_sql():
    out = ['SET @g := (SELECT COALESCE(MAX(`guid`), 0) FROM `creature`);']
    for key, anchor, d, o in C.SPAWN_NPC:
        c = CRE[key]
        if c.get('boss'):
            rt = C.RESPAWN['boss']
        elif key.startswith('PHALANGE'):
            rt = C.RESPAWN['phalange']
        elif key in ('HALRIC', 'VESNA', 'TOBBEN'):
            rt = C.RESPAWN['scout']
        elif key == 'SILHOUETTE':
            rt = C.RESPAWN['silhouette']
        else:
            rt = C.RESPAWN['npc']
        out.append(f'-- {c["name"]}')
        out += creature_spawn(key, anchor, d, o, rt, 2 if key == 'ONDE' else 0)
    seed = 7
    for key, anchor, (ox, oy), radius, n, rt in C.SCATTER_MOB:
        out.append(f'-- {CRE[key]["name"]} x{n} ({anchor})')
        seed += 1
        for (dx, dy, o) in scatter_points(seed, n, radius):
            out += creature_spawn(key, anchor, (ox + dx, oy + dy, 1.0), o, rt, 6)
    for key, anchor, d, o in C.SPAWN_GO:
        g = GOK[key]
        out.append(go_spawn(key, anchor, d, o, C.RESPAWN['chest'] if g['type'] == 3 else C.RESPAWN['go']))
    for key, anchor, (ox, oy), radius, n in C.SCATTER_GO:
        seed += 1
        g = GOK[key]
        for (dx, dy, o) in scatter_points(seed, n, radius):
            out.append(go_spawn(key, anchor, (ox + dx, oy + dy, 0.0), o, C.RESPAWN['chest'] if g['type'] == 3 else C.RESPAWN['go']))
    return out


def tele_weather_sql():
    out = []
    for tid, name, anchor, d in C.TELES:
        x, y, z = pos(anchor, *d)
        out.append(insert('game_tele', {'id': tid, 'position_x': x, 'position_y': y, 'position_z': Raw(f'{z.sql} + 1'),
                                        'orientation': Raw(f'@a_{anchor}_o'), 'map': 0, 'name': name}))
    for zone, rain in C.WEATHER.items():
        row = {'zone': zone}
        for season in ('spring', 'summer', 'fall', 'winter'):
            row[f'{season}_rain_chance'] = rain
            row[f'{season}_snow_chance'] = 0
            row[f'{season}_storm_chance'] = 0
        row['ScriptName'] = ''
        out.append(insert('game_weather', row, verb='REPLACE INTO'))
    return out


def world_sql(cap):
    _current_file[0] = 'world'
    L = []
    L.append(f'-- =============================================================================')
    L.append(f'--  Morrowveil {VERSION} : « Full Dark Fantasy » pour AzerothCore 3.3.5a (acore_world)')
    L.append(f'--  Niveau maximum : {cap}. Fichier GÉNÉRÉ par build/build.py : ne pas modifier à la main.')
    L.append(f'--  IDs réservés : {C.ID_MIN}-{C.ID_MAX}. Ré-exécutable : tout est supprimé puis recréé.')
    L.append(f'--  Les modèles, apparences et positions sont résolus dans TA base au moment de')
    L.append(f'--  l\'installation ; le rapport final liste ce qui a dû utiliser une valeur de secours.')
    L.append(f'-- =============================================================================')
    L.append('SET NAMES utf8mb4;')
    L.append("CREATE TABLE IF NOT EXISTS `morrowveil_meta` (`k` VARCHAR(32) NOT NULL PRIMARY KEY, `v` VARCHAR(255) NOT NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;")
    L.append('DROP TEMPORARY TABLE IF EXISTS mv_report;')
    L.append('CREATE TEMPORARY TABLE mv_report (`id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY, `kind` VARCHAR(16), `ref` VARCHAR(120), `detail` VARCHAR(255)) DEFAULT CHARSET=utf8mb4;')
    L.append('START TRANSACTION;')
    L.append('\n-- ----- Nettoyage (ré-installation propre) -----')
    L += cleanup_sql()
    L.append('\n-- ----- Ancres de position -----')
    for a in C.ANCHORS:
        L += resolve_anchor(a)
    L.append('\n-- ----- Objets (item_template) -----')
    L += item_sql(cap)
    L.append('\n-- ----- Créatures (creature_template, modèles, équipement) -----')
    L += creature_sql(cap)
    L.append('\n-- ----- Objets de jeu (gameobject_template) -----')
    L += go_sql()
    L.append('\n-- ----- Butin des créatures -----')
    L += loot_sql()
    L.append('\n-- ----- Marchands -----')
    L += vendor_sql()
    L.append('\n-- ----- Dialogues (npc_text, gossip_menu, gossip_menu_option) -----')
    L += gossip_sql()
    L.append('\n-- ----- Quêtes -----')
    L += quest_sql(cap)
    L.append('\n-- ----- Placements (creature, gameobject) -----')
    L += spawn_sql()
    L.append('\n-- ----- Téléports MJ et météo -----')
    L += tele_weather_sql()
    L.append('\n-- ----- Version installée -----')
    L.append(f"REPLACE INTO `morrowveil_meta` (`k`, `v`) VALUES ('version', {s(VERSION)}), ('cap', '{cap}'), ('installed', NOW());")
    L.append('COMMIT;')
    L.append('\n-- ----- Rapport -----')
    L.append("SELECT CONCAT('[', kind, '] ', ref, ' : ', detail) FROM mv_report ORDER BY id;")
    L.append(f"SELECT CONCAT('PNJ et monstres places : ', COUNT(*)) FROM `creature` WHERE `id1` BETWEEN {C.ID_MIN} AND {C.ID_MAX};")
    L.append(f"SELECT CONCAT('Objets de jeu places : ', COUNT(*)) FROM `gameobject` WHERE `id` BETWEEN {C.ID_MIN} AND {C.ID_MAX};")
    L.append(f"SELECT CONCAT('Quetes : ', COUNT(*), ' | Objets : ', (SELECT COUNT(*) FROM `item_template` WHERE `entry` BETWEEN {C.ID_MIN} AND {C.ID_MAX})) FROM `quest_template` WHERE `ID` BETWEEN {C.ID_MIN} AND {C.ID_MAX};")
    L.append('DROP TEMPORARY TABLE IF EXISTS mv_report;')
    return '\n'.join(L) + '\n'


def uninstall_sql():
    _current_file[0] = 'uninstall'
    L = ['-- Morrowveil : désinstallation complète (acore_world). Fichier GÉNÉRÉ.',
         '-- Les progressions de quêtes des personnages (acore_characters) ne sont pas modifiées.',
         'SET NAMES utf8mb4;', 'START TRANSACTION;']
    L += cleanup_sql()
    for zone, v in C.WEATHER_ORIG.items():
        row = {'zone': zone}
        i = 0
        for season in ('spring', 'summer', 'fall', 'winter'):
            for kind in ('rain', 'snow', 'storm'):
                row[f'{season}_{kind}_chance'] = v[i]
                i += 1
        row['ScriptName'] = ''
        L.append(insert('game_weather', row, verb='REPLACE INTO'))
    L.append('COMMIT;')
    L.append('DROP TABLE IF EXISTS `morrowveil_meta`;')
    L.append('DROP TABLE IF EXISTS `mv_voix`;   -- codes de la voix de proximité (créée par le script Lua)')
    L.append("SELECT 'Morrowveil desinstalle.';")
    return '\n'.join(L) + '\n'


def locale_sql():
    _current_file[0] = 'locale'
    lo, hi = R
    L = ['-- Morrowveil : copie des textes vers les tables *_locale (frFR). OPTIONNEL. Fichier GÉNÉRÉ.',
         '-- Les textes de base sont déjà en français : ces lignes ne servent que si tu veux garder',
         '-- des tables *_locale complètes (outils, traductions futures).',
         'SET NAMES utf8mb4;', 'START TRANSACTION;']
    specs = [
        ('creature_template_locale', 'entry', ['entry', 'locale', 'Name', 'Title'],
         f"SELECT `entry`, 'frFR', `name`, `subname` FROM `creature_template` WHERE `entry` BETWEEN {lo} AND {hi}"),
        ('quest_template_locale', 'ID', ['ID', 'locale', 'Title', 'Details', 'Objectives', 'EndText', 'CompletedText',
                                         'ObjectiveText1', 'ObjectiveText2', 'ObjectiveText3', 'ObjectiveText4'],
         f"SELECT `ID`, 'frFR', `LogTitle`, `QuestDescription`, `LogDescription`, `AreaDescription`, `QuestCompletionLog`, "
         f"`ObjectiveText1`, `ObjectiveText2`, `ObjectiveText3`, `ObjectiveText4` FROM `quest_template` WHERE `ID` BETWEEN {lo} AND {hi}"),
        ('quest_offer_reward_locale', 'ID', ['ID', 'locale', 'RewardText'],
         f"SELECT `ID`, 'frFR', `RewardText` FROM `quest_offer_reward` WHERE `ID` BETWEEN {lo} AND {hi}"),
        ('quest_request_items_locale', 'ID', ['ID', 'locale', 'CompletionText'],
         f"SELECT `ID`, 'frFR', `CompletionText` FROM `quest_request_items` WHERE `ID` BETWEEN {lo} AND {hi}"),
        ('item_template_locale', 'ID', ['ID', 'locale', 'Name', 'Description'],
         f"SELECT `entry`, 'frFR', `name`, `description` FROM `item_template` WHERE `entry` BETWEEN {lo} AND {hi}"),
        ('gameobject_template_locale', 'entry', ['entry', 'locale', 'name', 'castBarCaption'],
         f"SELECT `entry`, 'frFR', `name`, `castBarCaption` FROM `gameobject_template` WHERE `entry` BETWEEN {lo} AND {hi}"),
    ]
    for table, key, cols, select in specs:
        use(table, cols)
        L.append(f"DELETE FROM `{table}` WHERE `{key}` BETWEEN {lo} AND {hi} AND `locale` = 'frFR';")
        L.append(f"INSERT INTO `{table}` ({', '.join('`%s`' % c for c in cols)}) {select};")
    L.append('COMMIT;')
    L.append("SELECT 'Textes frFR copies dans les tables *_locale.';")
    return '\n'.join(L) + '\n'


# =============================================================================
#  Lua : identifiants + assemblage des parties
# =============================================================================
def lua_ids():
    L = ['-- ---------------------------------------------------------------------------',
         '--  IDENTIFIANTS (générés depuis build/content.py)',
         '-- ---------------------------------------------------------------------------',
         'MV.NPC = {']
    for c in C.CREATURES:
        L.append(f"    {c['key']} = {c['entry']},")
    L.append('}')
    L.append('MV.GO = {')
    for g in C.GOS:
        L.append(f"    {g['key']} = {g['entry']},")
    L.append('}')
    L.append('MV.Q = {')
    names = {900001: 'CARREAUX', 900002: 'TOUR', 900003: 'ARCHIVES', 900004: 'SILLON', 900005: 'FREQUENCE',
             900006: 'LECTURE', 900007: 'VEINES', 900008: 'ECHO', 900009: 'ENREGISTREMENT', 900010: 'COLOSSE',
             900011: 'CONTRAT_VERGERS', 900012: 'CONTRAT_CLOITRE', 900013: 'CONTRAT_FAILLE'}
    for q in C.QUESTS:
        L.append(f"    {names[q['id']]} = {q['id']},")
    L.append('}')
    L.append('MV.TEXT = { SCOUT_HELP = 900060, SCOUT_THANKS = 900061 }')
    L.append(f"MV.ID_MIN, MV.ID_MAX = {C.ID_MIN}, {C.ID_MAX}")
    L.append('MV.MOB_SPELLS = {')
    for key, spells in C.MOB_SPELLS.items():
        parts = ', '.join(f"{{ spell = {sp}, min = {a}, max = {b}, target = '{t}' }}" for sp, a, b, t in spells)
        L.append(f"    [{CRE[key]['entry']}] = {{ {parts} }},  -- {CRE[key]['name']}")
    L.append('}')
    L.append('MV.PLACE = {  -- clés utilisables avec .mv place / .mv ajouter')
    for c in C.CREATURES:
        if c['key'] not in ('CREDIT_LECTURE',):
            L.append(f"    {c['key'].lower()} = {{ kind = 'npc', entry = {c['entry']}, name = {lua_str(c['name'])} }},")
    for g in C.GOS:
        L.append(f"    {g['key'].lower()} = {{ kind = 'go', entry = {g['entry']}, name = {lua_str(g['name'])} }},")
    L.append('}')
    return '\n'.join(L) + '\n'


def lua_str(t):
    return '"' + t.replace('\\', '\\\\').replace('"', '\\"') + '"'


def build_lua():
    parts = sorted((ROOT / 'src' / 'lua').glob('*.lua'))
    head = ['-- =============================================================================',
            f'--  Morrowveil {VERSION} : « Full Dark Fantasy » (mod-ale / Eluna, AzerothCore 3.3.5a)',
            '--  Fichier GÉNÉRÉ par build/build.py depuis src/lua/*.lua : modifie les sources.',
            '--  Réglages : section CONFIG ci-dessous (MV.CFG).',
            '-- =============================================================================',
            'MV = MV or {}', f"MV.VERSION = '{VERSION}'", '']
    body = head + [lua_ids()]
    for p in parts:
        body.append(f'-- ===== {p.name} =====')
        body.append(p.read_text(encoding='utf-8'))
    out = ROOT / 'lua_scripts' / 'morrowveil' / 'morrowveil.lua'
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text('\n'.join(body), encoding='utf-8', newline='\n')
    return out


# =============================================================================
#  Documentation générée
# =============================================================================
STAT_NAMES = {3: 'Agilité', 4: 'Force', 5: 'Intelligence', 6: 'Esprit', 7: 'Endurance', 12: 'Défense',
              31: 'Toucher', 32: 'Critique', 36: 'Hâte', 38: "Puissance d'attaque", 45: 'Puissance des sorts'}
QUAL = {0: 'Médiocre', 1: 'Commun', 2: 'Inhabituel (vert)', 3: 'Rare (bleu)', 4: 'Épique (violet)'}


def wow_to_md(t):
    return (t.replace('$B$B', '\n\n> ').replace('$B', '\n> ').replace('$N', '*<nom>*').replace('$C', '*<classe>*')
            .replace('$R', '*<race>*'))


def item_line(entry, cap=80):
    it = ITM.get(entry)
    if not it:
        return f'objet {entry}'
    n = item_numbers(it, cap)
    bits = [f"**{it['name']}** ({entry})", QUAL[it['quality']]]
    if n['req']:
        bits.append(f"niv. {n['req']}")
    if n['dmg']:
        bits.append(f"{n['dmg'][0]}-{n['dmg'][1]} dégâts, vit. {it['delay'] / 1000:.1f}")
    if n['armor']:
        bits.append(f"{n['armor']} armure")
    if n['stats']:
        bits.append(', '.join(f"+{v} {STAT_NAMES.get(t, t)}" for t, v in n['stats']))
    if it.get('spell'):
        bits.append(f"utiliser : sort {it['spell'][0]}")
    return ' · '.join(bits)


def doc_quests():
    L = ['# Quêtes : le déroulé complet', '',
         '> Fichier **généré** depuis `build/content.py`. Les textes ci-dessous sont exactement ceux du SQL.',
         '> Niveaux de l\'Acte IV indiqués pour un niveau maximum de 80 (60 : voir le SQL `cap60`).', '']
    acts = {'I': 'Acte I : La Chaleur des Fenêtres Jaunes (strate 1, niveaux 1-15)',
            'II': 'Acte II : Les Fréquences de Reads Records (strate 2, niveaux 15-30)',
            'III': 'Acte III : Sous les Griffes du Géant (strates 3 et 4, niveaux 30-58)',
            'IV': "Acte IV : L'Ombre sur le Village (strate 5, niveau maximum)",
            'Contrat': 'Contrats de la Vigile (quotidiens)'}
    cur = None
    for q in C.QUESTS:
        if q['act'] != cur:
            cur = q['act']
            L += [f'## {acts[cur]}', '']
        lv = lvl(q['level'], 80)
        L += [f"### {q['id']} · {q['title']}", '',
              f"| | |", '|---|---|',
              f"| Niveau | {lv} (minimum {lvl(q['min'], 80)}) |",
              f"| Donneur | {', '.join(CRE[g]['name'] for g in q['giver'])} |",
              f"| Fin | {', '.join(CRE[g]['name'] for g in q['ender'])} |",
              f"| Prérequis | {('quête %d' % q['prev']) if q['prev'] else 'aucun'} |"]
        if q.get('daily'):
            L.append('| Type | quotidienne, répétable |')
        if q.get('raid'):
            L.append(f"| Type | raid / groupe ({q.get('group', 5)} joueurs conseillés) |")
        L.append('')
        L += [f"**Objectif :** {q['objectives']}", '']
        objs = []
        for kind, ref, cnt, txt in q.get('obj', []):
            name = CRE[ref]['name'] if kind == 'npc' else GOK[ref]['name']
            objs.append(f"- {txt or name} : {cnt} ({'PNJ' if kind == 'npc' else 'objet de jeu'} {CRE[ref]['entry'] if kind == 'npc' else GOK[ref]['entry']})")
        for e, cnt in q.get('items', []):
            objs.append(f"- {ITM[e]['name']} x{cnt} (objet {e})")
        L += objs + ['']
        L += ['**Texte de la quête :**', '', '> ' + wow_to_md(q['details']), '',
              '**En cours :**', '', '> ' + wow_to_md(q['request']), '',
              '**Fin :**', '', '> ' + wow_to_md(q['reward']), '']
        rw = [item_line(e) for e, _ in q['rewards']]
        ch = [item_line(e) for e, _ in q['choices']]
        L.append(f"**Récompenses :** XP (difficulté {q['xp']}), {quest_money(lv) // 100} pa {quest_money(lv) % 100} pc" if quest_money(lv) < 10000
                 else f"**Récompenses :** XP (difficulté {q['xp']}), {quest_money(lv) // 10000} po {(quest_money(lv) // 100) % 100} pa")
        L.append('')
        for r in rw:
            L.append(f'- {r}')
        if ch:
            L.append('- Au choix :')
            for r in ch:
                L.append(f'  - {r}')
        L.append('')
    return '\n'.join(L)


def doc_npcs():
    L = ['# Fiches des PNJ, des monstres et du Colosse', '',
         '> Fichier **généré** depuis `build/content.py`. Les dialogues sont ceux du SQL (`npc_text`, `gossip_menu_option`).',
         '> Les modèles 3D sont **empruntés** à des créatures existantes du client 3.3.5a : le premier nom trouvé dans ta base est utilisé.', '']
    menus = {g['menu']: g for g in C.GOSSIP}
    spawn = {k: (a, d, o) for k, a, d, o in C.SPAWN_NPC}

    def gossip_tree(menu, depth=0, seen=None):
        seen = seen or set()
        if menu in seen or menu not in menus:
            return []
        seen.add(menu)
        g = menus[menu]
        out = []
        pad = '  ' * depth
        for i, t in enumerate(g['texts']):
            label = f'Texte (variante {i + 1}/{len(g["texts"])})' if len(g['texts']) > 1 else 'Texte'
            out.append(f'{pad}- *{label} :* « {t.replace("$B$B", " ").replace("$B", " ").replace("$N", "<nom>").replace("$C", "<classe>")} »')
        for opt in g['options']:
            if opt[0] in ('VENDOR', 'REPAIR', 'INN'):
                out.append(f'{pad}- 🔘 « {opt[1]} » → {dict(VENDOR="marchand", REPAIR="réparation", INN="lier la pierre de foyer")[opt[0]]}')
            elif opt[0] == C.BACK:
                out.append(f'{pad}- 🔘 « {opt[0]} » → menu précédent')
            else:
                out.append(f'{pad}- 🔘 « {opt[0]} »')
                out += gossip_tree(opt[1], depth + 1, seen)
        return out

    sections = [('PNJ du bourg et alliés', [c for c in C.CREATURES if c['entry'] < 900100]),
                ('Monstres des strates', [c for c in C.CREATURES if 900100 <= c['entry'] < 900200]),
                ('Le Colosse', [c for c in C.CREATURES if 900200 <= c['entry'] < 900300])]
    for title, lst in sections:
        L += [f'## {title}', '']
        for c in lst:
            lo_l, hi_l = (lvl(x, 80) for x in c['lvl'])
            L += [f"### {c['name']}" + (f" ‹{c['sub']}›" if c.get('sub') else '') + f" ({c['entry']})", '', c.get('role', ''), '']
            L += ['| | |', '|---|---|',
                  f"| Niveau | {lo_l}" + (f"-{hi_l}" if hi_l != lo_l else '') + (' (niveau max + %s)' % str(c['lvl'][0])[4:] if isinstance(c['lvl'][0], str) and '+' in c['lvl'][0] else '') + ' |',
                  f"| Rang | {['normal', 'élite', 'rare élite', 'boss', 'rare'][c.get('rank', 0)]} |",
                  f"| Faction | {c['faction']} ({'amical' if c['faction'] == 35 else 'hostile'}) |",
                  f"| Modèle (ordre d'essai) | {', '.join(c.get('models', []) + c.get('like', [])) or '-'} ; secours : displayId {c['fb']} |"]
            if c.get('scale', 1.0) != 1.0:
                L.append(f"| Échelle | {c['scale']} |")
            if c.get('equip'):
                L.append(f"| Équipement | {', '.join(e or '-' for e in c['equip'])} (objets « Monster - ... » du client) |")
            if c['key'] in spawn:
                a, d, o = spawn[c['key']]
                L.append(f"| Position | ancre `{a}` + ({d[0]}, {d[1]}, {d[2]}), orientation {o} |")
            if c['entry'] in [CRE[k]['entry'] for k in C.MOB_SPELLS] or c['key'] in C.MOB_SPELLS:
                sp = C.MOB_SPELLS[c['key']]
                L.append(f"| Capacités (Lua) | {', '.join('sort %d toutes les %d-%d s (%s)' % (a, b // 1000, d2 // 1000, t) for a, b, d2, t in sp)} |")
            if c.get('auras'):
                L.append(f"| Aura permanente | sort {c['auras']} (Bouclier de foudre) |")
            L.append('')
            if c.get('gossip') and c['gossip'] in menus:
                L += ['**Dialogue :**', ''] + gossip_tree(c['gossip']) + ['']
    return '\n'.join(L)


def doc_map():
    L = ['# Carte, coordonnées et identifiants', '',
         '> Fichier **généré** depuis `build/content.py`.', '',
         '## Ancres de position', '',
         'Chaque PNJ, monstre et objet est placé **relativement à une ancre**. Le SQL cherche l\'ancre dans ta base',
         '(téléport `game_tele` ou PNJ blizzlike par son nom). S\'il ne la trouve pas, il utilise les coordonnées de secours',
         'et le signale dans le rapport. Carte 0 (Royaumes de l\'Est).', '',
         '| Ancre | Source cherchée | Secours (x, y, z) | Rôle |', '|---|---|---|---|']
    roles = {'bourg': 'Strate 1 : Bourg de Cendre-Lueur (Sombre-Comté)', 'tour': 'Tour du Veilleur (Liratsu)',
             'sanctuaire': 'Sanctuaire Reads Records', 'auberge': 'Auberge de la Fenêtre Jaune',
             'forge': 'Forge Paratonnerre', 'vergers': 'Strate 2 : Vergers Mourants', 'cloitre': 'Strate 3 : Cloître des Sillons',
             'faille': 'Strate 4 : Faille des Éclairs Bleus', 'colosse': "Strate 5 : Ascension du Colosse (Vael'Korr)",
             'mistmantle': 'Silhouette du Colosse à l\'horizon'}
    for a in C.ANCHORS:
        src = ', '.join([f'tele `{n}`' for n in a.get('tele', [])] + [f'PNJ « {n} »' for n in a.get('npc', [])])
        fb = f"{a['fb'][0]}, {a['fb'][1]}, {a['fb'][2]}" if 'fb' in a else f"bourg + ({a['off'][0]}, {a['off'][1]})"
        L.append(f"| `{a['key']}` | {src} | {fb} | {roles.get(a['key'], '')} |")
    L += ['', '## Téléports MJ', '', '| Commande | Lieu |', '|---|---|']
    for tid, name, anchor, d in C.TELES:
        L.append(f'| `.tele {name}` | {roles.get(anchor, anchor)} |')
    L += ['', '## Identifiants réservés', '', f'Plage : **{C.ID_MIN} à {C.ID_MAX}** dans toutes les tables.', '',
          '| ID | Type | Nom |', '|---|---|---|']
    for c in C.CREATURES:
        L.append(f"| {c['entry']} | créature | {c['name']} |")
    for g in C.GOS:
        L.append(f"| {g['entry']} | objet de jeu ({ {3: 'coffre', 5: 'décor', 10: 'cliquable'}[g['type']]}) | {g['name']} |")
    for it in C.ITEMS:
        L.append(f"| {it['entry']} | objet | {it['name']} |")
    for q in C.QUESTS:
        L.append(f"| {q['id']} | quête | {q['title']} |")
    for g in C.GOSSIP:
        L.append(f"| {g['menu']} | gossip / npc_text | menu de dialogue |")
    L += ['', '## Placements', '', '| Élément | Ancre | Décalage / dispersion |', '|---|---|---|']
    for k, a, d, o in C.SPAWN_NPC:
        L.append(f"| {CRE[k]['name']} | `{a}` | ({d[0]}, {d[1]}, {d[2]}) |")
    for k, a, (ox, oy), r, n, rt in C.SCATTER_MOB:
        L.append(f"| {CRE[k]['name']} x{n} | `{a}` | centre ({ox}, {oy}), rayon {r} m, respawn {rt} s |")
    for k, a, d, o in C.SPAWN_GO:
        L.append(f"| {GOK[k]['name']} | `{a}` | ({d[0]}, {d[1]}, {d[2]}) |")
    for k, a, (ox, oy), r, n in C.SCATTER_GO:
        L.append(f"| {GOK[k]['name']} x{n} | `{a}` | centre ({ox}, {oy}), rayon {r} m |")
    return '\n'.join(L) + '\n'


# =============================================================================
#  Vérifications de cohérence
# =============================================================================
def check():
    errs = []
    ids = {}
    for kind, lst, key in (('creature', C.CREATURES, 'entry'), ('go', C.GOS, 'entry'), ('item', C.ITEMS, 'entry'),
                           ('quest', C.QUESTS, 'id')):
        for x in lst:
            e = x[key]
            if not (C.ID_MIN <= e <= C.ID_MAX):
                errs.append(f'{kind} {e} hors plage')
            if (kind, e) in ids:
                errs.append(f'{kind} {e} en double')
            ids[(kind, e)] = True
    for q in C.QUESTS:
        if len(q.get('obj', [])) > 4 or len(q.get('items', [])) > 6 or len(q['choices']) > 6 or len(q['rewards']) > 4:
            errs.append(f"quête {q['id']} : trop d'objectifs/récompenses")
        for kind, ref, cnt, txt in q.get('obj', []):
            if (kind == 'npc' and ref not in CRE) or (kind == 'go' and ref not in GOK):
                errs.append(f"quête {q['id']} : objectif inconnu {ref}")
        for e, _ in q.get('items', []) + q['rewards'] + q['choices']:
            if e not in ITM:
                errs.append(f"quête {q['id']} : objet inconnu {e}")
        for g in q['giver'] + q['ender']:
            if g not in CRE:
                errs.append(f"quête {q['id']} : PNJ inconnu {g}")
        if q['prev'] and q['prev'] not in [x['id'] for x in C.QUESTS]:
            errs.append(f"quête {q['id']} : prérequis inconnu")
    menus = {g['menu'] for g in C.GOSSIP}
    for g in C.GOSSIP:
        for opt in g['options']:
            if opt[0] not in ('VENDOR', 'REPAIR', 'INN') and opt[1] not in menus:
                errs.append(f"gossip {g['menu']} : menu cible {opt[1]} inconnu")
        if len(g['texts']) > 8:
            errs.append(f"gossip {g['menu']} : plus de 8 textes")
    for c in C.CREATURES:
        if c.get('gossip') and c['gossip'] not in menus:
            errs.append(f"{c['name']} : gossip {c['gossip']} inconnu")
        for e in (c.get('equip') or []):
            if e is not None and e not in C.EQUIP:
                errs.append(f"{c['name']} : équipement {e} inconnu")
    for k, *_ in C.SPAWN_NPC + C.SCATTER_MOB:
        if k not in CRE:
            errs.append(f'placement : créature {k} inconnue')
    for k, a, *_ in C.SPAWN_NPC + C.SPAWN_GO + C.SCATTER_MOB + C.SCATTER_GO:
        if a not in ANC:
            errs.append(f'placement {k} : ancre {a} inconnue')
    for k, *_ in C.SPAWN_GO + C.SCATTER_GO:
        if k not in GOK:
            errs.append(f'placement : GO {k} inconnu')
    for key, *_ in C.LOOT:
        if key not in CRE:
            errs.append(f'butin : {key} inconnu')
    for key, _ in C.VENDORS:
        if key not in CRE:
            errs.append(f'marchand : {key} inconnu')
    for it in C.ITEMS:
        if len(it['name']) > 100:
            errs.append(f"objet {it['entry']} : nom trop long")
    for c in C.CREATURES:
        if len(c['name']) > 100 or len(c.get('sub') or '') > 100:
            errs.append(f"{c['entry']} : nom trop long")
    return errs


def main():
    errs = check()
    if errs:
        print('ERREURS dans content.py :')
        for e in errs:
            print('  -', e)
        sys.exit(1)
    sql = ROOT / 'sql'
    for cap in CAPS:
        d = sql / f'cap{cap}'
        d.mkdir(parents=True, exist_ok=True)
        (d / 'morrowveil_world.sql').write_text(world_sql(cap), encoding='utf-8', newline='\n')
    (sql / 'morrowveil_uninstall.sql').write_text(uninstall_sql(), encoding='utf-8', newline='\n')
    (sql / 'morrowveil_locale_frFR.sql').write_text(locale_sql(), encoding='utf-8', newline='\n')
    man = sorted(MANIFEST)
    rows = [f'{f}\t{t}\t{c}\n' for f, t, c in man]
    rows += [f"variant\t{t}\t{'|'.join(names)}\n" for (t, _), names in SCHEMA_VARIANTS.items()]
    rows += [f'optional\t{t}\t{c}\n' for t, c in sorted(SCHEMA_OPTIONAL)]
    (sql / 'manifest.tsv').write_text(''.join(rows), encoding='utf-8', newline='\n')
    lua = build_lua()
    docs = ROOT / 'docs'
    docs.mkdir(exist_ok=True)
    (docs / '02_carte_et_ids.md').write_text(doc_map(), encoding='utf-8', newline='\n')
    (docs / '03_pnj.md').write_text(doc_npcs(), encoding='utf-8', newline='\n')
    (docs / '04_quetes.md').write_text(doc_quests(), encoding='utf-8', newline='\n')
    print(f'OK : SQL cap80/cap60, désinstallation, locale, manifest ({len(man)} colonnes), {lua.relative_to(ROOT)}, docs.')


if __name__ == '__main__':
    main()
