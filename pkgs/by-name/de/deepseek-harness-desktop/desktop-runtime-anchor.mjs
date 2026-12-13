// Make the bundled DSH package a packed installation instead of the source
// checkout it was copied from.
//
// The installation anchor is resources/app/dsh/node_modules/@deepseek-ai/dsh,
// a copy of the repository's apps/cli that desktop-cua-linux.mjs assembles so
// Desktop can own its patched CUA bundle. Copying it also copies apps/cli's
// package.json verbatim, whose dependencies are still written as
// workspace:* -- the marker officialBundleInstallTarget() reads to decide an
// installation is a source checkout (packages/boot/plugin-manager/src/
// official-install-target.ts). A source installation must then sit at
// <root>/apps/cli/package.json beneath a root manifest named
// @deepseek-ai/dsh-root, and the packaged runtime has no repository root, so
// listing either on-demand official bundle (the Claude Code and Codex
// subagents) failed with "requires its complete workspace checkout".
//
// Upstream's packaged desktop never reaches that branch: prepare-dsh.ts
// materializes its runtime with `pnpm install --prod` from staged tarballs, so
// the shipped @deepseek-ai/dsh manifest carries published version ranges. This
// script rewrites the copy the way pnpm pack does -- workspace:* becomes the
// exact version of the dependency the copy already links, workspace:~ and
// workspace:^ become ~version and ^version, and an explicit range is kept --
// which puts the anchor on the registry path, where the plugin manager offers
// <bundle>@<version> and installs it like any other packed installation.
//
// Only specifier strings change; every module still resolves through the links
// the copy already has. The last step imports the installation's own
// officialBundleInstallTarget() and asks it for each on-demand bundle, so a
// future upstream change on either side fails this build rather than a user's
// plugin page.
import assert from 'node:assert/strict'
import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { pathToFileURL } from 'node:url'

const [runtime, tree] = process.argv.slice(2)
if (runtime === undefined || tree === undefined) {
  throw new Error('usage: desktop-runtime-anchor.mjs <runtime-root> <dsh-tree>')
}

const anchor = join(runtime, 'node_modules', '@deepseek-ai', 'dsh', 'package.json')
const manifest = JSON.parse(readFileSync(anchor, 'utf8'))
// Every dependency field pnpm pack rewrites. The source-checkout detection only
// reads `dependencies`, but a published manifest carries no workspace: range in
// any of them, and leaving one behind would invite the same confusion later.
const fields = ['dependencies', 'devDependencies', 'optionalDependencies', 'peerDependencies']

function resolvedVersion(name) {
  const path = join(dirname(anchor), 'node_modules', name, 'package.json')
  try {
    return JSON.parse(readFileSync(path, 'utf8')).version
  } catch (error) {
    // The copy links every dependency it declares, so an unreadable manifest
    // means this guard's assumption about the tree no longer holds.
    throw new Error(`desktop runtime: no version for workspace dependency ${name} at ${path}: ${error.message}`)
  }
}

let rewritten = 0
for (const field of fields) {
  const dependencies = manifest[field]
  if (dependencies === undefined) continue
  for (const [name, spec] of Object.entries(dependencies)) {
    if (typeof spec !== 'string' || !spec.startsWith('workspace:')) continue
    const range = spec.slice('workspace:'.length)
    // pnpm pack's replacements: a bare * ~ or ^ takes the version that was
    // resolved, and anything else is already a publishable range.
    dependencies[name] = range === '*' ? resolvedVersion(name)
      : range === '~' ? `~${resolvedVersion(name)}`
      : range === '^' ? `^${resolvedVersion(name)}`
      : range
    rewritten += 1
  }
}
if (rewritten !== 0) writeFileSync(anchor, `${JSON.stringify(manifest, undefined, 2)}\n`)

const leftovers = fields.flatMap(field => Object.entries(manifest[field] ?? {})
  .filter(([, spec]) => typeof spec === 'string' && spec.startsWith('workspace:'))
  .map(([name]) => `${field}:${name}`))
assert.deepEqual(leftovers, [], `desktop runtime: workspace ranges survive in ${anchor}`)

const { officialBundleInstallTarget } = await import(
  pathToFileURL(join(tree, 'packages/boot/plugin-manager/lib/types/official-install-target.js')).href
)
const { ON_DEMAND_BUNDLES } = await import(
  pathToFileURL(join(tree, 'packages/util/official-bundles/lib/index.js')).href
)
for (const name of ON_DEMAND_BUNDLES) {
  assert.deepEqual(officialBundleInstallTarget(name, anchor, manifest.version),
    { spec: `${name}@${manifest.version}`, version: manifest.version },
    `desktop runtime: ${name} is not offered at its registry target`)
}

console.log(`desktop: anchored ${manifest.version} at its registry target (rewrote ${rewritten} workspace ranges); ${ON_DEMAND_BUNDLES.join(', ')}`)
