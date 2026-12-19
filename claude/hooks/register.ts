import type { Register } from 'claude-code'

import { claudeColors } from './colors'

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    try {
      const file = `${$.plugin.root}/themes/bulkhead-signal-color-theme.json`
      const { theme, problems } = claudeColors(await $.fs.read(file))
      // The app ignores a theme like this whole, and says nothing.
      const unpainted = problems.find(line => line.startsWith("Desktop won't paint"))

      if (unpainted !== undefined) {
        throw Error(unpainted)
      }

      await $.theme.set({ colors: theme })
    } catch (error) {
      $.ui.toast(`Bulkhead Signal didn't load: ${error instanceof Error ? error.message : String(error)}`)
    }

    return next(e)
  })
}
