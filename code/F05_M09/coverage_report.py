from pathlib import Path


ROOT = Path(__file__).resolve().parent
EXPECTED_SUFFIX = ('code', 'F05_M09', 'lib', 'levels.dart')
EXPECTED_SOURCE = ROOT / 'lib' / 'levels.dart'


def canonical_lcov(file, *, current):
    lines = file.read_text(encoding='utf-8').splitlines()
    indexes = [i for i, line in enumerate(lines) if line.startswith('SF:')]
    if len(indexes) != 1:
        raise RuntimeError('LCOV tam bir kaynak kaydı içermeli')
    index = indexes[0]
    path = Path(lines[index][3:].replace('\\', '/'))
    if (
        not path.is_absolute()
        or path.parts[-len(EXPECTED_SUFFIX):] != EXPECTED_SUFFIX
        or (current and path.resolve() != EXPECTED_SOURCE.resolve())
    ):
        raise RuntimeError('LCOV kaynağı beklenen levels.dart dosyası değil')
    lines[index] = 'SF:' + '/'.join(EXPECTED_SUFFIX)
    return lines


def main():
    source = ROOT / '.dart_tool/coverage/lcov.info'
    if not source.is_file():
        raise SystemExit('Önce coverage üret: dart test --coverage=.dart_tool/coverage ve format_coverage komutu')
    current = canonical_lcov(source, current=True)
    lines = {}
    for line in current:
        if line.startswith('DA:'):
            number, hits, *_ = line[3:].split(',')
            lines[int(number)] = int(hits)
    if not lines:
        raise RuntimeError('levels.dart için gerçek LCOV satır verisi bulunamadı')
    hit = sum(count > 0 for count in lines.values())
    print(f'Line coverage lib/levels.dart: {hit}/{len(lines)} ({100*hit/len(lines):.1f}%)')
    print('Bu ölçüm satır yürütümüdür; branch/matcher kalitesi ve crash tutarlılığı kanıtı değildir.')


if __name__ == '__main__':
    main()
