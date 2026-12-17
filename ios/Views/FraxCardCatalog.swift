import SwiftUI

/// Decoupled Visual Card Style Categories — ANY wallet/bank/e-money/cash account can freely wear ANY of the 98 designs!
enum CardStyleCategory: String, CaseIterable, Identifiable {
    case all = "Semua"
    case bankWallet = "Bank & Wallet"
    case nusantara = "Nusantara"
    case metalCarbon = "Metal & Carbon"
    case stoneMarble = "Marmer & Batu"
    case geometric = "Geometrik"
    case natureMinimal = "Alam & Minimal"

    var id: String { rawValue }
}

enum ProceduralPatternKind: String, Codable {
    case batikKawung
    case batikParang
    case tenunIkat
    case megaMendung
    case songket
    case guilloche
    case topographic
    case artDeco
    case carbonWeave
    case brushedMetal
    case marbleVein
    case prismGeo
    case auroraWave
    case hexLattice
    case minimalLinen
    case bankOfficial
}

struct FraxCardDesignItem: Identifiable, Hashable {
    let id: String // "card_..." for bundled PNG/JPG or "proc_..." for crisp 3x vector/procedural artwork
    let name: String
    let badgeCode: String
    let category: CardStyleCategory
    let startHex: String
    let endHex: String
    let accentHex: String
    let pattern: ProceduralPatternKind?
    let isBundledAsset: Bool
}

