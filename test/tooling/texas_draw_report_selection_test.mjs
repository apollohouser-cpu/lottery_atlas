import test from 'node:test';
import assert from 'node:assert/strict';
import {priorYearIndex,selectReportDay,validateReportContinuity} from '../../tooling/texas_draw_report_selection.mjs';
const links=(date,n)=>Array.from({length:n},(_,i)=>({drawDate:date,sourceUrl:`https://example.com/${date}/${i}`}));
const reports=date=>['Morning','Day','Evening','Night'].map(drawingSession=>({gameName:'All or Nothing',drawingSession,drawDate:date}));
test('partial latest day retains complete day; complete new day advances',()=>{
 assert.deepEqual(selectReportDay([...links('2026-10-02',2),...links('2026-10-01',4)],true),links('2026-10-01',4));
 assert.deepEqual(selectReportDay([...links('2026-10-02',4),...links('2026-10-01',4)],true),links('2026-10-02',4));
});
test('duplicate links are harmless but conflicting dates and extra sessions fail',()=>{
 const l=links('2026-10-01',4);
 assert.equal(selectReportDay([...l,l[0]],true).length,4);
 assert.throws(()=>selectReportDay([...l,{...l[0],drawDate:'2026-10-02'}],true));
 assert.throws(()=>selectReportDay(links('2026-10-02',5),true));
 assert.throws(()=>selectReportDay(links('2026-10-02',2),true));
 assert.throws(()=>selectReportDay(links('2026-10-02',2)));
});
test('require distinct named sessions, common date, non-regression and retained groups',()=>{
 validateReportContinuity(reports('2026-10-02'),reports('2026-10-01'));
 const old=reports('2026-10-01');
 for(const rows of [old.slice(0,3),[...old.slice(0,3),old[0]],old.map((r,i)=>i? r:{...r,drawingSession:null}),old.map((r,i)=>i?r:{...r,drawDate:'2026-10-02'})]) assert.throws(()=>validateReportContinuity(rows,old));
 assert.throws(()=>validateReportContinuity(old,reports('2026-10-02')));
 assert.throws(()=>validateReportContinuity(old,[...old,{gameName:'Powerball',drawingSession:null,drawDate:'2026-09-30'}]));
});
test('partial January session uses only the same game’s prior year archive',()=>{
 const base='https://example.com/game/';
 const option='<option value="/game/index.html_123.html"\n>2026</option>';
 const partial=links('2027-01-01',2);
 assert.equal(priorYearIndex(option,partial,base),base+'index.html_123.html');
 assert.equal(priorYearIndex(option,links('2027-01-01',4),base),null);
 assert.equal(priorYearIndex(option,links('2027-02-01',2),base),null);
 assert.equal(priorYearIndex(option,[...partial,...links('2026-12-31',4)],base),null);
 for(const bad of ['',option+option,option.replace('/game/','https://other.example/game/'),option.replace('2026','2025')])
  assert.throws(()=>priorYearIndex(bad,partial,base));
});
