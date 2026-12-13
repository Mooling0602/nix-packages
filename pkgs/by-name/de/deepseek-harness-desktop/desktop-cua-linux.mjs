// Desktop Host resolves optional bundles from dsh/package.json, including
// disabled bundle rows. Keep pnpm's original links everywhere else.
import assert from 'node:assert/strict'
import { copyFileSync, cpSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, realpathSync, symlinkSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { pathToFileURL } from 'node:url'

const [cli, backend, target] = process.argv.slice(2)
const bundleName = '@deepseek-ai/dsh-cua-bundle'
const pluginName = '@mooling0602/dsh-cua-linux'
const sharedName = '@deepseek-ai/dsh-cua'
const scope = 'node_modules/@deepseek-ai'
const original = realpathSync(join(cli, 'node_modules', bundleName))
const bundle = join(target, 'node_modules', bundleName)
const json = path => JSON.parse(readFileSync(path, 'utf8'))
const save = (path, value) => writeFileSync(path, JSON.stringify(value, null, 2) + '\n', { flag: 'wx' })

// A copied relative pnpm link would point outside the assembled runtime.
// Split only directories on the path to a replacement. Never write through
// a link into the shared CLI or the original bundle.
function linkExcept(source, dest, exclude) {
  mkdirSync(dest, { recursive: true })
  for (const name of readdirSync(source)) {
    if (!exclude.includes(name)) symlinkSync(join(source, name), join(dest, name))
  }
}

linkExcept(cli, target, ['package.json', 'node_modules'])
copyFileSync(join(cli, 'package.json'), join(target, 'package.json'))
linkExcept(join(cli, 'node_modules'), join(target, 'node_modules'), ['@deepseek-ai'])
linkExcept(join(cli, scope), join(target, scope), ['dsh-cua-bundle'])
// DSH rejects symlinked icons and detail documents outside a package's real root.
linkExcept(original, bundle, ['package.json', 'cordis.patch.yml', 'node_modules', 'locale', 'icon.svg', 'docs'])
copyFileSync(join(original, 'icon.svg'), join(bundle, 'icon.svg'))
cpSync(join(original, 'docs'), join(bundle, 'docs'), { recursive: true })
cpSync(join(original, 'locale'), join(bundle, 'locale'), { recursive: true })
linkExcept(join(original, 'node_modules'), join(bundle, 'node_modules'), ['@mooling0602', '@deepseek-ai'])
linkExcept(join(original, scope), join(bundle, scope), ['dsh-cua'])
const shared = realpathSync(join(backend, 'node_modules', sharedName))
assert.notEqual(shared, realpathSync(join(original, 'node_modules', sharedName)))
symlinkSync(shared, join(bundle, 'node_modules', sharedName))
mkdirSync(join(bundle, 'node_modules/@mooling0602'))
symlinkSync(backend, join(bundle, 'node_modules', pluginName))

const manifest = json(join(original, 'package.json'))
const plugin = json(join(backend, 'package.json'))
assert.equal(plugin.name, pluginName)
assert.equal(manifest.name, bundleName)
assert.equal(manifest.dsh.bundle.patch, './cordis.patch.yml')
assert(!manifest.dsh.bundle.platforms.includes('linux'), 'Review upstream Linux CUA support')
manifest.dsh.bundle.platforms.push('linux')
manifest.dependencies[pluginName] = plugin.version
save(join(bundle, 'package.json'), manifest)

const source = readFileSync(join(original, 'cordis.patch.yml'), 'utf8')
const anchor = '    - id: ui-cua\n'
assert.equal(source.split(anchor).length, 2, 'Expected exactly one ui-cua entry')
const visual = plugin.dshLinux?.windowCapture === true
const row = `    - id: cua-linux
      name: '${pluginName}'
      inject: [cuaInputPreference]
      disabled: !!js process.platform !== 'linux'
      config:
        agentPreset: ptc
${visual ? '        screenshotTimeoutMs: 30000\n' : ''}`
writeFileSync(join(bundle, 'cordis.patch.yml'), source.replace(anchor, row + anchor), { flag: 'wx' })

// Test the same platform gate, YAML reader and dependency closure as Desktop
// without booting a Host, connecting to AT-SPI or reading a user's profile.
const installAnchor = join(target, 'package.json')
const resolve = createRequire(installAnchor).resolve
const boot = await import(resolve('@deepseek-ai/dsh-app-boot'))
const home = mkdtempSync(join(tmpdir(), 'desktop-cua-'))
save(join(home, 'package.json'), { dsh: { profile: { bundles: [bundleName] } } })
const profile = boot.loadProfileDirectory('dsh', home, installAnchor)
assert.deepEqual(profile.skippedBundles, [])
const rows = boot.composeEntries([profile.layers[0].patches])
const index = rows.findIndex(entry => entry.id === 'cua-linux')
assert.equal(rows[index - 1]?.id, 'cua-windows')
assert.equal(rows[index]?.name, pluginName)
assert.equal(rows[index + 1]?.id, 'ui-cua')
assert.equal(rows.filter(entry => entry.id === 'cua-linux').length, 1)
const resolution = await boot.createRuntimeResolution({ installAnchor, profile, home })
const entry = resolution.entries.find(item => item.name === pluginName)
assert.equal(realpathSync(entry.packageDir), realpathSync(backend))
assert.equal(realpathSync(resolution.entries.find(item => item.name === sharedName).packageDir), shared)
const info = boot.readPluginMeta(bundleName, pathToFileURL(installAnchor).href)
assert.equal(info.error, undefined)
const upstream = boot.readPluginMeta(bundleName, pathToFileURL(join(cli, 'package.json')).href)
assert.equal(upstream.error, undefined)
assert.deepEqual(info.description, upstream.description)
const meta = boot.readPluginMeta(pluginName, pathToFileURL(join(bundle, 'package.json')).href)
assert.equal(meta.error, undefined)
assert.equal(meta.title.zh, 'Linux 自动电脑操作后端')
assert.equal(meta.description.zh, '为自动电脑操作服务提供 Linux 原生应用与窗口对象。')
console.log(`desktop: ${rows.length} CUA rows including ${pluginName} ${plugin.version}`)
