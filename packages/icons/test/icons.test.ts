import type { IconifyJSON } from '@iconify/types'
import { readFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { createGenerator, presetIcons } from 'unocss'
import { describe, expect, it } from 'vitest'
import iconsConfig from '../../../icons.config'
import iconsJSON from '../icons.json' with { type: 'json' }
import metadataJSON from '../metadata.json' with { type: 'json' }
import { iconNames } from '../src'

const icons = iconsJSON as IconifyJSON

describe('@yunlefun/icons', () => {
  it('ships the canonical trademark policy with the package', async () => {
    const packageRoot = resolve(import.meta.dirname, '..')
    const [rootPolicy, packagePolicy, packageJSON] = await Promise.all([
      readFile(resolve(packageRoot, '../../TRADEMARKS.md'), 'utf8'),
      readFile(resolve(packageRoot, 'TRADEMARKS.md'), 'utf8'),
      readFile(resolve(packageRoot, 'package.json'), 'utf8').then(content => JSON.parse(content)),
    ])

    expect(packagePolicy).toBe(rootPolicy)
    expect(packageJSON.files).toContain('TRADEMARKS.md')
  })

  it('exports a complete Iconify collection', () => {
    const exportedIconNames = Object.keys(icons.icons).sort()
    const metadataNames = metadataJSON.map(item => item.name).sort()

    expect(icons.prefix).toBe(iconsConfig.prefix)
    expect(exportedIconNames).toEqual(metadataNames)
    expect(exportedIconNames.length).toBeGreaterThan(0)
    expect(icons.info).toEqual(iconsConfig.collection)
    expect(iconNames).toEqual(exportedIconNames)
    expect(icons.aliases).toBeUndefined()

    for (const icon of Object.values(icons.icons))
      expect(icon.body).toMatch(/^</)
  })

  it('applies configured color strategies', () => {
    expect(icons.icons['brand-mark'].body).toContain('currentColor')
    expect(icons.icons['design-mark'].body).toContain('currentColor')
    expect(icons.icons['design-app-icon'].body).not.toContain('currentColor')
    expect(icons.icons['apps-app-icon'].body).toContain('#0078e7')
    expect(icons.icons['apps-app-icon'].body).toContain('#fff')
    expect(icons.icons['bot-mark'].body).toContain('#0a84ff')
    expect(icons.icons['bot-app-icon'].body).toContain('#24c6ff')
    expect(icons.icons['bot-app-icon'].body).toContain('#007aff')
    expect(icons.icons['bot-app-icon'].body).toContain('#fff')
    expect(icons.icons['comments-mark'].body).toContain('currentColor')
    expect(icons.icons['comments-app-icon'].body.toLowerCase()).toContain('#24c6ff')
    expect(icons.icons['comments-app-icon'].body.toLowerCase()).toContain('#007aff')
    expect(icons.icons['go-far-away-mark'].body).toContain('currentColor')
    expect(icons.icons['go-far-away-mark'].body).toContain('#1e91fd')
    expect(icons.icons['go-far-away-mark'].body).toContain('#82c14a')
    expect(icons.icons['go-far-away-app-icon'].body).not.toContain('currentColor')
    expect(icons.icons['fc-mark'].body).toContain('#da4a4a')
    expect(icons.icons['fc-app-icon'].body).toContain('#da4a4a')
    expect(icons.icons['fc-app-icon'].body).toContain('#fff')
    expect(icons.icons['home-mark'].body).toContain('#2563eb')
    expect(icons.icons['home-mark'].body).not.toContain('#28312f')
    expect(icons.icons['home-app-icon'].body).toContain('#eff6ff')
    expect(icons.icons['home-app-icon'].body).toContain('#2563eb')
    expect(icons.icons['home-app-icon'].body).not.toContain('#f4f5ef')
    expect(icons.icons['home-app-icon'].body).not.toContain('#28312f')
  })

  it('generates standalone Iconify data with explicit inherited dimensions', async () => {
    for (const name of iconNames) {
      const single = JSON.parse(await readFile(resolve(import.meta.dirname, `../icons/${name}.json`), 'utf8'))
      const expected = icons.icons[name]!
      expect(single).toEqual({ ...expected, width: expected.width ?? icons.width ?? 16, height: expected.height ?? icons.height ?? 16 })
    }
  })

  it('provides explicitly named mark and app-icon variants', () => {
    const products = [...new Set(metadataJSON.map(item => item.product))]

    for (const product of products) {
      const entries = metadataJSON.filter(item => item.product === product)
      expect(entries.some(item => item.variant === 'mark')).toBe(true)

      for (const entry of entries)
        expect(entry.name).toBe(`${entry.product}-${entry.variant}`)

      if (entries[0].category !== 'brand')
        expect(entries.some(item => item.variant === 'app-icon')).toBe(true)
    }
  })

  it('provides consistent HTTPS website links for products that have sites', () => {
    const expectedWebsites: Record<string, string | undefined> = {
      advjs: 'https://advjs.org/',
      'advjs-studio': 'https://advjs.yunle.fun/',
      apps: 'https://apps.yunle.fun/',
      augma: 'https://augma.yyj.moe/',
      bot: 'https://bot.yunle.fun/',
      brand: 'https://www.yunle.fun/',
      cards: 'https://cards.yunle.fun/',
      cms: 'https://cms.yunle.fun/',
      comments: undefined,
      cook: 'https://cook.yunle.fun/',
      'craft-hub': 'https://craft-hub.yunyoujun.cn/',
      design: 'https://ui.yunle.fun/',
      drive: 'https://drive.yunle.fun/',
      'el-bot': 'https://docs.bot.elpsy.cn/',
      fc: 'https://fc.yunle.fun/',
      'go-far-away': 'https://go-far-away.yyj.moe/',
      home: 'https://home.yunle.fun/',
      life: undefined,
      play: 'https://play.yunle.fun/',
      skykeeper: undefined,
      smap: 'https://smap.yunle.fun/',
      support: 'https://support.yunle.fun/',
      todo: 'https://todo.yunle.fun/',
      'web-resume': 'https://web-resume.yunyoujun.cn/',
      wenta: 'https://wenta.yunle.fun/',
      yunbox: undefined,
    }
    const products = [...new Set(metadataJSON.map(item => item.product))]

    expect(products.sort()).toEqual(Object.keys(expectedWebsites).sort())

    for (const product of products) {
      const entries = metadataJSON.filter(item => item.product === product)
      const websites = entries.map(entry => 'website' in entry ? entry.website : undefined)

      expect(new Set(websites).size).toBe(1)
      expect(websites[0]).toBe(expectedWebsites[product])
      if (websites[0])
        expect(new URL(websites[0]).protocol).toBe('https:')
    }
  })

  it('renders every icon through UnoCSS preset-icons', async () => {
    const generator = await createGenerator({
      presets: [
        presetIcons({
          collections: {
            ylf: () => icons,
          },
        }),
      ],
    })
    const tokens = iconNames.map(name => `i-ylf-${name}`)
    const { css } = await generator.generate(tokens.join(' '))

    for (const token of tokens)
      expect(css).toContain(`.${token}`)
  })
})
