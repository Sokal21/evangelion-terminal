ObjC.import('AppKit')

const OUT = $.NSString.stringWithString('~/.claude/mods/eva-amber-terminal/EVA Amber.terminal').stringByExpandingTildeInPath.js

const colors = {
  BackgroundColor: '#060405',
  TextColor: '#f4e8dc',
  TextBoldColor: '#ffb04f',
  CursorColor: '#f08724',
  SelectionColor: '#5a2e0a',
  ANSIBlackColor: '#060405',
  ANSIRedColor: '#e31c18',
  ANSIGreenColor: '#5ee39b',
  ANSIYellowColor: '#f08724',
  ANSIBlueColor: '#4c96ff',
  ANSIMagentaColor: '#8e5bd6',
  ANSICyanColor: '#39c5bb',
  ANSIWhiteColor: '#cdbfb2',
  ANSIBrightBlackColor: '#6b5a4e',
  ANSIBrightRedColor: '#ff4a3d',
  ANSIBrightGreenColor: '#8cf0b8',
  ANSIBrightYellowColor: '#ffb04f',
  ANSIBrightBlueColor: '#7ab3ff',
  ANSIBrightMagentaColor: '#b38cf0',
  ANSIBrightCyanColor: '#7fe5dc',
  ANSIBrightWhiteColor: '#f4e8dc',
}

function archive(hex) {
  const n = parseInt(hex.slice(1), 16)
  const c = $.NSColor.colorWithSRGBRedGreenBlueAlpha(((n >> 16) & 255) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255, 1)
  return $.NSKeyedArchiver.archivedDataWithRootObjectRequiringSecureCodingError(c, false, null)
}

const d = $.NSMutableDictionary.alloc.init
d.setObjectForKey($('EVA Amber'), $('name'))
d.setObjectForKey($('Window Settings'), $('type'))
d.setObjectForKey($.NSNumber.numberWithDouble(2.07), $('ProfileCurrentVersion'))
d.setObjectForKey($.NSNumber.numberWithBool(true), $('UseBrightBold'))
d.setObjectForKey($($.NSString.stringWithString('~/.claude/mods/eva-amber-terminal/hexfield.png').stringByExpandingTildeInPath.js), $('BackgroundImagePath'))
d.setObjectForKey($.NSNumber.numberWithBool(true), $('ShowWindowSettingsNameInTitle'))
for (const [k, v] of Object.entries(colors)) d.setObjectForKey(archive(v), $(k))

const ok = d.writeToFileAtomically($(OUT), true)
console.log(ok ? 'wrote ' + OUT : 'FAILED')
