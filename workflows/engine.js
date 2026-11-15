export const meta = {
  name: 'engine',
  description: 'Run a Maktub plan: implement and review each track, merge the tracks, review the branch',
  phases: [{ title: 'Foundation' }, { title: 'Tracks' }, { title: 'Merge' }, { title: 'Review' }],
}
const A = args, P = A.pluginRoot, str = { type: 'string' }, strs = { type: 'array', items: str }
const obj = p => ({ type: 'object', properties: p, required: Object.keys(p) })
const S = {
  impl: obj({ status: { enum: ['DONE', 'BLOCKED', 'NEEDS_CONTEXT'] }, base: str, head: str, commits: strs, red: str, tests: str, deviations: strs, question: { type: ['string', 'null'] } }),
  rev: obj({ findings: { type: 'array', items: obj({ severity: { enum: ['critical', 'important'] }, file: str, line: { type: 'integer' }, what: str, fix: str, plan_conflict: { type: 'boolean' } }) },
    suite: { enum: ['pass', 'fail', 'not run'] } }),
  integ: obj({ status: { enum: ['merged', 'conflict'] }, conflicts: { type: 'array', items: obj({ file: str, resolution: str }) } }),
}
const opts = (label, phase, schema, model, effort) => ({ label, phase, ...(schema && { schema }), model, ...(effort && { effort }), ...(A.agentType && { agentType: A.agentType }) })
const lines = (...l) => l.filter(Boolean).join('\n'), ret = "Return only the contract's return block."
const contract = r => `Contract: ${P}/contracts/${r}.md. Read it first.`, answer = k => A.answers && A.answers[k] && `Answer to your earlier question: ${A.answers[k]}`
const range = from => `Range: run ${P}/scripts/review-package ${A.plan} ${from} HEAD and read the file it prints.`
const fmt = f => `${f.severity} ${f.file}:${f.line} ${f.what}. Fix: ${f.fix}`, has = (l, x) => (l || []).includes(x)
const tasks = [], reviews = [], halted = [], ok = () => !halted.length
const halt = (track, task, question) => { halted.push({ track, task, question }) }
const stopped = name => halted.some(h => h.track === name), ask = (p, o) => agent(p, o).catch(() => null)
async function runTrack(tr, phase, off) {
  const name = tr.name, recs = [], noRed = [], briefs = `Briefs: ${tr.tasks.map(t => t.brief).join(', ')}`
  for (const t of tr.tasks) {
    const rec = { n: t.n, track: name, status: 'halted', commits: [], deviations: [] }
    tasks.push(rec); recs.push(rec)
    if (has(A.done, t.n)) { rec.status = 'done before this run'; continue }
    if (off || stopped(name)) { rec.status = `skipped: ${off ? 'run' : 'track'} halted`; continue }
    const [model, effort] = (t.model || '').split('-')
    const r = model && await ask(lines(`Implement Task ${t.n} of ${A.plan}.`, contract('implementer'), `Brief: ${t.brief}. Your requirements; exact values verbatim.`,
      `Worktree: ${tr.worktree}`, answer(t.n), ret), opts(`implement ${t.n}`, phase, S.impl, model, effort))
    if (!r || r.status !== 'DONE') { halt(name, t.n, r ? r.question || r.status : model ? 'the implementer returned nothing' : 'the task has no model'); continue }
    rec.status = 'complete'; rec.commits = r.commits; rec.deviations = r.deviations
    if (!/\S/.test(r.red) || /^none/i.test(r.red)) noRed.push(`Task ${t.n}: ${r.red || 'no failing run reported'}`)
  }
  if (off || stopped(name) || has(A.reviewed, name) || !(tr.kind === 'parallel' || (tr.kind === 'foundation' && A.tracks.length > 1))) return
  const rv = await ask(lines(`Review track ${name} of ${A.plan}.`, contract('reviewer'), briefs, `Worktree: ${tr.worktree}`,
    range(tr.kind === 'foundation' ? A.base : `$(git merge-base ${A.branch} HEAD)`),
    `Deviations the implementers reported: ${recs.flatMap(r => r.deviations).join(' | ') || 'none'}`, noRed.length && `Red: ${noRed.join(' | ')}`, answer(name), ret), opts(`review ${name}`, phase, S.rev, 'opus', 'medium'))
  if (!rv) return halt(name, 'review', 'the track reviewer returned nothing')
  const found = rv.findings.map(fmt), conflicts = rv.findings.filter(f => f.plan_conflict)
  if (conflicts.length && !answer(name)) return halt(name, 'review', conflicts.map(fmt).join(' | '))
  if (!found.length) return reviews.push({ track: name, findings: [], fixed: [] })
  const f = await ask(lines(`Fix the review findings on track ${name} of ${A.plan}.`, contract('implementer'), briefs, `Worktree: ${tr.worktree}`, `Findings: ${found.join(' | ')}`,
    answer(name), ret), opts(`fix ${name}`, phase, S.impl, 'opus', 'medium'))
  if (!f || f.status !== 'DONE') return halt(name, 'fix', f ? f.question || f.status : 'the fixer returned nothing')
  reviews.push({ track: name, findings: found, fixed: f.commits })
}
const kind = k => A.tracks.filter(tr => tr.kind === k), par = kind('parallel')
let merge = A.merged ? { status: 'merged', conflicts: [] } : null, review = null
phase('Foundation')
for (const tr of kind('foundation')) await runTrack(tr, 'Foundation')
if (par.length && ok()) {
  phase('Tracks')
  if (!A.merged && !await ask(lines(`In ${A.worktree} run: ${P}/scripts/tracks ${A.plan} --create`, 'Return its output.'), opts('create track worktrees', 'Tracks', null, 'sonnet', 'low')))
    halt('setup', 'setup', 'setup returned nothing; run scripts/tracks --create')
  else {
    const q = [...par]
    await parallel(Array.from({ length: Math.min(A.maxTracks || 4, q.length) }, () => async () => { while (q.length) await runTrack(q.shift(), 'Tracks') }))
  }
  if (ok() && !A.merged) {
    phase('Merge')
    const r = await ask(lines(`Integrate ${A.plan}: in ${A.worktree} merge into ${A.branch}, in this order: ${par.map(tr => tr.branch).join(', ')}.`, contract('integrator'), ret),
      opts('integrate', 'Merge', S.integ, 'opus', 'medium'))
    merge = r ? { status: r.status, conflicts: r.conflicts.map(c => `${c.file}: ${c.resolution}`) } : { status: 'conflict', conflicts: ['the integrator returned nothing'] }
  }
}
const go = () => ok() && (!merge || merge.status === 'merged')
for (const tr of [...par, ...kind('integration')]) if (!tasks.some(x => x.track === tr.name)) await runTrack(tr, 'Merge', !go())
if (go()) {
  phase('Review')
  const rv = await ask(lines(`Review the whole branch ${A.branch} of ${A.plan}.`, contract('reviewer'), `Worktree: ${A.worktree}`, range(A.base), `Suite: ${A.suite}. Run it once.`,
    `Fixed after track reviews, confirm each: ${[...A.fixed || [], ...reviews.flatMap(r => r.findings)].join(' | ') || 'none'}`, ret), opts('branch review', 'Review', S.rev, 'fable'))
  const found = rv ? rv.findings.map(fmt) : []
  const f = found.length && await ask(lines(`Fix the branch review findings on ${A.branch} of ${A.plan}.`, contract('implementer'), `Worktree: ${A.worktree}`,
    `Findings: ${found.join(' | ')}`, `Suite: ${A.suite}. Run it once after your fixes.`, ret), opts('branch fix', 'Review', S.impl, 'opus', 'medium'))
  const fixed = f && f.status === 'DONE'
  review = !rv ? { status: 'needs_fixes', findings: ['the branch reviewer returned nothing'], suite: 'fail', fix: null }
    : { status: !found.length && rv.suite === 'pass' ? 'approved' : fixed ? 'fixed' : 'needs_fixes', findings: found, suite: rv.suite, fix: fixed ? { base: f.base, head: f.head, commits: f.commits, tests: f.tests } : null }
}
return { tasks: tasks.sort((a, b) => a.n - b.n), reviews, halted, merge: ok() ? merge : null, review }
