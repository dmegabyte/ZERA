"""Сквозная проверка локальной установки без внешней сети."""
import json
import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parent.parent


def run(*args, **kwargs):
    return subprocess.run(args, text=True, capture_output=True, **kwargs)


def read_jsonc(path):
    text = re.sub(r'^\s*//.*$', '', path.read_text(), flags=re.M)
    return json.loads(re.sub(r',(\s*[}\]])', r'\1', text))


class InstallationTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        Path('/tmp/opencode').mkdir(parents=True, exist_ok=True)
        cls.tmp = tempfile.TemporaryDirectory(prefix='zera-test-', dir='/tmp/opencode')
        cls.root = Path(cls.tmp.name)
        cls.fixture = cls.root / 'source'
        shutil.copytree(SOURCE, cls.fixture, ignore=shutil.ignore_patterns('.git', '__pycache__', 'opencode.jsonc', 'AGENTS.local.md'))
        subprocess.run(['git', 'init', '-q', '-b', 'main', str(cls.fixture)], check=True)
        subprocess.run(['git', '-C', str(cls.fixture), 'add', '.'], check=True)
        subprocess.run(['git', '-C', str(cls.fixture), '-c', 'user.name=Test', '-c', 'user.email=test@example.test', 'commit', '-qm', 'fixture'], check=True)
        cls.env = os.environ.copy()
        cls.env.update({'GIT_CONFIG_COUNT': '1', 'GIT_CONFIG_KEY_0': f'url.{cls.fixture.as_uri()}.insteadOf', 'GIT_CONFIG_VALUE_0': 'https://github.com/dmegabyte/ZERA.git'})

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_clean_install_and_repeat_preserves_config(self):
        target = self.root / 'install'
        result = run('sh', str(SOURCE / 'install.sh'), '--dir', str(target), '--model', 'test/model', env=self.env)
        self.assertEqual(result.returncode, 0, result.stderr)
        config = read_jsonc(target / 'opencode.jsonc')
        self.assertEqual(config['model'], 'test/model')
        self.assertNotIn('default_agent', config)
        self.assertEqual([Path(p).name for p in config['instructions']], ['core-rules.md', 'ZERA.md', 'AGENTS.local.md'])
        self.assertTrue(all(Path(p).is_file() for p in config['instructions']))
        self.assertTrue((target / 'skills/zera-cleanup/SKILL.md').is_file())
        before = (target / 'opencode.jsonc').read_bytes()
        result = run('sh', str(SOURCE / 'install.sh'), '--dir', str(target), '--model', 'other/model', env=os.environ.copy())
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((target / 'opencode.jsonc').read_bytes(), before)

    def test_install_with_special_characters_in_path(self):
        target = self.root / r'name "quoted" and \ backslash'
        result = run('sh', str(SOURCE / 'install.sh'), '--dir', str(target), env=self.env)
        self.assertEqual(result.returncode, 0, result.stderr)
        config = read_jsonc(target / 'opencode.jsonc')
        self.assertTrue(all(Path(path).is_file() for path in config['instructions']))

    def test_missing_python_does_not_create_clone(self):
        tools = self.root / 'git-only'
        tools.mkdir()
        (tools / 'git').symlink_to(shutil.which('git'))
        target = self.root / 'without-python'
        result = run('/bin/sh', str(SOURCE / 'install.sh'), '--dir', str(target), env={'PATH': str(tools)})
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(target.exists())

    def test_incomplete_install_reports_error(self):
        target = self.root / 'incomplete'
        subprocess.run(['git', 'init', '-q', str(target)], check=True)
        subprocess.run(['git', '-C', str(target), 'remote', 'add', 'origin', 'https://github.com/dmegabyte/ZERA.git'], check=True)
        result = run('sh', str(SOURCE / 'install.sh'), '--dir', str(target), env=os.environ.copy())
        self.assertNotEqual(result.returncode, 0)

    def test_refuses_to_replace_nonempty_directory(self):
        target = self.root / 'occupied'
        target.mkdir()
        marker = target / 'keep'
        marker.write_text('existing data')
        result = run('sh', str(SOURCE / 'install.sh'), '--dir', str(target), env=self.env)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(marker.read_text(), 'existing data')

    def test_bootstrap_does_not_replace_existing_files(self):
        result = run('bash', str(self.fixture / 'scripts/bootstrap.sh'), env=self.env)
        self.assertEqual(result.returncode, 0, result.stderr)
        config = self.fixture / 'opencode.jsonc'
        local = self.fixture / 'AGENTS.local.md'
        config.write_text('custom config')
        local.write_text('custom instructions')
        result = run('bash', str(self.fixture / 'scripts/bootstrap.sh'), env=self.env)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(config.read_text(), 'custom config')
        self.assertEqual(local.read_text(), 'custom instructions')


if __name__ == '__main__':
    unittest.main()