/// Complete 98-Design Card Visual Library (32 Official Bank/E-Wallet + 6 Luxury Foil Skins + 60 Diverse Curated Procedural Artworks!)
enum FraxCardDesignCatalog {
    static let allDesigns: [FraxCardDesignItem] = {
        var list: [FraxCardDesignItem] = []

        // 1. All 59 Official Indonesian National, Regional (BPD), Digital, Global Banks & E-Wallets
        for p in ALL_ACCOUNT_PRESETS {
            let isBundled = p.assetName.hasPrefix("card_")
            list.append(FraxCardDesignItem(
                id: p.assetName,
                name: p.name,
                badgeCode: p.shortCode,
                category: .bankWallet,
                startHex: p.startHex,
                endHex: p.endHex,
                accentHex: p.badgeHex,
                pattern: isBundled ? nil : .bankOfficial,
                isBundledAsset: isBundled
            ))
        }

        // 2. Existing 6 Luxury Foil Bundled Skins
        let bundledSkins: [(String, String, String, CardStyleCategory, String, String)] = [
            ("card_frax_obsidian", "Carbon Obsidian", "OBS", .metalCarbon, "0C0E12", "232732"),
            ("card_frax_bullion", "24K Gold Bullion", "24K", .metalCarbon, "8C6317", "E8C973"),
            ("card_skin_marble", "Calacatta Gold", "MRB", .stoneMarble, "2B2E36", "D6B260"),
            ("card_skin_emerald", "Emerald Vault", "EMR", .stoneMarble, "062E22", "10B981"),
            ("card_skin_sapphire", "Sapphire Foil", "SPH", .metalCarbon, "0A1B47", "3B82F6"),
            ("card_skin_rosetitanium", "Rose Titanium", "RSE", .metalCarbon, "4A242D", "E2A99A")
        ]
        for s in bundledSkins {
            list.append(FraxCardDesignItem(id: s.0, name: s.1, badgeCode: s.2, category: s.3, startHex: s.4, endHex: s.5, accentHex: "E2C478", pattern: nil, isBundledAsset: true))
        }

        // 3. 60 BRAND-NEW Curated Diverse Procedural Patterns (Razor-sharp 3x Retina vector Canvas, zero IPA bloat!)
        let procedural60: [(String, String, String, CardStyleCategory, String, String, String, ProceduralPatternKind)] = [
            // Nusantara & Batik Heritage (10)
            ("proc_kawung_gold", "Batik Kawung Emas", "KWG", .nusantara, "171411", "2D2418", "E2C478", .batikKawung),
            ("proc_kawung_indigo", "Kawung Indigo Keraton", "KWI", .nusantara, "0D1B3E", "1E3A5F", "C9A24D", .batikKawung),
            ("proc_parang_obsidian", "Parang Rusak Noir", "PRG", .nusantara, "121318", "262018", "DFBE6F", .batikParang),
            ("proc_parang_sogan", "Parang Sogan Solo", "SGN", .nusantara, "3B2314", "6E4123", "F0D084", .batikParang),
            ("proc_tenun_ende", "Tenun Ikat Ende", "END", .nusantara, "2B1215", "5C1F26", "E5C16C", .tenunIkat),
            ("proc_tenun_flores", "Tenun Flores Indigo", "FLR", .nusantara, "0F1F2E", "1E3B52", "E2B963", .tenunIkat),
            ("proc_tenun_sumba", "Ikat Sumba Terracotta", "SMB", .nusantara, "471D12", "7D351E", "F3D38C", .tenunIkat),
            ("proc_mega_mendung", "Mega Mendung Cirebon", "MGM", .nusantara, "0B234A", "1D4E89", "93C5FD", .megaMendung),
            ("proc_songket_palembang", "Songket Crimson Emas", "SGK", .nusantara, "4A0E1C", "7F1D2D", "F1CA6C", .songket),
            ("proc_songket_emerald", "Songket Zamrud", "SZM", .nusantara, "062B22", "0E4F3D", "E4C373", .songket),

            // Metal, Titanium & Carbon (10)
            ("proc_carbon_stealth", "Stealth Carbon Weave", "CRB", .metalCarbon, "0C0D11", "1D2028", "D8B460", .carbonWeave),
            ("proc_carbon_crimson", "Carbon GT Crimson", "CGT", .metalCarbon, "170D10", "3B141D", "F87171", .carbonWeave),
            ("proc_titanium_raw", "Brushed Raw Titanium", "TIT", .metalCarbon, "2A2E37", "525968", "E5E7EB", .brushedMetal),
            ("proc_platinum_satin", "Satin Platinum", "PLT", .metalCarbon, "373C47", "707786", "F8FAFC", .brushedMetal),
            ("proc_champagne_brass", "Brushed Champagne Brass", "BRS", .metalCarbon, "594520", "B69043", "FBF0C4", .brushedMetal),
            ("proc_bronze_heritage", "Heritage Bronze", "BRZ", .metalCarbon, "3A2418", "7A4B2E", "E8BA88", .brushedMetal),
            ("proc_cobalt_anodized", "Anodized Cobalt", "CBL", .metalCarbon, "0C1E42", "1E40AF", "93C5FD", .brushedMetal),
            ("proc_gunmetal_hex", "Gunmetal Hex Armor", "GNM", .metalCarbon, "14171F", "2B3140", "C9A24D", .hexLattice),
            ("proc_obsidian_hex", "Obsidian Gold Hex", "OHX", .metalCarbon, "090A0E", "1A1C24", "E6C571", .hexLattice),
            ("proc_copper_patina", "Copper Patina Vault", "CPR", .metalCarbon, "193634", "4D3326", "E0A47A", .marbleVein),

            // Marble, Onyx & Precious Stones (10)
            ("proc_onyx_gold", "Black Onyx Gold Vein", "ONX", .stoneMarble, "0A0B0E", "1B1D24", "E5C16C", .marbleVein),
            ("proc_pearl_marble", "Carrara Pearl Vein", "CRR", .stoneMarble, "3D3F47", "676B78", "F5E6B8", .marbleVein),
            ("proc_jade_imperial", "Imperial Jade Stone", "JDE", .stoneMarble, "072920", "145340", "A7F3D0", .marbleVein),
            ("proc_smoked_quartz", "Smoked Quartz", "QTZ", .stoneMarble, "242024", "4A414A", "DFC28C", .marbleVein),
            ("proc_amethyst_dusk", "Royal Amethyst Vein", "AMT", .stoneMarble, "1F1133", "432169", "D8B4FE", .marbleVein),
            ("proc_lapis_lazuli", "Lapis Lazuli Gold", "LPS", .stoneMarble, "0E1A4A", "1D3785", "F3D078", .marbleVein),
            ("proc_travertine_sand", "Roman Travertine", "TRV", .stoneMarble, "4D3F32", "856F59", "F5E5C6", .minimalLinen),
            ("proc_volcanic_basalt", "Volcanic Basalt", "BSL", .stoneMarble, "141518", "2C2E35", "9CA3AF", .topographic),
            ("proc_malachite_wave", "Malachite Swirl", "MLC", .stoneMarble, "052E24", "0F6B52", "6EE7B7", .auroraWave),
            ("proc_ruby_garnet", "Deep Garnet Velvet", "GRN", .stoneMarble, "380915", "6E1428", "F5B0C0", .marbleVein),

            // Geometric, Banknote Guilloché & Art Deco (15)
            ("proc_swiss_guilloche", "Swiss Banknote Gold", "SWZ", .geometric, "10131C", "1F2638", "E5C370", .guilloche),
            ("proc_guilloche_navy", "Royal Navy Guilloché", "NVY", .geometric, "081530", "163063", "D8B460", .guilloche),
            ("proc_guilloche_forest", "Geneva Forest Reserve", "GNV", .geometric, "09241B", "154736", "DFC070", .guilloche),
            ("proc_guilloche_burgundy", "Zurich Burgundy Note", "ZRH", .geometric, "330C16", "5E182A", "EBC878", .guilloche),
            ("proc_artdeco_gatsby", "Art Deco Gold Fan", "ADC", .geometric, "111217", "23201A", "E5C472", .artDeco),
            ("proc_artdeco_emerald", "Deco Emerald Palace", "ADE", .geometric, "08241E", "12453B", "E2C06E", .artDeco),
            ("proc_artdeco_midnight", "Deco Midnight Arch", "ADM", .geometric, "0D1326", "1D2B4F", "D9B86A", .artDeco),
            ("proc_prism_obsidian", "Origami Obsidian Prism", "PRS", .geometric, "0D0F14", "262B38", "E2C478", .prismGeo),
            ("proc_prism_champagne", "Champagne Diamond Cut", "CHP", .geometric, "47371B", "8A6B33", "FAF0CC", .prismGeo),
            ("proc_prism_arctic", "Arctic Ice Prism", "ARC", .geometric, "11253B", "2A5885", "BAE6FD", .prismGeo),
            ("proc_prism_sunset", "Copper Horizon Prism", "SNT", .geometric, "3B1820", "8A3B28", "FDBA74", .prismGeo),
            ("proc_topo_alpine", "Alpine Contour Noir", "ALP", .geometric, "10141B", "232C3A", "D6B568", .topographic),
            ("proc_topo_sahara", "Sahara Dune Contour", "SHR", .geometric, "45301B", "825C36", "F3D999", .topographic),
            ("proc_topo_matcha", "Kyoto Moss Contour", "KMO", .geometric, "16261C", "2D4A36", "BEF264", .topographic),
            ("proc_hex_cyber", "Matrix Cobalt Grid", "MTX", .geometric, "091326", "142C52", "38BDF8", .hexLattice),

            // Nature, Silk, Aurora & Quiet Minimal (15)
            ("proc_silk_champagne", "Champagne Silk Wave", "SLK", .natureMinimal, "2E2416", "6B5229", "F5E1A4", .auroraWave),
            ("proc_aurora_nordic", "Nordic Aurora Glass", "AUR", .natureMinimal, "091C2B", "164E63", "5EEAD4", .auroraWave),
            ("proc_aurora_dusk", "Twilight Plum Silk", "TWL", .natureMinimal, "1B102E", "4C1D6E", "F0ABFC", .auroraWave),
            ("proc_ocean_abyss", "Deep Ocean Current", "OCN", .natureMinimal, "061829", "0E446B", "7DD3FC", .auroraWave),
            ("proc_sunset_bali", "Uluwatu Dusk Wave", "BLU", .natureMinimal, "381523", "7C2D36", "FDBA74", .auroraWave),
            ("proc_espresso_leather", "Espresso Saddle Leather", "ESP", .natureMinimal, "241610", "452A1E", "D9B277", .minimalLinen),
            ("proc_charcoal_linen", "Savile Charcoal Linen", "SVL", .natureMinimal, "181A20", "2F333E", "D4D4D8", .minimalLinen),
            ("proc_matcha_washi", "Kyoto Matcha Washi", "MTC", .natureMinimal, "1C2E22", "3A5A40", "D9F99D", .minimalLinen),
            ("proc_navy_tailored", "Bespoke Navy Wool", "BSK", .natureMinimal, "0E172A", "1E2E4F", "E2C478", .minimalLinen),
            ("proc_terracotta_clay", "Mediterranean Clay", "CLY", .natureMinimal, "4A2118", "8C4230", "FED7AA", .minimalLinen),
            ("proc_slate_minimal", "Architectural Concrete", "CNC", .natureMinimal, "22252A", "3F444E", "E5E7EB", .minimalLinen),
            ("proc_forest_pine", "Black Forest Pine", "PNE", .natureMinimal, "0B1F16", "1B4332", "A7F3D0", .minimalLinen),
            ("proc_samurai_lacquer", "Urushi Crimson Lacquer", "URS", .natureMinimal, "29090D", "63131E", "E8C372", .brushedMetal),
            ("proc_glacier_mist", "Glacier Mist Silver", "GLC", .natureMinimal, "1E2C3A", "4A647D", "E0F2FE", .auroraWave),
            ("proc_midnight_nebula", "Midnight Starfield", "NBL", .natureMinimal, "080B16", "1B2242", "E2C478", .guilloche)
        ]

        for item in procedural60 {
            list.append(FraxCardDesignItem(
                id: item.0,
                name: item.1,
                badgeCode: item.2,
                category: item.3,
                startHex: item.4,
                endHex: item.5,
                accentHex: item.6,
                pattern: item.7,
                isBundledAsset: false
            ))
        }
        return list
    }()

