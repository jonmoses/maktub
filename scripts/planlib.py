#!/usr/bin/env python3
"""Parse a Maktub plan. Standard library only."""
import os
import re
import subprocess
from dataclasses import dataclass, field

RESERVED = ('foundation', 'integration')
FIELDS = ('Track', 'Model', 'Depends on', 'Files', 'Interfaces', 'Test')
MODELS = ('sonnet', 'opus-low', 'opus-medium')
HEAD = re.compile(r'^## Task (\d+): (.*)$')
FIELD = re.compile(r'^\*\*(Track|Model|Depends on|Files|Interfaces|Test):\*\*\s*(.*)$')
BULLET = re.compile(r'^(\s*)-\s*(Create|Modify|Test|Produces|Consumes):\s*(.*)$')
SUB = re.compile(r'^\s+-\s+(.*)$')
SPANS = re.compile(r'`([^`]+)`')


@dataclass
class Track:
    name: str
    tasks: list
    runs: str


@dataclass
class Task:
    n: int
    name: str
    track: str = None
    model: str = None
    test: str = None
    depends: list = field(default_factory=list)
    files: list = field(default_factory=list)
    produces: list = field(default_factory=list)
    consumes: list = field(default_factory=list)
    present: set = field(default_factory=set)
    body: str = ''


@dataclass
class Plan:
    path: str
    title: str = ''
    branch: str = None
    suite: str = None
    goals: list = field(default_factory=list)
    tracks: list = field(default_factory=list)
    tasks: list = field(default_factory=list)
    prose: str = ''


def kind(name):
    return name if name in RESERVED else 'parallel'


def repo_root(path):
    d = os.path.dirname(os.path.abspath(path))
    try:
        r = subprocess.run(['git', '-C', d, 'rev-parse', '--show-toplevel'], capture_output=True, text=True, check=True)
        return r.stdout.strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return d


def ident(span):
    return re.split(r'[\s(]', span.strip(), maxsplit=1)[0]


def norm(path):
    path = path.strip().strip('`').strip()
    path = re.sub(r':\d+(-\d+)?$', '', path)
    return path.rstrip('/') if len(path) > 1 else path


def files_overlap(a, b):
    a, b = norm(a), norm(b)
    return a == b or a.startswith(b + '/') or b.startswith(a + '/')


def strip_fences(text):
    """Drop fenced code. A fence closes only on a line of at least as many backticks and nothing else."""
    out, fence = [], 0
    for line in text.split('\n'):
        m = re.match(r'^(`{3,})', line)
        if m and not fence:
            fence = len(m.group(1))
            continue
        if m and len(m.group(1)) >= fence and not line.strip('`').strip():
            fence = 0
            continue
        if not fence:
            out.append(line)
    return '\n'.join(out)


def _tracks(prose):
    sec = re.search(r'^## Tracks\s*$(.*?)(?=^## |\Z)', prose, re.M | re.S)
    tracks = []
    if not sec:
        return tracks
    for row in sec.group(1).split('\n'):
        row = row.strip()
        if not row.startswith('|'):
            continue
        cells = [c.strip() for c in row.strip('|').split('|')]
        if len(cells) < 3 or cells[0] in ('', 'Track') or set(cells[0]) <= set('-: '):
            continue
        tracks.append(Track(cells[0], [int(x) for x in re.findall(r'\d+', cells[1])], cells[2]))
    return tracks


def _goals(prose):
    sec = re.search(r'^## Goal\s*$(.*?)(?=^## |\Z)', prose, re.M | re.S)
    if not sec:
        return []
    return [l[2:].strip() for l in sec.group(1).split('\n') if l.startswith('- ')]


def parse(path):
    text = open(path, encoding='utf-8').read().replace('\r\n', '\n')
    plan = Plan(path=path)
    m = re.search(r'^# (.+)$', text, re.M)
    plan.title = m.group(1).strip() if m else ''
    m = re.search(r'^\*\*Branch:\*\*\s*(\S+)', text, re.M)
    plan.branch = m.group(1).strip('`') if m else None
    m = re.search(r'^\*\*Suite:\*\*[ \t]*(.+)$', text, re.M)
    plan.suite = m.group(1).strip().strip('`').strip() if m else None
    plan.prose = strip_fences(text)
    plan.goals = _goals(plan.prose)
    plan.tracks = _tracks(plan.prose)
    task = section = target = None
    for line in plan.prose.split('\n'):
        h = HEAD.match(line)
        if h:
            task = Task(int(h.group(1)), h.group(2).strip())
            plan.tasks.append(task)
            section = target = None
            continue
        if task is None:
            continue
        if line.startswith('## '):
            task = None
            continue
        task.body += line + '\n'
        f = FIELD.match(line)
        if f:
            section, rest = f.group(1), f.group(2).strip()
            task.present.add(section)
            target = None
            if section == 'Track':
                task.track = rest or None
            elif section == 'Model':
                task.model = rest or None
            elif section == 'Test':
                task.test = rest.strip('`').strip() or None
            elif section == 'Depends on':
                task.depends = [int(x) for x in re.findall(r'Task (\d+)', rest)]
            continue
        b = BULLET.match(line)
        if b and not b.group(1) and section == 'Files' and b.group(2) in ('Create', 'Modify', 'Test'):
            task.files.append(norm(b.group(3)))
            continue
        if b and not b.group(1) and section == 'Interfaces' and b.group(2) in ('Produces', 'Consumes'):
            target = task.produces if b.group(2) == 'Produces' else task.consumes
            target.extend(SPANS.findall(b.group(3)))
            continue
        s = SUB.match(line)
        if s and target is not None and section == 'Interfaces':
            target.extend(SPANS.findall(s.group(1)))
    return plan
