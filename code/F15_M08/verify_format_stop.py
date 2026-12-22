from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


def main():
    lab = Path(__file__).resolve().parent / 'ci_lab'
    with TemporaryDirectory(prefix='f15-format-') as tmp:
        root = Path(tmp)
        project = root / 'project'
        (project / 'lib').mkdir(parents=True)
        (project / 'test').mkdir()
        source = project / 'lib/reservation.dart'
        raw = b'bool canReserve(int capacity,int reserved){return reserved<capacity;}\n'
        source.write_bytes(raw)
        (project / 'test/check.dart').write_bytes((lab / 'test/check.dart').read_bytes())
        artifacts = root / 'logs'
        result = subprocess.run(
            [sys.executable, '-X', 'utf8', str(lab / 'pipeline.py'), str(project),
             '--dart', sys.argv[1], '--artifacts', str(artifacts)],
            capture_output=True, text=True, encoding='utf-8', timeout=90,
        )
        print(result.stdout, end='')
        print(result.stderr, end='', file=sys.stderr)
        if (result.returncode != 1 or 'FAIL format exit=1' not in result.stdout
                or {p.name for p in artifacts.iterdir()} != {'format.log'}
                or source.read_bytes() != raw):
            return 1
        print('FORMAT_RED_SOURCE_UNCHANGED_LATER_STAGES_SKIPPED')
        return 0


if __name__ == '__main__':
    raise SystemExit(main())
