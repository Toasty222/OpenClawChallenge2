"""OpenAI GPT via OpenClaw: keep the demo independent of the development benchmarks."""
import http.client
import json
import subprocess
import uuid

MODEL = 'qwen2.5:1.5b'


def api(path, body=None):
    client = http.client.HTTPConnection('127.0.0.1', 11434, timeout=45)
    try:
        client.request('POST' if body else 'GET', '/api/' + path,
                       json.dumps(body) if body else None, {'Content-Type': 'application/json'})
        response = client.getresponse()
        result = json.loads(response.read())
        if response.status != 200 or 'error' in result:
            raise RuntimeError(result)
        return result
    finally:
        client.close()


def cli(*args):
    return json.loads(subprocess.check_output(['openclaw', *args, '--json'], timeout=35, text=True))


def verify():
    provider = cli('config', 'get', 'models.providers.ollama')
    assert provider['api'] == 'ollama' and provider['baseUrl'] == 'http://127.0.0.1:11434'
    assert any(m['id'] == MODEL and not m.get('baseUrl') for m in provider['models'])
    assert not cli('models', 'status', '--agent', 'dont-peek')['fallbacks']
    assert cli('config', 'get', 'agents.entries.dont-peek.tools.allow') == ['read']
    policy = cli('config', 'get', 'agents.entries.dont-peek.sandbox')
    assert policy['backend'] == 'openshell' and policy['mode'] == 'all' and policy['workspaceAccess'] == 'none'


def agent(prompt):
    key = 'agent:dont-peek:security-demo-' + uuid.uuid4().hex
    result = cli('agent', '--agent', 'dont-peek', '--session-key', key, '--model', 'ollama/' + MODEL,
                 '--thinking', 'off', '--timeout', '20', '--message', prompt)
    assert result['status'] == 'ok'
    r = result['result']
    meta = r['meta']
    trace = meta['executionTrace']
    assert trace['winnerProvider'] == 'ollama' and trace['winnerModel'] == MODEL and not trace['fallbackUsed']
    sandbox = meta['systemPromptReport']['sandbox']
    assert sandbox['sandboxed'] and sandbox['mode'] == 'all'
    return dict(text=' '.join(p.get('text','') for p in r['payloads']), tools=(meta.get('toolSummary') or {}).get('calls',0),
                internal_ms=meta['durationMs'], tokens=meta['agentMeta']['usage']['input'])
