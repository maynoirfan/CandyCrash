"""Idempotently seed public GitHub milestones and task issues from the tracked docs."""
import json
from pathlib import Path
import subprocess

repo = 'repos/maynoirfan/CandyCrash'
docs = Path(__file__).resolve().parents[1] / 'docs'


def api(path, **fields):
    cmd = ['gh', 'api', repo + path]
    if fields:
        cmd.extend(['--method', 'POST', '--input', '-'])
    elif path:
        cmd.extend(['--paginate', '--jq', '.[] | @json'])
        return [json.loads(line) for line in subprocess.check_output(cmd, text=True).splitlines()]
    return json.loads(subprocess.check_output(cmd, input=json.dumps(fields) if fields else None, text=True))


def rows(file):
    for line in (docs / file).read_text().splitlines():
        if line.startswith('| M'):
            yield [v.strip() for v in line.strip('|').split('|')]


if __name__ == '__main__':
    if api('')['visibility'] != 'public':
        raise SystemExit('Expected the public CandyCrash repository')
    milestones = {m['title'].split(' ')[0]: m['number'] for m in api('/milestones?state=all')}
    for gate, name, evidence in rows('MASTER_PLAN.md'):
        if gate not in milestones:
            milestones[gate] = api('/milestones', title=f'{gate} {name}', description=evidence)['number']
    existing = {item['title'] for item in api('/issues?state=all') if 'pull_request' not in item}
    for gate, owner, title, acceptance in rows('BACKLOG.md'):
        if title not in existing:
            issue = api('/issues', title=title, milestone=milestones[gate],
                        body=f'Owner role: {owner}\n\n- [ ] {acceptance}\n\nFollow AGENTS.md.')
            print(issue['html_url'])
