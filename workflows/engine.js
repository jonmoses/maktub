export const meta = {
  name: 'engine',
  description: 'Run a Maktub plan: implement, review and fix every task per track, merge the tracks, review the branch',
  phases: [{ title: 'Foundation' }, { title: 'Tracks' }, { title: 'Integrate' }, { title: 'Review' }],
}
const A = args, str = { type: 'string' }, bool = { type: 'boolean' }, strs = { type: 'array', items: str }
const obj = p => ({ type: 'object', properties: p, required: Object.keys(p) })
const list = p => ({ type: 'array', items: obj(p) })
const S = {
  impl: obj({ status: { enum: ['DONE', 'DONE_WITH_CONCERNS', 'BLOCKED', 'NEEDS_CONTEXT'] }, base: str, head: str, commits: list({ sha: str, subject: str }),
    tests: str, concerns: strs, question: { type: ['string', 'null'] }, report: str }),
  rev: obj({ spec: { enum: ['ok', 'issues'] }, quality: { enum: ['approved', 'needs_fixes'] },
    findings: list({ severity: { enum: ['critical', 'important', 'minor'] }, file: str, line: { type: 'integer' }, what: str, why: str, fix: str, plan_conflict: bool }),
    verdicts: list({ finding: str, addressed: bool, note: str }), cannot_verify: strs, strengths: strs }),
  adj: obj({ rulings: list({ finding: str, ruling: { enum: ['fix', 'dismiss', 'defer'] }, why: str, cost_if_wrong: str, load_bearing: bool }) }),
  integ: obj({ status: { enum: ['merged', 'conflict'] }, merged: strs, conflicts: list({ file: str, resolution: str }), suite: { enum: ['pass', 'fail'] }, output: str }),
}
const opts = (label, phase, schema, tier) => ({ label, phase, ...(schema && { schema }), ...(A.agentType && { agentType: A.agentType }),
  ...(A.models[tier] && A.models[tier] !== 'agent' && { model: A.models[tier] }) })
const fmt = f => `${f.severity} ${f.file}:${f.line} ${f.what}`, key = f => `${f.file}:${f.line}`
const lines = (...l) => l.filter(Boolean).join('\n')
const rulings = [], halted = [], tasks = []
const halt = (tr, t, status, question) => { halted.push({ track: tr.name, task: t.n, status, question }); return null }
const head = (t, role) => [`Contract: ${A.contracts[role]}. Read it first.`, `Brief: ${t.brief}. Your requirements; exact values verbatim.`, `Report: ${t.report}`, `Constraints: ${A.constraints}`]
const implPrompt = (t, wt, round, findings) => lines(`Implement Task ${t.n} of ${A.plan}.`, ...head(t, 'implementer'), `Worktree: ${wt}`,
  'Earlier tasks produced: the Consumes names in your brief; their tasks are complete in this worktree.',
  `Rulings so far: ${rulings.join(' | ') || 'none'}`,
  round && `Fix round ${round} of ${A.fixCap}: address every finding in ${findings}, then update the report.`,
  A.answers && A.answers[t.n] && `Answer to your earlier question: ${A.answers[t.n]}`, "Return only the contract's status block.")
const revPrompt = (t, wt, base, hd, round) => lines(`Review Task ${t.n} of ${A.plan}.`, ...head(t, 'reviewer'), `Worktree: ${wt}`,
  `Range: ${base}..${hd}. Run ${A.pluginRoot}/scripts/review-package ${A.plan} ${base} ${hd} there and read the file it prints.`,
  `Findings file: ${A.workspace}/task-${t.n}-review-${round}.md`,
  round && `Re-review: a verdict for every finding in ${A.workspace}/task-${t.n}-review-${round - 1}.md; new findings only inside the range.`,
  "Return only the contract's return block.")
const open = (prev, rv, seen = new Set()) => [...prev.filter(f => !rv.verdicts.some(v => v.finding.includes(key(f)) && v.addressed)),
  ...rv.findings.filter(f => f.severity !== 'minor')].filter(f => !seen.has(key(f)) && seen.add(key(f)))
