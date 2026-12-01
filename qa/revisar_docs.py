"""Checks that the documentation still matches the repository. Fails (exit 1) when:

- a Markdown link to a file of the repository points to a file that does not exist, or
- a catalog misses a file: every script of scripts/ in scripts/README.md, every file of qa/ in qa/README.md
  and every document of docs/ in docs/README.md (the ones of docs/calidad/ also in docs/calidad/README.md).

    python -X utf8 qa/revisar_docs.py

Only the standard library. What it cannot check (figures, dates, versions written by hand) is listed in
"Cómo se mantiene esta documentación" of docs/README.md.
"""
import io
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), os.pardir))
SKIP_DIRS = {'.git', 'node_modules', '.expo', 'dist', 'coverage', '__pycache__', 'GPX', '.agents', 'dist-mobile'}
LINK = re.compile(r'\]\(([^)#\s]+)(?:#[^)]*)?\)')


def read(path):
    return io.open(path, encoding='utf-8').read()


def markdown_files():
    for folder, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            if name.endswith('.md'):
                yield os.path.join(folder, name)


def broken_links():
    for path in markdown_files():
        for match in LINK.finditer(read(path)):
            target = match.group(1)
            if target.startswith(('http://', 'https://', 'mailto:')):
                continue
            if not os.path.exists(os.path.normpath(os.path.join(os.path.dirname(path), target))):
                yield '%s: enlace roto a %s' % (os.path.relpath(path, ROOT), target)


def missing_in_catalog(catalog, names):
    text = read(os.path.join(ROOT, catalog))
    for name in sorted(names):
        if name not in text:
            yield '%s no menciona %s' % (catalog, name)


def files_in(folder, extensions):
    full = os.path.join(ROOT, folder)
    return [n for n in os.listdir(full)
            if os.path.isfile(os.path.join(full, n)) and n.endswith(extensions) and n != 'README.md']


def documents():
    docs = os.path.join(ROOT, 'docs')
    for sub in sorted(os.listdir(docs)):
        if os.path.isdir(os.path.join(docs, sub)):
            for name in os.listdir(os.path.join(docs, sub)):
                if name.endswith(('.md', '.pdf')) and name != 'README.md':
                    yield sub, name


def main():
    problems = list(broken_links())
    problems += missing_in_catalog('scripts/README.md', files_in('scripts', ('.sh', '.py', '.ps1')))
    problems += missing_in_catalog('qa/README.md', files_in('qa', ('.sh', '.py', '.js', '.sql')))
    problems += missing_in_catalog('docs/README.md', [name for _, name in documents()])
    problems += missing_in_catalog('docs/calidad/README.md',
                                   [name for sub, name in documents() if sub == 'calidad' and name.endswith('.md')])
    for problem in problems:
        print(problem)
    print('%d problemas' % len(problems))
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
