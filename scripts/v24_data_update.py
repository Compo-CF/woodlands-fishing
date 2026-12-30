"""2026-12-30 data audit: pins checked against OpenStreetMap names, published addresses and satellite
imagery; ponds that do not exist removed; TPWD 2026-27 trout waters added. Run once.
New keys must stay optional: older app versions decode this same file (unknown keys are ignored, but an
unknown *species* value would make them reject the whole file, so trout lives in `troutStocking`)."""
import json, re
from pathlib import Path
R = Path(__file__).resolve().parent.parent
P = [R/'docs/Spots.json', R/'WoodlandsFishing/Resources/Spots.json']
raw = P[0].read_text(encoding='utf-8')
raw = raw.replace('\u00e2\u20ac\u201d', ',').replace(' ,', ',')          # garbled em dashes
assert '\u00e2' not in raw
doc = json.loads(raw); S = {s['name']: s for s in doc['spots']}
MOVE = {
 'Hart Pundt Lake': (30.08065,-95.37884), 'Dennis Johnston Park Pond': (30.09162,-95.41135),
 'Bluegill Pond (Spring Creek Greenway Nature Center)': (30.09545,-95.39782), 'Evergreen Pond': (30.16887,-95.46467),
 'Kuykendahl Retention Pond': (30.1878,-95.5354), 'Venture Tech Pond': (30.18577,-95.48221),
 'Auburn Lakes': (30.13248,-95.51335), 'Benders Landing Estates Lakes': (30.11489,-95.3745),
 'Lake Holcomb (Falls at Imperial Oaks)': (30.1363,-95.36147), 'Monarch Pond Park': (30.13372,-95.57171),
 'Bear Branch Park Pond': (30.19015,-95.49394), 'W.G. Jones State Forest Ponds': (30.23093,-95.49724),
 'Spring Creek @ Collins Park': (30.0115,-95.50716), 'Mitchell Lake': (30.14351,-95.50977),
 'Lake at Springwoods Village Nature Preserve': (30.10066,-95.45736), 'Shadowpoint Pond': (30.18735,-95.50355),
 'Northshore Park (Lake Woodlands north bank)': (30.16871,-95.47635), 'Pastoral Pond': (30.1146,-95.48154),
 'Riva Row / Hughes Landing (Waterway, west of Riva Row)': (30.16002,-95.46685),
 'Timberloch Lake (Lake Covey)': (30.15803,-95.45116), "Scott's Ridge Recreation Area (Lake Conroe)": (30.45303,-95.6303),
 'FM 830 Public Boat Ramp (Lake Conroe)': (30.4133,-95.5714),
 'Lake Conroe Beach Park (formerly Lake Conroe Park)': (30.35722,-95.58750),
 'Alden Bridge Pond': (30.21144,-95.51422), 'Mason Pond': (30.18921,-95.46754), 'Wedgewood Pond': (30.16819,-95.49282),
 'Kirkpatrick Glen Park Pond': (30.20194,-95.56077), 'Pondera Park Pond': (30.14949,-95.55829),
 'Wendtwoods Park Lake': (30.14104,-95.55898), 'Smooth Stream Park Pond': (30.14126,-95.57152),
 'Tupelo Park Pond': (30.14694,-95.5285), 'Timarron Pond Park': (30.15657,-95.54939),
 'The Cove (Lake Woodlands arm)': (30.16045,-95.48854), 'Hidden Lake Pond': (30.17932,-95.49537),
 'Creekwood Park Pond': (30.15442,-95.49724), 'Shadow Lake': (30.18104,-95.50643),
 'Footbridge Way Pond Park': (30.14026,-95.54021), 'Somerset Pond': (30.18257,-95.51976),
 'Player Bend Pond': (30.19545,-95.57944), 'Camellia Pond Park': (30.1519,-95.55173), 'Lake Harrison': (30.14125,-95.47287),
 'Vision Park Pond': (30.1886,-95.4567),
}
# Filled in 2015 / no pond in the park (city amenity lists + imagery) / private and could not be located.
DROP = ['Shenandoah Pond', 'Marilyn Edgar Park Pond', 'Cranebrook Park Pond', 'Harmony Lake']
for n, (a, b) in MOVE.items(): S[n]['latitude'], S[n]['longitude'] = a, b
for n in DROP: S[n]
doc['spots'] = [s for s in doc['spots'] if s['name'] not in DROP]
APPROX = {'Mitchell Lake', 'Timberloch Lake (Lake Covey)'}
for s in doc['spots']:                                                    # pins are confirmed now
    p = s['parkingNotes']
    if p and s['name'] not in APPROX:
        p = re.sub(r'\s*\((?:approx(?:imate)?)[^)]*\)', '', p); p = re.sub(r'\s*\(approximate location\)', '', p)
        s['parkingNotes'] = None if p.lower().startswith('approximate location') else p
