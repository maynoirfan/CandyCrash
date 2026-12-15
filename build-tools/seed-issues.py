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
    else:
        cmd.extend(['--paginate', '--slurp'])
    result = json.loads(subprocess.check_output(cmd, input=json.dumps(fields) if fields else None, text=True))
    if fields:
        return result
    if not path:
        return result[0]
    return [item for page in result for item in page]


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
