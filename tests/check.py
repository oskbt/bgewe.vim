"""Compare this plugin with the original bgewe_key.vim, case by case.

    python tests/check.py            every editor found (nvim, vim)
    python tests/check.py nvim       one editor
    python tests/check.py real       Neovim started with your own config instead of -u NONE
    BGEWE_VIM=C:/path/to/vim.exe     use this Vim

tests/run.vim runs the same key sequences against the original script and against the plugin.
Each case records where the cursor is, the mode, the selected text, the marks, the registers,
'selection', the command history, the jump list and whether the buffer changed.
Any difference is a failure.
"""
import collections
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace('\\', '/')
OUT = os.path.join(ROOT, 'tests', 'out')


def editors(wanted):
    found = {}
    if shutil.which('nvim'):
        found['nvim'] = [shutil.which('nvim'), '--headless']
    vim = os.environ.get('BGEWE_VIM') or shutil.which('vim')
    if vim:
        found['vim'] = [vim, '-N', '--not-a-term', '-T', 'dumb']
    if 'real' in wanted:
        return {'real': found['nvim']} if 'nvim' in found else {}
    return {k: v for k, v in found.items() if not wanted or k in wanted}


def run(name, cmd, impl):
    out = os.path.join(OUT, '%s-%s.txt' % (name, impl)).replace('\\', '/')
    if os.path.exists(out):
        os.remove(out)
    env = dict(os.environ, BGEWE_IMPL=impl, BGEWE_OUT=out, BGEWE_ROOT=ROOT, BGEWE_REAL='1' if name == 'real' else '')
    config = [] if name == 'real' else ['-u', 'NONE', '-i', 'NONE']
    subprocess.run(cmd + config + ['-n', '-S', ROOT + '/tests/run.vim'],
                   env=env, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                   timeout=900)
    if not os.path.exists(out):
        sys.exit('%s: the %s run wrote no results' % (name, impl))
    rows = collections.OrderedDict()
    with open(out, encoding='utf-8', errors='replace') as f:
        for line in f:
            key, _, value = line.rstrip('\n').partition('\t')
            rows[key] = value
    return rows


def options(name, cmd):
    """The options the original script did not have: tests/options.vim holds the expected values."""
    out = os.path.join(OUT, '%s-options.txt' % name).replace('\\', '/')
    if os.path.exists(out):
        os.remove(out)
    env = dict(os.environ, BGEWE_OUT=out, BGEWE_ROOT=ROOT)
    subprocess.run(cmd + ['-u', 'NONE', '-i', 'NONE', '-n', '-S', ROOT + '/tests/options.vim'],
                   env=env, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                   timeout=300)
    if not os.path.exists(out):
        print('%s: the options run wrote no results' % name)
        return True
    lines = open(out, encoding='utf-8', errors='replace').read().splitlines()
    print('%s options: %s' % (name, lines[-1]))
    for line in lines[:-1]:
        if not line.startswith('ok'):
            print('  ' + line[:200])
    return not lines[-1].endswith(', 0 failed')


def main():
    os.makedirs(OUT, exist_ok=True)
    failed = False
    found = editors(sys.argv[1:])
    if not found:
        sys.exit('no editor found')
    for name, cmd in found.items():
        want = run(name, cmd, 'original')
        got = run(name, cmd, 'plugin')
        diffs = [k for k in want if got.get(k) != want[k]]
        missing = [k for k in got if k not in want]
        groups = collections.Counter(k.split('|')[0] + ' ' + k.split('|')[1].split(':')[0] for k in want)
        bad = collections.Counter(k.split('|')[0] + ' ' + k.split('|')[1].split(':')[0] for k in diffs)
        print('%s: %d cases, %d differ' % (name, len(want), len(diffs) + len(missing)))
        for g in groups:
            print('  %-20s %6d cases  %s' % (g, groups[g], 'ok' if not bad[g] else '%d DIFFER' % bad[g]))
        for k in diffs[:int(os.environ.get('BGEWE_SHOW', '6'))]:
            print('  ---', k)
            a = dict(p.split('=', 1) for p in want[k].split(' ; '))
            b = dict(p.split('=', 1) for p in got.get(k, '').split(' ; ') if '=' in p)
            for field in a:
                if a[field] != b.get(field):
                    print('      %-9s original %s' % (field, a[field][:110]))
                    print('      %-9s plugin   %s' % ('', str(b.get(field))[:110]))
        failed = failed or bool(diffs) or bool(missing)
        if name != 'real':
            failed = options(name, cmd) or failed
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
