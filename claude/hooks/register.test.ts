import type { On, ThemeSetArgs } from 'claude-code'
import { expect, test } from 'claude-code/testing'

import { claudeColors } from './colors'
import { makeColors } from './make-colors.js'

const START = { cwd: '/', surface: 'desktop', isInteractive: true } as const

const COLORS: Record<string, string> = {
  'editor.background': '#1C2127',
  'editorWidget.background': '#252A31',
  'editor.foreground': '#C5CBD3',
  'sideBar.foreground': '#ABB3BF',
  descriptionForeground: '#8F99A8',
  focusBorder: '#4C90F0',
  errorForeground: '#E76A6E',
  'terminal.ansiBrightGreen': '#72CA9B',
  'list.warningForeground': '#EC9A3C',
  'editorBracketHighlight.foreground2': '#9881F3',
  'gitDecoration.addedResourceForeground': '#72CA9B',
  'gitDecoration.deletedResourceForeground': '#E76A6E',
  'gitDecoration.modifiedResourceForeground': '#8ABBFF',
  'gitDecoration.submoduleResourceForeground': '#BDADFF',
  'gitDecoration.conflictingResourceForeground': '#FBB360',
}

const themeFile = (changes: Record<string, string> = {}): string =>
  JSON.stringify({ colors: { ...COLORS, ...changes } })

/** Stands in for the engine, and collects what the plugin asks of it. */
function engine(on: On, read: () => string) {
  const seen = { paths: [] as string[], themes: [] as ThemeSetArgs[], toasts: [] as string[] }

  on('session.start', (_, e) => ({ cwd: e.cwd }))
  on('fs.read', (_, e) => {
    seen.paths.push(e.path)

    return { value: read() }
  })
  on('theme.set', (_, e) => {
    seen.themes.push(e)

    return { value: { isDrawn: true, requestId: 'theme' } }
  })
  on('ui.toast', (_, e) => {
    seen.toasts.push(e.text)

    return { value: undefined }
  })

  return seen
}

test('a session starts in the colors of the theme file', async ($, on) => {
  const seen = engine(on, () => themeFile())
  await $.session.start(START)

  expect(seen.paths.length).toBe(1)
  expect(seen.paths[0]?.endsWith('/themes/bulkhead-signal-color-theme.json')).toBe(true)
  expect(seen.themes).toEqual([{ colors: claudeColors(themeFile()).theme }])
  expect(seen.toasts).toEqual([])
})

test('a color changed in the theme file changes dark mode', () => {
  const dark = claudeColors(themeFile({ 'editor.background': '#101418' })).theme.inputs.dark

  expect(Object.values(dark ?? {}).includes('#101418')).toBe(true)
  expect(Object.values(dark ?? {}).includes('#1c2127')).toBe(false)
})

test("light mode is Claude's own, and no mode is forced", async ($, on) => {
  const seen = engine(on, () => themeFile())
  await $.session.start(START)

  const own = makeColors({ label: 'Claude', roles: {} }).theme.inputs.light
  expect(own).toBeDefined()
  expect(seen.themes[0]?.colors?.inputs.light).toEqual(own)
  expect(seen.themes[0]?.overrideColorScheme).toBeUndefined()
})

test('the app will paint the colors above', () => {
  const { problems } = claudeColors(themeFile())

  expect(problems.filter(line => line.startsWith("Desktop won't paint"))).toEqual([])
})

test('with no theme file, the session starts in its own colors and says so', async ($, on) => {
  const seen = engine(on, () => {
    throw Error('no such file')
  })
  const started = await $.session.start(START)

  expect(started).toEqual({ cwd: '/' })
  expect(seen.themes).toEqual([])
  expect(seen.toasts.length).toBe(1)
})

test('with a color missing, the session starts in its own colors and says which', async ($, on) => {
  const { focusBorder: _, ...rest } = COLORS
  const seen = engine(on, () => JSON.stringify({ colors: rest }))
  await $.session.start(START)

  expect(seen.themes).toEqual([])
  expect(seen.toasts).toEqual(["Bulkhead Signal didn't load: the theme file has no focusBorder"])
})

test("with colors the app won't paint, the session starts in its own colors and says so", async ($, on) => {
  const seen = engine(on, () => themeFile({ 'editorWidget.background': '#2F343C' }))
  await $.session.start(START)

  expect(seen.themes).toEqual([])
  expect(seen.toasts.length).toBe(1)
  expect(seen.toasts[0]?.includes("Desktop won't paint")).toBe(true)
})