def u(n, **k): S[n].update(k)
u('Mitchell Lake', parkingNotes='Kayak launch off Creekside Forest Dr, about 0.25 mi west of Gosling (approximate pin). Dirt road may be impassable after rain.')
u('Forest Lake', parkingNotes='Walk in from the neighborhood streets, 77381.')
u('Evergreen Pond', manager='The Woodlands Township', parkingNotes='950 Evergreen Cir. No lot of its own; nearby business lots are easier on weekends and after 5 pm.', description='Small Township park pond near the north end of Grogans Mill Rd.')
u('Venture Tech Pond', manager='The Woodlands Township', parkingNotes='Venture Tech Park, in the Research Forest business area.', restrictions='Catch-and-release only. Fish the lower pond with the pavilion; the upper pond is private.', description='Venture Tech Park pond with a pavilion and fountain.')
u('Spring Creek @ Collins Park', name='Cypress Creek @ Collins Park', parkingNotes='Collins Park, 6727 Cypresswood Dr, Spring.', description='Bank access along Cypress Creek.')
u('Lake Conroe Beach Park (formerly Lake Conroe Park)', parkingNotes='14968 Hwy 105 W, Montgomery. Beach park with cabana rentals and entry fees. Confirm current bank-fishing rules with the operator before visiting.', restrictions=S['Lake Conroe Beach Park (formerly Lake Conroe Park)']['restrictions'].replace('Now a fee-based beach concept. ','Entry fee. '), description='Lakefront park that reopened in May 2025 under private management. Ask about fishing access before you pay to enter.')
u('Hart Pundt Lake', parkingNotes='Inside Pundt Park, 4129 Spring Creek Dr. Short walk from the lot.', description='Pond inside Pundt Park, stocked by TPWD. Separate from the Spring Creek bank access at the same park.')
u('Monarch Pond Park', parkingNotes='Neighborhood park in Creekside Park.')
u('The Cove (Lake Woodlands arm)', name='The Cove Park (Lake Woodlands arm)')
u('Lake Holcomb (Falls at Imperial Oaks)', sourceURL='https://fallsatimperialoaks.com/')
for s in doc['spots']:
    if s['name'] == 'Lake Harrison': s['description'] = 'Shown for awareness, not as a destination. Most of the shoreline is commercial or private.'
    s['manager'] = s['manager'].replace('Harris County Precinct 4', 'Harris County Parks')
    s['description'] = s['description'].replace('Harris County Pct 4 park', 'Harris County park')
SRC = 'https://tpwd.texas.gov/fishboat/fish/management/stocking/trout_stocking.phtml'
CFL = 'TPWD Community Fishing Lake rules: pole and line only, two poles per person. Trout: 5 per day, no minimum length.'
def new(i, name, la, lo, mgr, park, desc, sp, src=SRC):
    s = {k: None for k in doc['spots'][0]}
    s.update(id=f'A1B2C3D4-0000-4000-A000-{i:012d}', name=name, latitude=la, longitude=lo, manager=mgr, waterBodyType='pond', access='publicOpen',
      permitsRequired=['tpwdFreshwater'], catchAndReleaseOnly=False, bankFishing=True, boatAccess='none', species=sp, parkingNotes=park, restrictions=CFL, description=desc, sourceURL=src)
    doc['spots'].append(s); S[name] = s
W = ['bluegill', 'channelCatfish', 'largemouthBass']
new(82,'Burroughs Park Pond',30.13647,-95.57579,'Harris County Parks','9738 Hufsmith Rd, Tomball.','Large park pond just west of Creekside Park, stocked by TPWD.',W)
new(83,'Kickerillo-Mischer Preserve (Marshall Lake)',29.98745,-95.56552,'Harris County Parks','20215 Chasewood Park Dr, off Hwy 249.','Nature preserve lake with trails, stocked by TPWD.',W)
new(84,'Meyer Park Pond',30.01162,-95.5179,'Harris County Parks','7700 Cypresswood Dr, Spring.','Pond on the northeast side of Meyer Park, stocked by TPWD.',W)
new(85,'Herman Little Park Pond',30.039709,-95.41344,'Timber Lane Utility District (TPWD Neighborhood Fishin\')','18660 Casper Dr, Spring.','Three-acre TPWD Neighborhood Fishin\' pond, stocked all year.',['channelCatfish'],'https://tpwd.texas.gov/fishboat/fish/programs/neighborhood-fishin/')
new(86,'Beaver Pond (Cypress Creek Park)',30.03897,-95.40215,'Timber Lane Utility District','Cypress Creek Park, off Naplechase Crest Dr, Spring. Walk in on the park trails.','Pond in Cypress Creek Park, stocked by TPWD.',['channelCatfish'],'https://tpwd.texas.gov/fishboat/fish/action/stock_bywater.php?WB_code=1284')
new(87,'Carl Barton Jr. Park Pond',30.28723,-95.41724,'City of Conroe','Carl Barton Jr. Park, 2500 S Loop 336 E, Conroe. Pond is beside the ball fields.','City park pond in Conroe, stocked by TPWD.',[])
new(88,'Owen Park Pond',30.29882,-95.51344,'City of Conroe','Owen Park, southwest Conroe.','City park pond in Conroe, stocked by TPWD.',[])
T = {'Burroughs Park Pond':['2026-12-30','2027-01-27'],'Kickerillo-Mischer Preserve (Marshall Lake)':['2026-12-29','2027-01-27'],'Meyer Park Pond':['2026-12-29','2027-01-26'],
 'Herman Little Park Pond':['2026-11-24','2026-12-11','2026-12-22','2027-01-08','2027-01-22','2027-02-05','2027-02-19','2027-03-05'],
 'Beaver Pond (Cypress Creek Park)':['2026-12-17','2027-01-14'],'Carl Barton Jr. Park Pond':['2027-01-20'],'Owen Park Pond':['2027-01-19'],
 'Hart Pundt Lake':['2026-12-29','2027-01-26'],'Dennis Johnston Park Pond':['2026-12-29','2027-01-27']}
M = ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec']
for n, d in T.items():
    s = S[n]; s['troutStocking'] = d
    s['restrictions'] = CFL
    s['description'] += ' Rainbow trout, TPWD 2026-27 schedule (dates can change): ' + ', '.join(f'{M[int(x[5:7])]} {int(x[8:])}' for x in d) + '.'
ids = [s['id'] for s in doc['spots']]; assert len(set(ids)) == len(ids)
out = json.dumps(doc, indent=2, ensure_ascii=False) + '\n'
for p in P: p.write_text(out, encoding='utf-8', newline='\n')
print(len(ids), 'spots')
