import type { Register, ThemeSetArgs } from 'claude-code'

import { makeColors } from './make-colors.js'

// Palette from the ff.bio Evangelion UI "original" tokens:
// ground #060405, panels #0b0607 / #12090a, ink #f4e8dc, amber #f08724,
// alarm #e31c18, nominal #5ee39b, second series #4c96ff.
const { theme, problems } = makeColors({
  label: 'EVA Amber',
  only: 'dark',
  roles: {
    accent: '#f08724',
    danger: '#e31c18',
    success: '#5ee39b',
    warning: '#f0b424',
    pro: '#4c96ff',
  },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#060405',
        'surface-1': '#0b0607',
        'surface-2': '#12090a',
        'surface-3': '#1a0e0d',
        'text-primary': '#f4e8dc',
        'text-secondary': '#cdbfb2',
        'text-muted': '#a3968b',
      },
    },
    git: {
      added: '#5ee39b',
      removed: '#e31c18',
      modified: '#f08724',
      merged: '#4c96ff',
      conflicting: '#e31c18',
    },
  },
})

// Hex field: an amber honeycomb that breathes slowly, with a faint
// horizontal sweep. Pure vector, slow motion, resting state is complete.
const HEX = 'M30 0L56 15V45L30 60L4 45V15Z'
const SCENE = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 800" preserveAspectRatio="xMidYMid slice">
<style>
  .g { fill: none; stroke: #f08724; stroke-width: 1; opacity: 0.10; }
  .p { fill: #f08724; opacity: 0.05; animation: pulse 9s ease-in-out infinite; }
  .p2 { animation-delay: 3s; }
  .p3 { animation-delay: 6s; }
  .sweep { fill: #f08724; opacity: 0.035; animation: sweep 18s linear infinite; }
  @keyframes pulse { 0%, 100% { opacity: 0.03; } 50% { opacity: 0.12; } }
  @keyframes sweep { from { transform: translateY(-120px); } to { transform: translateY(920px); } }
</style>
<defs>
  <pattern id="hex" width="52" height="90" patternUnits="userSpaceOnUse" patternTransform="scale(1)">
    <path class="g" d="${HEX}" transform="translate(-4 0)"/>
    <path class="g" d="${HEX}" transform="translate(22 45)"/>
  </pattern>
  <radialGradient id="fade" cx="50%" cy="50%" r="70%">
    <stop offset="0%" stop-color="#060405" stop-opacity="0.85"/>
    <stop offset="100%" stop-color="#060405" stop-opacity="0"/>
  </radialGradient>
</defs>
<rect width="1200" height="800" fill="#060405"/>
<rect width="1200" height="800" fill="url(#hex)"/>
<path class="p" d="${HEX}" transform="translate(1040 90)"/>
<path class="p p2" d="${HEX}" transform="translate(1066 135)"/>
<path class="p p3" d="${HEX}" transform="translate(1014 135)"/>
<path class="p p2" d="${HEX}" transform="translate(110 620)"/>
<path class="p p3" d="${HEX}" transform="translate(136 665)"/>
<rect width="1200" height="800" fill="url(#fade)"/>
<rect class="sweep" x="0" y="0" width="1200" height="2"/>
<rect x="0" y="0" width="1200" height="3" fill="#f08724" opacity="0.6"/>
<rect x="0" y="797" width="1200" height="3" fill="#e31c18" opacity="0.5"/>
</svg>`

const BASE: ThemeSetArgs = {
  colors: theme,
  backdrop: { scene: 'hexfield', glass: false },
}

const LOOK: ThemeSetArgs = {
  ...BASE,
  style: {
    Text: { fontFamily: ['sans'], letterSpacing: 0.2 },
    Heading: { color: '#f08724', fontWeight: 'bold', letterSpacing: 1.5 },
    UserMessage: {
      color: '#f4e8dc',
      backgroundColor: '#1a0e0d',
      borderColor: '#f08724',
      borderWidth: 1,
      radius: 0,
      paddingX: 14,
      paddingY: 10,
      shadow: { x: 0, y: 0, blur: 12, color: '#f087246b' },
    },
    AssistantMessage: {
      color: '#f4e8dc',
      backgroundColor: '#0b0607f2',
      radius: 0,
      paddingX: 14,
      paddingY: 10,
    },
    ToolUse: {
      color: '#f08724',
      fontFamily: ['mono'],
      backgroundColor: '#12090af2',
      borderColor: '#f087243d',
      borderWidth: 1,
      radius: 0,
      paddingX: 8,
    },
  },
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const unpainted = problems.find(line => line.startsWith("Desktop won't paint"))

    if (unpainted !== undefined) {
      $.ui.toast(unpainted)
    }

    let set
    try {
      set = await $.theme.set(LOOK)
    } catch (error) {
      $.ui.log(String(error))
      set = await $.theme.set(BASE)
    }

    // In the terminal nothing draws a look; stay quiet (set.isDrawn is false there).
    void set

    return next(e)
  })

  on('ui.render', { component: 'Backdrop' }, ($, e, next) => {
    if (e.surface !== 'desktop' && e.surface !== 'mobile') {
      return next(e)
    }

    const { Svg } = $.ui.resolve(e)

    return <Svg source={SCENE} alt="A faint amber hexagonal field slowly pulsing" />
  })
}
