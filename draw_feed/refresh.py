"""Publish continuous regular draw histories, independently per source."""
import datetime as dt
import json
import re
import sys
from pathlib import Path
from urllib.request import urlopen
from zoneinfo import ZoneInfo
from draw_feed.sc import parse
from tooling.south_dakota_draw_results import parse_results

TARGET = Path(__file__).with_name('results.json')
NY = {'National:powerball': 'd6yy-54nr', 'National:mega-millions': '5xaw-6ayf'}
SC = ['Pick3', 'Pick4', 'CashPOP', 'PalmettoCash5']
START = dt.date(2026, 1, 1)
ET = ZoneInfo('America/New_York')


def read(url):
    with urlopen(url, timeout=35) as response:
        data = response.read(5000001)
        if response.status != 200 or len(data) > 5000000:
            raise ValueError('Unexpected response')
        return data


def national(key, raw):
    rows = []
    for item in json.loads(raw):
        day = dt.datetime.fromisoformat(item['draw_date']).date()
        if day < START:
            continue
        parts = item['winning_numbers'].split()
        if key == 'National:mega-millions':
            parts.append(item['mega_ball'])
        if len(parts) != 6 or not all(re.fullmatch('[0-9]{1,2}', p) for p in parts):
            raise ValueError('Malformed result')
        rows.append([str(day), sorted(map(int, parts[:5])), [int(parts[5])],
                     'https://data.ny.gov/d/' + NY[key]])
    return rows


def scheduled(key, day):
    if key in NY:
        return day.weekday() in ((0, 2, 5) if key.endswith('powerball') else (1, 4))
    return not key.endswith('midday') or (day.weekday() != 6 and (day.month, day.day) != (12, 25))


def valid(key, nums, bonus):
    name = key.split(':')[1].split('-')[0]
    size, low, high, special = {
        'powerball': (5,1,69,26), 'mega': (5,1,70,24), 'pick3': (3,0,9,9),
        'pick4': (4,0,9,9), 'cashpop': (1,1,15,0), 'palmettocash5': (5,1,42,0)
    }[name]
    return (len(nums) == size and len(bonus) == int(bool(special))
            and all(type(n) is int and low <= n <= high for n in nums)
            and all(type(n) is int and low <= n <= special for n in bonus)
            and (low == 0 or nums == sorted(set(nums))))


def cutoff(key):
    if key in NY:
        return dt.time(23) if key.endswith("millions") else dt.time(22,59)
    return dt.time(13 if key.endswith('midday') else 19)


def merge(key, old, new, now):
    if not new:
        raise ValueError('Empty history')
    index = {}
    for batch in (old, new):
        seen = set()
        for row in batch:
            date, nums, bonus, source = row
            day = dt.date.fromisoformat(date)
            if (date in seen or str(day) != date or not START <= day <= now.date()
                    or day.year > 2027 or (day == now.date() and now.time() < cutoff(key))
                    or not valid(key, nums, bonus) or not source.startswith('https://')):
                raise ValueError('Invalid row ' + date)
            seen.add(date)
            if index.setdefault(date, row)[1:3] != row[1:3]:
                raise ValueError('Conflict ' + date)
    day = START
    end = dt.date.fromisoformat(max(index))
    while day <= end:
        if scheduled(key, day) != (str(day) in index):
            raise ValueError('Schedule mismatch ' + str(day))
        day += dt.timedelta(days=1)
    return [index[d] for d in sorted(index)]


def capture_sc(game):
    url = 'https://www.sceducationlottery.com/Games/' + game
    batch = {}
    for r in parse(read(url), game, url):
        if bool(r['session']) == (game == 'PalmettoCash5'):
            raise ValueError('Wrong session')
        key = 'South Carolina:' + '-'.join(filter(None, (game, r['session']))).lower()
        nums = r['numbers'] if game.startswith('Pick') else sorted(r['numbers'])
        batch.setdefault(key, []).append([r['date'], nums, r['bonus'], url])
    return batch


def capture_sd(key):
    name, slug = ('Powerball','powerball-power-play') if key.endswith('powerball') else ('Mega%20Millions','mega-millions')
    raw = read('https://lottery.sd.gov/api/igt/games/v2/draw-games/draws/?game-names=' + name)
    return [[r['drawDate'], sorted(map(int, r['primary'])), list(map(int, r['secondary'])), r['sourceUrl']]
            for r in parse_results(json.loads(raw), slug) if r['variant'] == 'Regular']


def refresh():
    now = dt.datetime.now(ET)
    original = json.loads(TARGET.read_bytes())
    data = original.copy()
    errors = []
    for game in SC:
        try:
            batch = capture_sc(game)
            changes = {k: merge(k, data[k], rows, now) for k, rows in batch.items()}
            data.update(changes)
        except Exception as e:
            errors.append((game, str(e)))
    for key, dataset in NY.items():
        url = f'https://data.ny.gov/resource/{dataset}.json?%24limit=300&%24order=draw_date%20DESC'
        for source, fetch in [('NY', lambda: national(key, read(url))), ('SD', lambda: capture_sd(key))]:
            try:
                data[key] = merge(key, data[key], fetch(), now)
            except Exception as e:
                errors.append((source + key, str(e)))
    for key, rows in data.items():
        day = now.date()
        if now.time() < cutoff(key):
            day -= dt.timedelta(days=1)
        while not scheduled(key, day):
            day -= dt.timedelta(days=1)
        print(key, len(rows), rows[-1][0])
        if rows[-1][0] != str(day):
            errors.append((key, 'Awaiting verified results through ' + str(day)))
    if data != original:
        tmp = TARGET.with_suffix('.tmp')
        tmp.write_text(json.dumps(data, separators=(',', ':')) + '\n')
        tmp.replace(TARGET)
    for label, message in errors:
        print('Retained history', label, message[:120])
    return int(bool(errors))


if __name__ == '__main__':
    sys.exit(refresh())