async function adjudicate(tr, t, findings, cannot, phase, rec) {
  if (!findings.length && !cannot.length) return findings
  const adj = await agent(lines(`Adjudicate Task ${t.n} of ${A.plan} against the spec ${A.spec}.`, ...head(t, 'adjudicator'), `Ledger: ${A.workspace}/progress.md`,
    `Findings: ${findings.map(fmt).join(' | ') || 'none'}`, `Cannot verify: ${cannot.join(' | ') || 'none'}`, "Return only the contract's return block."),
    opts(`adjudicate ${t.n}`, phase, S.adj, 'escalate'))
  if (!adj) return findings
  const keep = []
  for (const r of adj.rulings) {
    rulings.push(`Task ${t.n}: ruling: ${r.finding}; ${r.ruling}; ${r.why}; cost if wrong: ${r.cost_if_wrong}`)
    if (r.load_bearing) return halt(tr, t, 'ADJUDICATED', `${r.finding}: ${r.why}. Cost if wrong: ${r.cost_if_wrong}`)
    const f = findings.find(x => r.finding.includes(key(x)))
    if (f && r.ruling === 'fix') keep.push(f)
    else if (r.ruling !== 'dismiss') rec.deferred.push(`${r.ruling}: ${r.finding}`)
  }
  return keep
}
async function runTask(tr, t, phase) {
  const rec = { n: t.n, track: tr.name, status: 'halted', rounds: 0, commits: [], deferred: [] }
  tasks.push(rec)
  if (A.done && A.done.includes(t.n)) { rec.status = 'done before this run'; return }
  const file = r => `${A.workspace}/task-${t.n}-review-${r}.md`
  let round = 0, todo = [], impl = await agent(implPrompt(t, tr.worktree, 0), opts(`implement ${t.n}`, phase, S.impl, 'implement'))
  for (;;) {
    if (!impl || impl.status === 'BLOCKED' || impl.status === 'NEEDS_CONTEXT') return halt(tr, t, impl ? impl.status : 'LOST', impl ? impl.question : 'the implementer returned nothing')
    rec.commits.push(...impl.commits.map(c => c.sha)); rec.deferred.push(...impl.concerns.map(c => `concern: ${c}`))
    const rv = await agent(revPrompt(t, tr.worktree, impl.base, impl.head, round), opts(`review ${t.n}.${round}`, phase, S.rev, 'review'))
    if (!rv) return halt(tr, t, 'LOST', 'the reviewer returned nothing')
    rec.deferred.push(...rv.findings.filter(f => f.severity === 'minor').map(fmt))
    todo = open(todo, rv)
    const last = round === A.fixCap
    const ruled = await adjudicate(tr, t, todo.filter(f => last || f.plan_conflict), rv.cannot_verify, phase, rec)
    if (ruled === null) return
    todo = last ? ruled : [...todo.filter(f => !f.plan_conflict), ...ruled]
    if (!todo.length || last) { rec.deferred.push(...todo.map(f => `unfixed at the cap: ${fmt(f)}`)); break }
    round++
    impl = await agent(implPrompt(t, tr.worktree, round, file(round - 1)), opts(`fix ${t.n}.${round}`, phase, S.impl, round === A.fixCap ? 'escalate' : 'implement'))
  }
  rec.status = 'complete'; rec.rounds = round
}
async function runTrack(tr, phase) {
  for (const t of tr.tasks) if (halted.some(h => h.track === tr.name)) tasks.push({ n: t.n, track: tr.name, status: 'skipped: track halted', rounds: 0, commits: [], deferred: [] })
  else await runTask(tr, t, phase)
}
const kind = k => A.tracks.filter(tr => tr.kind === k), ok = () => !halted.length
phase('Foundation')
for (const tr of kind('foundation')) await runTrack(tr, 'Foundation')
const par = kind('parallel')
let integration = null, finalReview = null
if (ok() && par.length) {
  phase('Tracks')
  const made = await agent(`In ${A.worktree} run: ${A.pluginRoot}/scripts/tracks ${A.plan} --create\nReturn its output.`, { ...opts('create track worktrees', 'Tracks', null, 'review'), effort: 'low' })
  if (!made) halted.push({ track: 'setup', task: 0, status: 'LOST', question: 'the setup agent returned nothing; run scripts/tracks --create by hand and resume' })
  else await parallel(par.map(tr => () => runTrack(tr, 'Tracks')))
  if (ok()) {
    phase('Integrate')
    const r = await agent(lines(`Integrate ${A.plan}: in ${A.worktree} merge into ${A.branch}, in this order: ${par.map(tr => tr.branch).join(', ')}.`,
      `Contract: ${A.contracts.integrator}. Read it first.`, `Constraints: ${A.constraints}`, "Return only the contract's return block."), opts('integrate', 'Integrate', S.integ, 'implement'))
    const bad = !r || r.status !== 'merged' || r.suite !== 'pass'
    integration = { status: bad ? 'conflict' : 'merged', conflicts: r ? [...r.conflicts.map(c => `${c.file}: ${c.resolution}`), ...(r.suite === 'fail' ? [`suite failed: ${r.output}`] : [])] : ['the integrator returned nothing'] }
  }
}
const merged = () => ok() && (!integration || integration.status === 'merged')
if (merged()) for (const tr of kind('integration')) await runTrack(tr, 'Integrate')
if (merged()) {
  phase('Review')
  const deferred = tasks.flatMap(t => t.deferred), br = r => `${A.workspace}/branch-review-${r}.md`
  const brPrompt = round => lines(`Review the whole branch ${A.branch} of ${A.plan} against the spec ${A.spec}.`, `Contract: ${A.contracts.reviewer}. Read it first.`, `Worktree: ${A.worktree}`, `Constraints: ${A.constraints}`,
    `Range: ${A.base}..HEAD. Run ${A.pluginRoot}/scripts/review-package ${A.plan} ${A.base} HEAD there and read the file it prints.`,
    `Review focus: the plan's Review focus section. Already deferred: ${deferred.join(' | ') || 'nothing'}.`, `Findings file: ${br(round)}`,
    round && `Re-review: a verdict for every finding in ${br(0)}.`, "Return only the contract's return block.")
  let rv = await agent(brPrompt(0), opts('branch review', 'Review', S.rev, 'escalate'))
  let todo = rv ? open([], rv) : []
  if (todo.length) {
    const fix = await agent(lines(`Fix the branch review findings on ${A.branch} of ${A.plan}.`, `Contract: ${A.contracts.implementer}. Read it first.`, `Brief: ${br(0)}. Fix every finding in it.`,
      `Report: ${A.workspace}/branch-fix-report.md`, `Worktree: ${A.worktree}`, `Constraints: ${A.constraints}`, "Return only the contract's status block."), opts('branch fix', 'Review', S.impl, 'implement'))
    const rr = fix && await agent(brPrompt(1), opts('branch re-review', 'Review', S.rev, 'escalate'))
    if (rr) { rv = rr; todo = open(todo, rr) }
  }
  finalReview = { status: todo.length ? 'needs_fixes' : 'approved', findings: [...todo.map(fmt), ...(rv ? rv.findings.filter(f => f.severity === 'minor').map(f => `minor: ${fmt(f)}`) : [])] }
}
return { tasks: tasks.sort((a, b) => a.n - b.n), halted, integration, finalReview }