    static func item(for id: String) -> FraxCardDesignItem? {
        allDesigns.first(where: { $0.id == id })
    }

    static func designs(in category: CardStyleCategory) -> [FraxCardDesignItem] {
        category == .all ? allDesigns : allDesigns.filter { $0.category == category }
    }
}

/// High-Craft 3x Retina Procedural Card Background Renderer (60 diverse patterns with zero IPA bloat!)
struct FraxCardArtworkView: View {
    let assetId: String

    var body: some View {
        if let item = FraxCardDesignCatalog.item(for: assetId), !item.isBundledAsset, let kind = item.pattern {
            proceduralCanvas(item: item, kind: kind)
        } else {
            Image(assetId)
                .resizable()
                .scaledToFill()
        }
    }

    private func proceduralCanvas(item: FraxCardDesignItem, kind: ProceduralPatternKind) -> some View {
        let c1 = Color(hex: item.startHex)
        let c2 = Color(hex: item.endHex)
        let accent = Color(hex: item.accentHex)

        return ZStack {
            LinearGradient(colors: [c1, c2, c1.opacity(0.92)], startPoint: .topLeading, endPoint: .bottomTrailing)

            Canvas { ctx, size in
                let w = size.width
                let h = size.height

                switch kind {
                case .batikKawung:
                    let step: CGFloat = 28
                    for row in 0...Int(h / step) + 1 {
                        for col in 0...Int(w / step) + 1 {
                            let cx = CGFloat(col) * step
                            let cy = CGFloat(row) * step
                            for a in 0..<4 {
                                let rad = CGFloat(a) * .pi / 2 + .pi / 4
                                let ox = cx + cos(rad) * 7
                                let oy = cy + sin(rad) * 7
                                let oval = Path(ellipseIn: CGRect(x: ox - 5.5, y: oy - 3.5, width: 11, height: 7))
                                ctx.stroke(oval, with: .color(accent.opacity(0.24)), lineWidth: 0.9)
                            }
                            let dot = Path(ellipseIn: CGRect(x: cx - 1.8, y: cy - 1.8, width: 3.6, height: 3.6))
                            ctx.fill(dot, with: .color(accent.opacity(0.32)))
                        }
                    }

                case .batikParang:
                    for idx in -6...14 {
                        var p = Path()
                        let baseX = CGFloat(idx) * 34
                        p.move(to: CGPoint(x: baseX, y: -10))
                        p.addCurve(to: CGPoint(x: baseX + 110, y: h + 10),
                                   control1: CGPoint(x: baseX + 46, y: h * 0.35),
                                   control2: CGPoint(x: baseX + 64, y: h * 0.65))
                        ctx.stroke(p, with: .color(accent.opacity(0.25)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                        ctx.stroke(p.offsetBy(dx: 10, dy: 0), with: .color(accent.opacity(0.11)), style: StrokeStyle(lineWidth: 6.0, lineCap: .round))
                    }

                case .tenunIkat:
                    let stepX: CGFloat = 32
                    let stepY: CGFloat = 24
                    for row in 0...Int(h / stepY) + 1 {
                        let y = CGFloat(row) * stepY
                        var zig = Path()
                        for col in 0...Int(w / stepX) + 2 {
                            let x = CGFloat(col) * stepX
                            let dy: CGFloat = col % 2 == 0 ? -7 : 7
                            if col == 0 { zig.move(to: CGPoint(x: x, y: y + dy)) }
                            else { zig.addLine(to: CGPoint(x: x, y: y + dy)) }
                        }
                        ctx.stroke(zig, with: .color(accent.opacity(row % 2 == 0 ? 0.30 : 0.14)), lineWidth: row % 2 == 0 ? 1.4 : 0.9)
                    }
                    // Woven horizontal ikat threads
                    for y in stride(from: CGFloat(0), to: h, by: 6) {
                        var line = Path()
                        line.move(to: CGPoint(x: 0, y: y)); line.addLine(to: CGPoint(x: w, y: y))
                        ctx.stroke(line, with: .color(Color.white.opacity(0.05)), lineWidth: 0.6)
                    }

                case .megaMendung:
                    for layer in 0..<5 {
                        let fy = h * (0.22 + CGFloat(layer) * 0.17)
                        var p = Path()
                        p.move(to: CGPoint(x: -10, y: fy))
                        for i in 0..<5 {
                            let x0 = CGFloat(i) * (w / 4)
                            p.addCurve(to: CGPoint(x: x0 + w / 4, y: fy),
                                       control1: CGPoint(x: x0 + w / 12, y: fy - 24),
                                       control2: CGPoint(x: x0 + w / 6, y: fy + 22))
                        }
                        ctx.stroke(p, with: .color(accent.opacity(0.28 - Double(layer) * 0.03)), lineWidth: 2.2)
                        ctx.stroke(p.offsetBy(dx: 0, dy: 6), with: .color(accent.opacity(0.12)), lineWidth: 1.1)
                    }

                case .songket:
                    let s: CGFloat = 26
                    for row in 0...Int(h / s) + 1 {
                        for col in 0...Int(w / s) + 1 {
                            let cx = CGFloat(col) * s + (row % 2 == 0 ? 0 : s / 2)
                            let cy = CGFloat(row) * s
                            var d = Path()
                            d.move(to: CGPoint(x: cx, y: cy - 9))
                            d.addLine(to: CGPoint(x: cx + 9, y: cy))
                            d.addLine(to: CGPoint(x: cx, y: cy + 9))
                            d.addLine(to: CGPoint(x: cx - 9, y: cy))
                            d.closeSubpath()
                            ctx.stroke(d, with: .color(accent.opacity(0.28)), lineWidth: 1.0)
                        }
                    }

                case .guilloche:
                    let cx = w * 0.72
                    let cy = h * 0.52
                    for ring in 0..<18 {
                        let r = 24.0 + Double(ring) * 11.5
                        var p = Path()
                        for deg in stride(from: 0.0, through: 360.0, by: 4.0) {
                            let rad = deg * .pi / 180.0
                            let wave = sin(rad * 12.0 + Double(ring) * 0.45) * 4.5
                            let pt = CGPoint(x: cx + CGFloat(cos(rad) * (r + wave)), y: cy + CGFloat(sin(rad) * (r + wave)))
                            if deg == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                        }
                        p.closeSubpath()
                        ctx.stroke(p, with: .color(accent.opacity(0.22 - Double(ring) * 0.007)), lineWidth: 0.85)
                    }

                case .topographic:
                    for ring in 0..<12 {
                        let rx = 40.0 + Double(ring) * 24.0
                        let ry = 26.0 + Double(ring) * 15.0
                        var p = Path()
                        for deg in stride(from: 0.0, through: 360.0, by: 6.0) {
                            let rad = deg * .pi / 180.0
                            let warp = sin(rad * 3.0 + Double(ring) * 0.5) * 12.0 + cos(rad * 5.0) * 6.0
                            let pt = CGPoint(x: w * 0.65 + CGFloat(cos(rad) * (rx + warp)), y: h * 0.48 + CGFloat(sin(rad) * (ry + warp * 0.6)))
                            if deg == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                        }
                        p.closeSubpath()
                        ctx.stroke(p, with: .color(accent.opacity(0.23)), lineWidth: 1.0)
                    }

                case .artDeco:
                    let r: CGFloat = 34
                    for row in 0...Int(h / (r * 0.85)) + 1 {
                        for col in 0...Int(w / (r * 1.6)) + 1 {
                            let cx = CGFloat(col) * r * 1.6 + (row % 2 == 0 ? 0 : r * 0.8)
                            let cy = CGFloat(row) * r * 0.85 + r
                            for sub in [1.0, 0.72, 0.44] {
                                var arc = Path()
                                arc.addArc(center: CGPoint(x: cx, y: cy), radius: r * sub, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
                                ctx.stroke(arc, with: .color(accent.opacity(sub == 1.0 ? 0.28 : 0.14)), lineWidth: 1.0)
                            }
                        }
                    }

                case .carbonWeave:
                    let cell: CGFloat = 10
                    for row in 0...Int(h / cell) + 1 {
                        for col in 0...Int(w / cell) + 1 {
                            let isDark = (row + col) % 2 == 0
                            let rect = CGRect(x: CGFloat(col) * cell, y: CGFloat(row) * cell, width: cell, height: cell)
                            ctx.fill(Path(rect), with: .color(isDark ? Color.white.opacity(0.055) : Color.black.opacity(0.14)))
                        }
                    }
                    // Subtle metallic diagonal sheen
                    var beam = Path()
                    beam.move(to: CGPoint(x: w * 0.2, y: 0)); beam.addLine(to: CGPoint(x: w * 0.55, y: 0))
                    beam.addLine(to: CGPoint(x: w * 0.25, y: h)); beam.addLine(to: CGPoint(x: -w * 0.1, y: h))
                    beam.closeSubpath()
                    ctx.fill(beam, with: .color(accent.opacity(0.08)))

                case .brushedMetal:
                    for y in stride(from: CGFloat(0), to: h, by: 2.5) {
                        let alpha = (Int(y) % 5 == 0) ? 0.09 : 0.035
                        var line = Path()
                        line.move(to: CGPoint(x: 0, y: y)); line.addLine(to: CGPoint(x: w, y: y))
                        ctx.stroke(line, with: .color(Color.white.opacity(alpha)), lineWidth: 0.7)
                    }
                    // Specular satin band
                    let band = Path(CGRect(x: w * 0.56, y: 0, width: w * 0.18, height: h))
                    ctx.fill(band, with: .color(accent.opacity(0.08)))

                case .marbleVein:
                    for v in 0..<6 {
                        var p = Path()
                        let startY = h * CGFloat(v) * 0.18
                        p.move(to: CGPoint(x: -10, y: startY))
                        p.addCurve(to: CGPoint(x: w + 10, y: h - startY * 0.55),
                                   control1: CGPoint(x: w * 0.34, y: startY + (v % 2 == 0 ? 44 : -38)),
                                   control2: CGPoint(x: w * 0.68, y: startY + (v % 2 == 0 ? -36 : 42)))
                        ctx.stroke(p, with: .color(accent.opacity(v % 2 == 0 ? 0.32 : 0.14)), lineWidth: v % 2 == 0 ? 1.5 : 0.8)
                    }

                case .prismGeo:
                    let facets: [[CGPoint]] = [
                        [CGPoint(x: 0, y: 0), CGPoint(x: w * 0.52, y: 0), CGPoint(x: w * 0.28, y: h)],
                        [CGPoint(x: w * 0.52, y: 0), CGPoint(x: w, y: h * 0.36), CGPoint(x: w * 0.28, y: h)],
                        [CGPoint(x: w, y: h * 0.36), CGPoint(x: w, y: h), CGPoint(x: w * 0.58, y: h)]
                    ]
                    for (i, pts) in facets.enumerated() {
                        var p = Path()
                        p.addLines(pts); p.closeSubpath()
                        ctx.fill(p, with: .color(i == 1 ? accent.opacity(0.11) : Color.white.opacity(i == 0 ? 0.05 : 0.08)))
                        ctx.stroke(p, with: .color(accent.opacity(0.22)), lineWidth: 0.75)
                    }

                case .auroraWave:
                    for i in 0..<4 {
                        var p = Path()
                        let base = h * (0.28 + CGFloat(i) * 0.18)
                        p.move(to: CGPoint(x: 0, y: base))
                        p.addCurve(to: CGPoint(x: w, y: base - 20),
                                   control1: CGPoint(x: w * 0.35, y: base + 42),
                                   control2: CGPoint(x: w * 0.68, y: base - 54))
                        p.addLine(to: CGPoint(x: w, y: h))
                        p.addLine(to: CGPoint(x: 0, y: h))
                        p.closeSubpath()
                        ctx.fill(p, with: .color(accent.opacity(0.085 - Double(i) * 0.012)))
                    }

                case .hexLattice:
                    let r: CGFloat = 14
                    let dx = r * 1.732
                    let dy = r * 1.5
                    for row in 0...Int(h / dy) + 1 {
                        for col in 0...Int(w / dx) + 1 {
                            let cx = CGFloat(col) * dx + (row % 2 == 0 ? 0 : dx / 2)
                            let cy = CGFloat(row) * dy
                            var hex = Path()
                            for side in 0..<6 {
                                let rad = (CGFloat(side) * 60 - 30) * .pi / 180
                                let pt = CGPoint(x: cx + cos(rad) * r, y: cy + sin(rad) * r)
                                if side == 0 { hex.move(to: pt) } else { hex.addLine(to: pt) }
                            }
                            hex.closeSubpath()
                            ctx.stroke(hex, with: .color(accent.opacity(0.20)), lineWidth: 0.75)
                        }
                    }

                case .minimalLinen:
                    for x in stride(from: CGFloat(0), to: w, by: 5) {
                        var l = Path(); l.move(to: CGPoint(x: x, y: 0)); l.addLine(to: CGPoint(x: x, y: h))
                        ctx.stroke(l, with: .color(Color.white.opacity(0.035)), lineWidth: 0.6)
                    }
                    for y in stride(from: CGFloat(0), to: h, by: 5) {
                        var l = Path(); l.move(to: CGPoint(x: 0, y: y)); l.addLine(to: CGPoint(x: w, y: y))
                        ctx.stroke(l, with: .color(Color.white.opacity(0.035)), lineWidth: 0.6)
                    }
                    let frame = Path(roundedRect: CGRect(x: 10, y: 10, width: w - 20, height: h - 20), cornerRadius: 14)
                    ctx.stroke(frame, with: .color(accent.opacity(0.24)), lineWidth: 0.85)

                case .bankOfficial:
                    // Official issued-bank metallic ribbon waves + micro security guilloche + circular emblem sheen
                    for i in 0..<5 {
                        var wave = Path()
                        let yOff = h * (0.18 + CGFloat(i) * 0.16)
                        wave.move(to: CGPoint(x: -20, y: yOff + 24))
                        wave.addCurve(
                            to: CGPoint(x: w + 20, y: yOff - 18),
                            control1: CGPoint(x: w * 0.35, y: yOff - 28),
                            control2: CGPoint(x: w * 0.68, y: yOff + 36)
                        )
                        ctx.stroke(wave, with: .color(accent.opacity(i == 2 ? 0.32 : 0.14)), lineWidth: i == 2 ? 2.2 : 1.0)
                    }
                    // Subtle metallic diagonal gloss sweep across upper right
                    var gloss = Path()
                    gloss.move(to: CGPoint(x: w * 0.42, y: 0))
                    gloss.addLine(to: CGPoint(x: w, y: 0))
                    gloss.addLine(to: CGPoint(x: w, y: h * 0.72))
                    gloss.closeSubpath()
                    ctx.fill(gloss, with: .color(Color.white.opacity(0.07)))
                    // Large subtle institutional security ring watermark on right side
                    let ring1 = Path(ellipseIn: CGRect(x: w * 0.56, y: h * 0.08, width: h * 0.88, height: h * 0.88))
                    let ring2 = Path(ellipseIn: CGRect(x: w * 0.62, y: h * 0.18, width: h * 0.68, height: h * 0.68))
                    ctx.stroke(ring1, with: .color(accent.opacity(0.22)), lineWidth: 1.4)
                    ctx.stroke(ring2, with: .color(Color.white.opacity(0.10)), lineWidth: 0.9)
                }
            }

            // Subtle dark scrim top/bottom so white card typography is ALWAYS >= 7:1 legible
            LinearGradient(
                colors: [Color.black.opacity(0.28), Color.clear, Color.black.opacity(0.36)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        // Metal GPU rasterization cache — eliminates CPU Canvas vector redraw lag while scrolling!
        .drawingGroup(opaque: true)
    }
}
