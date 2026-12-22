import type { ThemeColors } from 'claude-code'

import { makeColors } from './make-colors.js'

/** Claude's colors from the VS Code theme's text. Throws if a color is missing. */
export function claudeColors(themeText: string): { theme: ThemeColors; problems: string[] } {
  const { name, colors } = JSON.parse(themeText) as { name: string; colors: Record<string, string> }

  const color = (key: string): string => {
    const hex = colors[key]

    if (hex === undefined) {
      throw Error(`the theme file has no ${key}`)
    }

    return hex
  }

  const { theme, problems } = makeColors({
    label: name,
    dark: {
      gray: {
        anchors: {
          'surface-0': color('editor.background'),
          'surface-1': color('textCodeBlock.background'),
          'surface-2': color('textCodeBlock.background'),
          // A lighter gray, such as Signal's #2F343C or Umbra's #2A2756, puts
          // some text under the app's contrast floor, and the app then ignores
          // the whole theme.
          'surface-3': color('textCodeBlock.background'),
          'text-primary': color('foreground'),
          'text-secondary': color('sideBar.foreground'),
          'text-muted': color('descriptionForeground'),
        },
      },
      roles: {
        accent: color('focusBorder'),
        danger: color('errorForeground'),
        success: color('terminal.ansiBrightGreen'),
        warning: color('list.warningForeground'),
        pro: color('editorBracketHighlight.foreground2'),
      },
      git: {
        added: color('gitDecoration.addedResourceForeground'),
        removed: color('gitDecoration.deletedResourceForeground'),
        modified: color('gitDecoration.modifiedResourceForeground'),
        merged: color('gitDecoration.submoduleResourceForeground'),
        closed: color('gitDecoration.deletedResourceForeground'),
        conflicting: color('gitDecoration.conflictingResourceForeground'),
        draft: color('descriptionForeground'),
      },
    },
  })

  // Sending only dark colors would force dark mode, so light goes too, as
  // Claude's own. makeColors tints light mode's tooltips from the dark grays,
  // which is why the light half comes from a theme with no colors of its own.
  const own = makeColors({ label: 'Claude', roles: {} }).theme

  return { theme: { ...theme, inputs: { ...theme.inputs, light: own.inputs.light } }, problems }
}
