ObjC.import('AppKit')

const OUT = $.NSString.stringWithString('~/.claude/mods/eva-amber-terminal/hexfield.png').stringByExpandingTildeInPath.js
const W = 2880, H = 1800
const rgba = (hex, a) => {
  const n = parseInt(hex.slice(1), 16)
  return $.NSColor.colorWithSRGBRedGreenBlueAlpha(((n >> 16) & 255) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255, a)
}
const AMBER = '#f08724', BG = '#060405', RED = '#e31c18'

const rep = $.NSBitmapImageRep.alloc.initWithBitmapDataPlanesPixelsWidePixelsHighBitsPerSampleSamplesPerPixelHasAlphaIsPlanarColorSpaceNameBytesPerRowBitsPerPixel(
  null, W, H, 8, 4, true, false, $('NSDeviceRGBColorSpace'), 0, 0)
$.NSGraphicsContext.saveGraphicsState
$.NSGraphicsContext.setCurrentContext($.NSGraphicsContext.graphicsContextWithBitmapImageRep(rep))

rgba(BG, 1).setFill
$.NSBezierPath.fillRect($.NSMakeRect(0, 0, W, H))

// pointy-top hex grid
const R = 46, HW = Math.sqrt(3) * R
function hex(cx, cy, r) {
  const p = $.NSBezierPath.bezierPath
  for (let i = 0; i < 6; i++) {
    const a = Math.PI / 180 * (60 * i - 30)
    const pt = $.NSMakePoint(cx + r * Math.cos(a), cy + r * Math.sin(a))
    i === 0 ? p.moveToPoint(pt) : p.lineToPoint(pt)
  }
  p.closePath
  return p
}
// deterministic pseudo-random
let seed = 7
const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647

const cells = []
for (let row = -1; row * 1.5 * R < H + R; row++) {
  for (let col = -1; col * HW < W + HW; col++) {
    const cx = col * HW + (row % 2 ? HW / 2 : 0), cy = row * 1.5 * R
    cells.push([cx, cy])
    const p = hex(cx, cy, R - 3)
    p.setLineWidth(1.6)
    rgba(AMBER, 0.12).setStroke
    p.stroke
  }
}

// lit clusters near the corners (away from the text area in the middle)
const lit = (cx, cy, spread, alpha) => {
  for (const [x, y] of cells) {
    const d = Math.hypot(x - cx, y - cy)
    if (d < spread && rnd() > d / spread * 0.9) {
      const p = hex(x, y, R - 3)
      rgba(AMBER, alpha * (1 - d / spread) + 0.02).setFill
      p.fill
      p.setLineWidth(2)
      rgba(AMBER, 0.28 * (1 - d / spread) + 0.06).setStroke
      p.stroke
    }
  }
}
lit(W - 160, H - 140, 520, 0.16)   // top-right (y is flipped: origin bottom-left)
lit(140, 160, 420, 0.12)           // bottom-left

// one red alarm cell
const alarm = hex(cells[0][0] + HW * 2, H - 1.5 * R * 3, R - 3)
for (const [x, y] of cells) {
  if (Math.abs(x - (W - 160 - HW * 5)) < HW / 2 && Math.abs(y - (H - 140 - R * 4.5)) < R) {
    const p = hex(x, y, R - 3); rgba(RED, 0.22).setFill; p.fill; p.setLineWidth(2); rgba(RED, 0.5).setStroke; p.stroke
  }
}

// darken the centre so text stays readable
const grad = $.NSGradient.alloc.initWithStartingColorEndingColor(rgba(BG, 0.82), rgba(BG, 0))
grad.drawFromCenterRadiusToCenterRadiusOptions($.NSMakePoint(W * 0.42, H * 0.5), 0, $.NSMakePoint(W * 0.42, H * 0.5), W * 0.55, 0)

$.NSGraphicsContext.restoreGraphicsState
const data = rep.representationUsingTypeProperties(4, $({}))
console.log(data.writeToFileAtomically($(OUT), true) ? 'wrote ' + OUT : 'FAILED')
