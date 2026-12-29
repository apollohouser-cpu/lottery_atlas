"""Capture numeric SC draw results, separately from winner/prize-count tables.
"""
import datetime, re
from bs4 import BeautifulSoup

def parse(raw, game, url):
    soup = BeautifulSoup(raw, 'html.parser')
    result = []
    for node in soup.select('.table-heading'):
        date_node = node.select_one('.lightblue-bg')
        if not date_node: continue
        text = date_node.get_text(' ', strip=True)
        if not re.fullmatch(r'[A-Za-z]+ \d{1,2}, \d{4}', text): continue
        date = datetime.datetime.strptime(text, '%B %d, %Y').date().isoformat()
        session_node = node.select_one('.lightblue-bg-right')
        session = session_node.get_text(' ',strip=True) if session_node else None
        bonus = []
        if game.startswith('Pick'):
            numbers = [int(n.get_text()) for n in node.select('li.number:not(.fireball)')]
            bonus = [int(n.get_text()) for n in node.select('li.number.fireball')]
            if len(numbers) != int(game[-1]) or len(bonus) != 1 or any(n not in range(10) for n in numbers + bonus): raise ValueError('Invalid Pick result')
        else:
            cells = node.select_one('.numbers')
            if not cells: continue
            numbers = [int(n) for n in re.findall(r'\d+',cells.get_text(' ',strip=True))]
            maximum, count = (42,5) if game=='PalmettoCash5' else (15,1)
            if len(numbers)!=count or len(set(numbers))!=count or any(not 1<=n<=maximum for n in numbers): raise ValueError('Invalid numeric result')
        if game!='PalmettoCash5' and session not in ('Midday','Evening'): raise ValueError('Unknown session')
        result.append(dict(game=game,date=date,session=session,numbers=numbers,bonus=bonus,source=url))
    if not result: raise ValueError('No draw rows; retain previous artifact')
    return result

