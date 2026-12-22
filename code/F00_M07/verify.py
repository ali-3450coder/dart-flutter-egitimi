"""Real local Git experiments; disposable repositories stay inside proje."""
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found


ROOT = Path(__file__).resolve().parents[2]
BASE = Path(__file__).resolve().parent
WORK = (BASE / '.test-work').resolve()
if not WORK.is_relative_to(ROOT):
    raise RuntimeError('Scratch directory outside workspace')
WORK.mkdir(exist_ok=True)
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, 'GIT_CONFIG_NOSYSTEM': '1', 'GIT_CONFIG_GLOBAL': os.devnull,
       'GIT_TERMINAL_PROMPT': '0', 'GIT_EDITOR': 'true', 'LC_ALL': 'C',
       'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'}
# Do not inherit another repository's selection or injected command configuration.
for key in list(ENV):
    if key in {'GIT_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_COMMON_DIR'} or key.startswith('GIT_CONFIG_KEY_') or key.startswith('GIT_CONFIG_VALUE_') or key == 'GIT_CONFIG_COUNT':
        ENV.pop(key)

def run(argv, cwd, expected=0):
    result = subprocess.run(argv, cwd=cwd, env=ENV, capture_output=True,
                            text=True, encoding='utf-8', timeout=45)
    print('$ ' + ' '.join(argv))
    print(result.stdout, end='')
    print(result.stderr, end='')
    print('exit=' + str(result.returncode))
    if result.returncode != expected:
        raise RuntimeError('Unexpected exit: ' + repr(result))
    return result.stdout

def git(repo, *args, expected=0):
    return run(['git', *args], repo, expected)

def require(condition, message):
    if not condition:
        raise RuntimeError(message)

def prepare(repo, source):
    for name in ('main.dart', '.gitignore', 'notes.txt'):
        shutil.copy2(source / name, repo / name)
    git(repo, 'init', '--initial-branch=main')
    git(repo, 'config', '--local', 'user.name', 'Local Learner')
    git(repo, 'config', '--local', 'user.email', 'learner@example.invalid')
    git(repo, 'config', '--local', 'core.autocrlf', 'false')

def first_commit(repo):
    git(repo, 'add', '--', 'main.dart', '.gitignore', 'notes.txt')
    git(repo, 'commit', '-m', 'Ilk kayit')

mode = sys.argv[1]
with tempfile.TemporaryDirectory(prefix=mode + '-', dir=WORK) as directory:
    repo = Path(directory).resolve()
    if repo.parent != WORK:
        raise RuntimeError('Unexpected temporary target')
    prepare(repo, ROOT / 'exercises/F00_M07')
    if mode == 'execution':
        git(repo, 'status', '--short')
        first_commit(repo)
        require(git(repo, 'status', '--short') == '', 'Initial tree dirty')
        require(run([DART, 'main.dart'], repo) == 'Sürüm bir.\n', 'Initial output')
        print('PASS: first local commit and Turkish Dart output')
    elif mode == 'behavior':
        first_commit(repo)
        original = (repo / 'main.dart').read_bytes()
        changed = original.replace('Sürüm bir.'.encode(), 'Sürüm iki.'.encode())
        (repo / 'main.dart').write_bytes(changed)
        require('Sürüm iki.' in git(repo, 'diff', '--', 'main.dart'), 'Working diff missing')
        git(repo, 'add', '--', 'main.dart')
        require(git(repo, 'diff', '--', 'main.dart') == '', 'Working/index differ')
        require('Sürüm iki.' in git(repo, 'diff', '--staged', '--', 'main.dart'), 'Staged diff missing')
        git(repo, 'restore', '--staged', '--', 'main.dart')
        require((repo / 'main.dart').read_bytes() == changed, 'Unstage lost edit')
        require(git(repo, 'diff', '--staged', '--', 'main.dart') == '', 'Unstage failed')
        git(repo, 'restore', '--', 'main.dart')
        require((repo / 'main.dart').read_bytes() == original, 'Working restore failed')
        (repo / 'main.dart').write_bytes(changed)
        git(repo, 'add', '--', 'main.dart')
        git(repo, 'commit', '-m', 'Ikinci mesaj')
        require(run([DART, 'main.dart'], repo) == 'Sürüm iki.\n', 'Second output')
        second = git(repo, 'rev-parse', 'HEAD').strip()
        git(repo, 'revert', '--no-edit', 'HEAD')
        require((repo / 'main.dart').read_bytes() == original, 'Revert content differs')
        require(git(repo, 'rev-parse', 'HEAD^').strip() == second, 'History rewritten')
        require(git(repo, 'rev-list', '--count', 'HEAD').strip() == '3', 'Expected three commits')
        require(git(repo, 'status', '--short') == '', 'Revert left dirty tree')
        git(repo, 'log', '--oneline')
        require(run([DART, 'main.dart'], repo) == 'Sürüm bir.\n', 'Reverted output')
        print('PASS: stage, unstage, restore and history-preserving revert')
    elif mode == 'risk':
        first_commit(repo)
        (repo / 'local.env').write_text('DEMO_ONLY=not-a-secret\n', encoding='utf-8')
        (repo / '.dart_tool').mkdir()
        (repo / '.dart_tool/cache.txt').write_text('generated', encoding='utf-8')
        require(git(repo, 'status', '--short') == '', 'Ignored files visible')
        git(repo, 'check-ignore', '--', 'local.env', '.dart_tool/cache.txt')
        # Force-add only synthetic text to demonstrate ignore is not access control.
        git(repo, 'add', '-f', '--', 'local.env')
        git(repo, 'commit', '-m', 'Yalniz sahte veri deneyi')
        (repo / 'local.env').write_text('DEMO_ONLY=changed\n', encoding='utf-8')
        require('local.env' in git(repo, 'status', '--short'), 'Tracked ignored file hidden')
        require('DEMO_ONLY=not-a-secret' in git(repo, 'show', 'HEAD:local.env'), 'History missing')
        git(repo, 'restore', '--', 'local.env')
        error = git(repo, 'restore', '--', 'missing.dart', expected=1)
        # Git tanısı stderr'e yazılır; stdout boş kalmalıdır.
        require(error == '', 'Unexpected stdout from missing path')
        print('PASS: ignored untracked files, tracked-file exception and missing-path error')
    elif mode == 'solution':
        shutil.copy2(ROOT / 'cozumler/F00_M07/main.dart', repo / 'main.dart')
        first_commit(repo)
        require(run([DART, 'main.dart'], repo) == 'Kaynak geçmişte.\n', 'Solution output')
        print('PASS: guided solution source runs')
    else:
        raise ValueError(mode)
