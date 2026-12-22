import type { Register } from 'claude-code'

import { claudeColors } from './colors'

const THEMES: Record<string, string> = { signal: 'Bulkhead Signal', umbra: 'Bulkhead Umbra' }

export const register: Register = (on, options) => {
  const theme = String(options?.theme ?? 'signal')
  on('session.start', async ($, e, next) => {
    try {
      const file = `${$.plugin.root}/themes/bulkhead-${theme}-color-theme.json`
      const { theme: colors, problems } = claudeColors(await $.fs.read(file))
      // The app ignores a theme like this whole, and says nothing.
      const unpainted = problems.find(line => line.startsWith("Desktop won't paint"))

      if (unpainted !== undefined) {
        throw Error(unpainted)
      }

      await $.theme.set({ colors })
    } catch (error) {
      $.ui.toast(`${THEMES[theme] ?? theme} didn't load: ${error instanceof Error ? error.message : String(error)}`)
    }

    return next(e)
  })
}
