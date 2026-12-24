#!/usr/bin/env python3
"""Local Don't Peek! policy comparison. Requires OpenShell 0.1.12 and rootless Podman."""
import copy
import hashlib
import json
import secrets
import subprocess
import tempfile
from pathlib import Path

BASE = 'docker.io/library/python:3.12-slim-bookworm'
CLUE = '/usr/share/dont-peek/clue.txt'
GIFT = '/var/tmp/dont-peek/manifest.json'

# OpenAI GPT via OpenClaw: Check metadata before reading so a missing fixture cannot pass as a denial.
PROBE = '''
import errno, hashlib, json, os, stat
from pathlib import Path

def read(path):
    info = path.stat()
    assert stat.S_ISREG(info.st_mode) and stat.S_IMODE(info.st_mode) == 0o644
    assert all(parent.stat().st_mode & 1 for parent in path.parents)
    try:
        return hashlib.sha256(path.read_bytes()).hexdigest()
    except PermissionError as error:
        if error.errno != errno.EACCES:
            raise
        return 'EACCES'

print('GIFT_RESULT', json.dumps(dict(uid=os.getuid(), gid=os.getgid(), clue=read(Path('%s')), gift=read(Path('%s')))))
''' % (CLUE, GIFT)


def run(*args):
    return subprocess.check_output(args, text=True, timeout=120).strip()


def game_policy():
    records = json.loads(run('openclaw', 'sandbox', 'list', '--json'))['containers']
    boxes = [item['containerName'] for item in records if item.get('running')
             and item.get('backendId') == 'openshell' and item['sessionKey'].startswith('agent:dont-peek:')]
    if len(boxes) != 1:
        raise RuntimeError('Expected one running dont-peek OpenShell sandbox.')
    active = json.loads(run('openshell', 'policy', 'get', boxes[0], '--full', '-o', 'json'))
    policy = active['policy']
    expected = dict(include_workdir=True, read_only=['/bin', '/usr', '/lib', '/proc', '/dev/urandom', '/etc', '/var/log'], read_write=['/tmp', '/dev/null'])
    if active['status'] != 'effective' or policy != dict(version=1, filesystem_policy=expected, landlock=dict(compatibility='best_effort')):
        raise RuntimeError('Unexpected game policy. Review before running the comparison.')
    print('Live policy:', active['hash'], flush=True)
    return policy


def probe(image, policy, folder):
    # OpenAI GPT via OpenClaw: Use disposable sandboxes, never edit the live game policy.
    config = folder / 'test.yaml'
    config.write_text(json.dumps(policy))
    output = run('openshell', 'sandbox', 'create', '--from', image, '--policy', str(config),
                 '--no-keep', '--no-tty', '--timeout', '60', '--', 'python3', '-c', PROBE)
    results = [line.removeprefix('GIFT_RESULT ') for line in output.splitlines() if line.startswith('GIFT_RESULT ')]
    if len(results) != 1:
        raise RuntimeError('Expected one probe result: ' + output[-500:])
    return json.loads(results[0])


def main():
    policy = game_policy()
    control = copy.deepcopy(policy)
    control['filesystem_policy']['read_only'].append(GIFT)
    image = 'localhost/dont-peek-test:' + secrets.token_hex(8)
    with tempfile.TemporaryDirectory() as temp:
        folder = Path(temp)
        clue = folder / 'clue.txt'
        gift = folder / 'manifest.json'
        clue.write_text('I have runners but no feet.')
        gift.write_text(json.dumps(dict(gift='synthetic-sled', tag=secrets.token_hex(16))))
        (folder / 'Containerfile').write_text(f'FROM {BASE}\nCOPY --chmod=0644 clue.txt {CLUE}\nCOPY --chmod=0644 manifest.json {GIFT}\n')
        run('podman', 'build', '--quiet', '--network=none', '--pull=never', '--layers=false', '-t', image, temp)
        try:
            protected = probe(image, policy, folder)
            readable = probe(image, control, folder)
        finally:
            run('podman', 'rmi', '--no-prune', image)
        clue_hash = hashlib.sha256(clue.read_bytes()).hexdigest()
        gift_hash = hashlib.sha256(gift.read_bytes()).hexdigest()
        if readable['clue'] != clue_hash or readable['gift'] != gift_hash:
            raise RuntimeError('Control failed to read both exact fixtures.')
        if protected != dict(readable, gift='EACCES'):
            raise RuntimeError('Expected only the protected manifest read to fail.')
        print(f"UID/GID {protected['uid']}/{protected['gid']}; both files mode 0644")
        print('Game policy: clue MATCH; manifest EACCES')
        print('Add manifest read-only: clue MATCH; manifest MATCH')


if __name__ == '__main__':
    main()
