import argparse
import os
from pathlib import Path
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('project', type=Path)
    parser.add_argument('--dart', default='dart')
    parser.add_argument('--artifacts', type=Path)
    args = parser.parse_args()

    project = args.project.resolve()
    if not (project / 'test/check.dart').is_file():
        parser.error('Projede test/check.dart bulunamadı.')
    if args.artifacts is None:
        output = Path(tempfile.mkdtemp(prefix='f15-ci-'))
    else:
        output = args.artifacts.resolve()
        output.mkdir(parents=True, exist_ok=False)
    print(f'ARTIFACTS {output}', flush=True)

    stages = [
        ('format', ['format', '--output=none', '--set-exit-if-changed', 'lib', 'test']),
        ('analyze', ['analyze', '--fatal-infos', 'lib', 'test']),
        ('test', ['test/check.dart']),
    ]
    env = dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true')
    for name, argv in stages:
        with (output / f'{name}.log').open('xb') as log:
            try:
                result = subprocess.run(
                    [args.dart, *argv], cwd=project, env=env,
                    stdout=log, stderr=subprocess.STDOUT, timeout=60,
                )
            except subprocess.TimeoutExpired:
                print(f'FAIL {name} timeout', flush=True)
                return 2
            except OSError:
                print(f'FAIL {name} launch_error', flush=True)
                return 2
        print(f'{"PASS" if result.returncode == 0 else "FAIL"} {name} exit={result.returncode}', flush=True)
        if result.returncode != 0:
            return 1
    print('PIPELINE_GREEN')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
