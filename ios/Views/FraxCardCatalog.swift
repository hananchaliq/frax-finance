import SwiftUI

/// Decoupled Visual Card Style Categories — ANY wallet, bank, e-money, or cash account can freely wear ANY of 200+ designs!
enum CardStyleCategory: String, CaseIterable, Identifiable {
    case all = "Semua"
    case fraxStudio = "Desain Frax"
    case bankWallet = "Semua desain IDR"
    case nusantara = "Nusantara"
    case metalCarbon = "Metal & Carbon"
    case stoneMarble = "Marmer & Batu"
    case geometric = "Geometrik"
    case natureMinimal = "Alam & Minimal"

    var id: String { rawValue }
}

enum ProceduralPatternKind: String, Codable {
    // Classic Heritage & Architectural Patterns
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

    // Frax v14.0 Studio Generative Artworks (Video 2 Inspired!)
    case ditherGlow
    case halftoneGrid
    case grainyMesh
    case silkWaves
    case bauhausGeo
    case duskDunes
    case horizonSun
    case terrazzo
    case reefWaves
}

struct FraxCardDesignItem: Identifiable, Hashable {
    let id: String // "card_..." for bundled JPG or "proc_..." / "bank_..." for crisp 3x Retina procedural artwork
    let name: String
    let badgeCode: String
    let category: CardStyleCategory
    let startHex: String
    let endHex: String
    let accentHex: String
    let pattern: ProceduralPatternKind?
    let isBundledAsset: Bool
}

/// Complete 200+ Card Visual Library:
/// - 59 Official Base Indonesian Banks, BPD Daerah, Digital Banks & E-Wallets
/// - 50 Multi-Tier Official Indonesian Bank Editions (BCA AMEX/Black/Paspor/Solitaire/Xpresi, BNI Emerald/Garuda, BRI Prioritas/World, Mandiri Prioritas/World Elite, BSI, Jago, Jenius, blu, CIMB, OCBC, Permata, UOB, HSBC, DBS...)
/// - 32 Curated "Desain Frax" Studio Artworks (Dither, Halftone, Grainy, Waves, Citrus Bauhaus, Dusk Dunes, Horizon Sun, Sky Terrazzo, Reef Waves, Gold Arcs, Amber Weave...)
/// - 6 Luxury Foil Skins + 60 Diverse Heritage, Metal, Marble, Geometric & Minimal Editions!
enum FraxCardDesignCatalog {
    static let allDesigns: [FraxCardDesignItem] = {
        var list: [FraxCardDesignItem] = []

        // 1. All 59 Base Official Indonesian National, Regional (BPD), Digital, Global Banks & E-Wallets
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

        // 2. 50 Multi-Tier Official Indonesian Bank & E-Wallet Card Editions (Video 2 "Semua desain IDR" Parity!)
        let officialMultiEditions: [(String, String, String, String, String, String, ProceduralPatternKind)] = [
            // BCA Editions
            ("bank_bca_amex_platinum", "BCA AMEX Platinum", "AMEX", "1B1E26", "4B5263", "E5E7EB", .guilloche),
            ("bank_bca_black_visa", "BCA Black", "BCA", "0A0B0F", "1E222B", "D8B460", .brushedMetal),
            ("bank_bca_paspor_blue", "BCA Paspor Blue", "BCA", "003B7E", "0070C9", "93C5FD", .bankOfficial),
            ("bank_bca_paspor_gold", "BCA Paspor Gold", "BCA", "5E4414", "C79B3B", "FBF0C4", .bankOfficial),
            ("bank_bca_paspor_platinum", "BCA Paspor Platinum", "BCA", "1C2029", "4B5563", "E2E8F0", .bankOfficial),
            ("bank_bca_batik", "BCA Batik Nusantara", "BCA", "1D140E", "5B3A1E", "E8C372", .batikKawung),
            ("bank_bca_solitaire", "BCA Solitaire", "SOL", "090A0D", "1A1C22", "E6C571", .guilloche),
            ("bank_bca_xpresi_grafis", "BCA Xpresi Grafis", "XPR", "11204A", "2563EB", "F472B6", .bauhausGeo),
            ("bank_bca_xpresi_green", "BCA Xpresi Emerald", "XPR", "06382E", "10B981", "A7F3D0", .silkWaves),
            ("bank_bca_mc_world", "BCA Mastercard World", "WLD", "0F1117", "2D3342", "E2C478", .carbonWeave),
            ("bank_bca_jcb_black", "BCA JCB Black", "JCB", "0C0E13", "272A35", "C9A24D", .brushedMetal),
            ("bank_bca_unionpay", "BCA UnionPay", "UPY", "0A244D", "0E7490", "67E8F9", .bankOfficial),

            // BNI Editions
            ("bank_bni_gpn_blue", "BNI GPN Biru", "BNI", "004E59", "0284C7", "FDBA74", .bankOfficial),
            ("bank_bni_gold", "BNI Gold Mastercard", "BNI", "6B4612", "D99B26", "FEF08A", .brushedMetal),
            ("bank_bni_garuda_sig", "BNI Garuda Signature", "GA", "06283D", "0B6E7F", "7DD3FC", .silkWaves),
            ("bank_bni_private", "BNI Private Black", "PRV", "0B0D11", "1F2937", "E2C478", .guilloche),
            ("bank_bni_taplus_muda", "BNI Taplus Muda", "BNI", "7C2D12", "F97316", "FED7AA", .ditherGlow),
            ("bank_bni_platinum", "BNI Visa Platinum", "BNI", "1E2430", "475569", "F8FAFC", .bankOfficial),
            ("bank_bni_jcb_precious", "BNI JCB Precious", "JCB", "1C1917", "57534E", "E5C370", .artDeco),

            // BRI Editions
            ("bank_bri_britama_black", "BRI BritAma Black", "BRI", "090D16", "1E293B", "93C5FD", .brushedMetal),
            ("bank_bri_britama_x", "BRI BritAma X", "BRX", "0A1E46", "0284C7", "F97316", .prismGeo),
            ("bank_bri_prioritas", "BRI Prioritas World", "PRI", "0B0C10", "1E2330", "E6C571", .guilloche),
            ("bank_bri_private", "BRI Private Signature", "PRV", "111319", "2C2820", "F0D084", .marbleVein),
            ("bank_bri_wonderful", "BRI Wonderful ID", "BRI", "062E4F", "0D9488", "FDE047", .megaMendung),
            ("bank_bri_touch", "BRI Touch Visa", "BRI", "00296B", "2563EB", "BAE6FD", .halftoneGrid),

            // Mandiri Editions
            ("bank_mandiri_debit_gold", "Mandiri Debit Gold", "MDR", "5C3D0E", "CA8A04", "FEF08A", .bankOfficial),
            ("bank_mandiri_debit_plat", "Mandiri Debit Platinum", "MDR", "172033", "334155", "E2E8F0", .bankOfficial),
            ("bank_mandiri_prioritas", "Mandiri Prioritas", "PRI", "080A0F", "1A1F2E", "E2C478", .guilloche),
            ("bank_mandiri_world_elite", "Mandiri World Elite", "WLD", "0A0B0E", "22201C", "DFBE6F", .carbonWeave),
            ("bank_mandiri_private", "Mandiri Private Metal", "PRV", "14151A", "363842", "F3D38C", .brushedMetal),
            ("bank_mandiri_pertamina", "Mandiri Pertamina", "MDR", "0A244D", "DC2626", "93C5FD", .bankOfficial),
            ("bank_mandiri_shopee", "Mandiri Shopee Card", "MDR", "7C1D12", "EA580C", "FED7AA", .grainyMesh),

            // BSI, Digital Banks, Regional & Global ID Editions
            ("bank_bsi_hasanah_gold", "BSI Hasanah Gold", "BSI", "04382E", "B4832C", "FBF0C4", .batikKawung),
            ("bank_bsi_hasanah_plat", "BSI Hasanah Platinum", "BSI", "062925", "115E59", "99F6E4", .guilloche),
            ("bank_bsi_prioritas", "BSI Prioritas", "BSI", "0A1412", "134E4A", "E5C370", .artDeco),
            ("bank_jago_pro", "Bank Jago Pro", "JGO", "1F160A", "D97706", "FDE68A", .grainyMesh),
            ("bank_jago_pocket", "Bank Jago Pocket", "JGO", "3B174D", "A855F7", "FDE047", .bauhausGeo),
            ("bank_jenius_green", "Jenius m-Card Hijau", "JNS", "064E3B", "10B981", "A7F3D0", .ditherGlow),
            ("bank_jenius_orange", "Jenius x-Card Oranye", "JNS", "7C2D12", "F97316", "FED7AA", .halftoneGrid),
            ("bank_jenius_yellow", "Jenius e-Card Kuning", "JNS", "5C3D0A", "EAB308", "FEF08A", .silkWaves),
            ("bank_blu_garuda", "blu x Garuda Indonesia", "blu", "062845", "06B6D4", "E0F2FE", .silkWaves),
            ("bank_blu_platinum", "blu Platinum", "blu", "0B192C", "0E7490", "67E8F9", .brushedMetal),
            ("bank_cimb_preferred", "CIMB Preferred", "CIMB", "2B070C", "7F1D1D", "E2C478", .guilloche),
            ("bank_cimb_jcb", "CIMB JCB Ultimate", "CIMB", "121218", "450A0A", "F87171", .brushedMetal),
            ("bank_ocbc_voyage", "OCBC Voyage Metal", "OCBC", "0B0D12", "292524", "E6C571", .carbonWeave),
            ("bank_permata_priority", "Permata Priority", "PRM", "111827", "3730A3", "E2C478", .guilloche),
            ("bank_uob_zenith", "UOB Zenith", "UOB", "0A1326", "1E3A8A", "E5C370", .artDeco),
            ("bank_dbs_treasures", "DBS Treasures", "DBS", "0F0F13", "7F1D1D", "F3D38C", .brushedMetal),
            ("bank_kredivo_metal", "Kredivo Infinite", "KRD", "0A244D", "0284C7", "F97316", .prismGeo),
            ("bank_spaylater_gold", "SPayLater Gold", "SPL", "6B230B", "EA580C", "FDE047", .grainyMesh)
        ]
        for b in officialMultiEditions {
            list.append(FraxCardDesignItem(
                id: b.0,
                name: b.1,
                badgeCode: b.2,
                category: .bankWallet,
                startHex: b.3,
                endHex: b.4,
                accentHex: b.5,
                pattern: b.6,
                isBundledAsset: false
            ))
        }

        // 3. 32 Curated "Desain Frax" Studio Generative Artworks (Video 2 Studio Collection!)
        let fraxStudio32: [(String, String, String, String, String, String, ProceduralPatternKind)] = [
            ("studio_amber_weave", "Amber Weave", "FRX", "291C0E", "8C5B1A", "F3D38C", .tenunIkat),
            ("studio_citrus_bauhaus", "Citrus Bauhaus", "BHS", "1F2937", "D97706", "FDE047", .bauhausGeo),
            ("studio_noir_bauhaus", "Noir Gold Bauhaus", "BHS", "0E1015", "242834", "E2C478", .bauhausGeo),
            ("studio_coral_bauhaus", "Terracotta Bauhaus", "BHS", "3B1818", "9A3412", "FDBA74", .bauhausGeo),
            ("studio_dither_gold", "Dither Champagne", "DTH", "12110E", "6E5422", "F5E1A4", .ditherGlow),
            ("studio_dither_horizon", "Dither Horizon", "DTH", "0D1B3E", "3B82F6", "FDBA74", .ditherGlow),
            ("studio_dither_lagoon", "Dither Lagoon", "DTH", "052E2B", "0D9488", "67E8F9", .ditherGlow),
            ("studio_dither_sunset", "Dither Sunset", "DTH", "3B0E24", "EA580C", "FDE047", .ditherGlow),
            ("studio_dither_ultra", "Dither Ultraviolet", "DTH", "180D36", "7C3AED", "F0ABFC", .ditherGlow),
            ("studio_dither_obsidian", "Dither Obsidian", "DTH", "0B0C10", "252A36", "E2C478", .ditherGlow),
            ("studio_dusk_dunes", "Dusk Dunes", "DUN", "261426", "9A3412", "FDBA74", .duskDunes),
            ("studio_sahara_dunes", "Gold Sahara Dunes", "DUN", "2E2111", "A16207", "FEF08A", .duskDunes),
            ("studio_obsidian_dunes", "Obsidian Dunes", "DUN", "0C0E14", "262B38", "E2C478", .duskDunes),
            ("studio_ember_silk", "Ember Silk", "SLK", "2A0B0E", "B91C1C", "FDBA74", .silkWaves),
            ("studio_grainy_ember", "Grainy Ember", "GRN", "1F0D10", "C2410C", "FDE68A", .grainyMesh),
            ("studio_grainy_horizon", "Grainy Horizon", "GRN", "0C1A38", "0284C7", "F5E1A4", .grainyMesh),
            ("studio_grainy_lagoon", "Grainy Lagoon", "GRN", "062E27", "059669", "99F6E4", .grainyMesh),
            ("studio_grainy_sunset", "Grainy Sunset", "GRN", "3B1028", "DB2777", "FDBA74", .grainyMesh),
            ("studio_grainy_gold", "Grainy 24K Mist", "GRN", "171510", "7A5B1F", "F5E1A4", .grainyMesh),
            ("studio_halftone_gold", "Halftone Gold", "HLF", "111216", "5C4618", "E6C571", .halftoneGrid),
            ("studio_halftone_horizon", "Halftone Horizon", "HLF", "0A1D3D", "2563EB", "93C5FD", .halftoneGrid),
            ("studio_halftone_lagoon", "Halftone Lagoon", "HLF", "062925", "0D9488", "5EEAD4", .halftoneGrid),
            ("studio_halftone_sunset", "Halftone Sunset", "HLF", "3D1020", "EA580C", "FED7AA", .halftoneGrid),
            ("studio_horizon_sun", "Horizon Sun", "SUN", "1B1226", "C2410C", "FDE047", .horizonSun),
            ("studio_gold_eclipse", "Champagne Eclipse", "ECL", "0E1016", "2E2617", "F3D38C", .horizonSun),
            ("studio_gold_arcs", "Gold Arcs", "ARC", "111318", "24211A", "E5C472", .artDeco),
            ("studio_sky_terrazzo", "Sky Terrazzo", "TRZ", "1E293B", "3B82F6", "FDE68A", .terrazzo),
            ("studio_pearl_terrazzo", "Pearl Gold Terrazzo", "TRZ", "2B2926", "57534E", "E6C571", .terrazzo),
            ("studio_reef_waves", "Reef Waves", "RWF", "06263A", "0284C7", "FDBA74", .reefWaves),
            ("studio_waves_gold", "Waves Champagne", "WVS", "14120E", "6E521F", "F3D38C", .silkWaves),
            ("studio_waves_horizon", "Waves Horizon", "WVS", "0B1C3A", "1D4ED8", "7DD3FC", .silkWaves),
            ("studio_waves_lagoon", "Waves Lagoon", "WVS", "052B27", "0F766E", "6EE7B7", .silkWaves)
        ]
        for s in fraxStudio32 {
            list.append(FraxCardDesignItem(
                id: s.0,
                name: s.1,
                badgeCode: s.2,
                category: .fraxStudio,
                startHex: s.3,
                endHex: s.4,
                accentHex: s.5,
                pattern: s.6,
                isBundledAsset: false
            ))
        }

        // 4. Existing 6 Luxury Foil Bundled Skins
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

        // 5. 60 Curated Heritage, Metal, Marble, Geometric & Minimal Artworks (Razor-sharp 3x Retina vector, zero IPA bloat!)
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
        var seenIds = Set<String>()
        return list.filter { seenIds.insert($0.id).inserted }
    }()

    static let byId: [String: FraxCardDesignItem] = {
        Dictionary(allDesigns.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }()

    static func item(for id: String) -> FraxCardDesignItem? {
        byId[id]
    }

    static func designs(in category: CardStyleCategory) -> [FraxCardDesignItem] {
        category == .all ? allDesigns : allDesigns.filter { $0.category == category }
    }

    static func matchingDesigns(for bankQuery: String) -> [FraxCardDesignItem] {
        let q = bankQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return [] }
        let keyword = q.split(separator: " ").first.map(String.init) ?? q
        let target = keyword.count >= 2 ? keyword : q
        return allDesigns.filter {
            $0.name.localizedCaseInsensitiveContains(target) || $0.badgeCode.localizedCaseInsensitiveContains(target)
        }
    }
}

/// High-Craft 120fps Retina Procedural Card Renderer with NSCache GPU Bitmap Acceleration!
struct FraxCardArtworkView: View {
    let assetId: String
    var useBitmapCache: Bool = false

    @State private var cachedImage: UIImage? = nil

    var body: some View {
        if let item = FraxCardDesignCatalog.item(for: assetId), !item.isBundledAsset, let kind = item.pattern {
            if useBitmapCache, let img = cachedImage ?? FraxPerformanceEngine.cachedCardImage(for: assetId) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            } else {
                FraxProceduralCardCanvas(item: item, kind: kind)
                    .drawingGroup(opaque: true)
                    .task(id: assetId) {
                        guard useBitmapCache else { return }
                        if let existing = FraxPerformanceEngine.cachedCardImage(for: assetId) {
                            cachedImage = existing
                            return
                        }
                        let renderer = ImageRenderer(
                            content: FraxProceduralCardCanvas(item: item, kind: kind)
                                .frame(width: 240, height: 152)
                        )
                        renderer.scale = 2.0
                        if let uiImg = renderer.uiImage {
                            FraxPerformanceEngine.storeCardImage(uiImg, for: assetId)
                            cachedImage = uiImg
                        }
                    }
            }
        } else {
            Image(assetId)
                .resizable()
                .scaledToFill()
        }
    }
}

private struct FraxProceduralCardCanvas: View {
    let item: FraxCardDesignItem
    let kind: ProceduralPatternKind

    var body: some View {
        let c1 = Color(hex: item.startHex)
        let c2 = Color(hex: item.endHex)
        let accent = Color(hex: item.accentHex)

        ZStack {
            LinearGradient(colors: [c1, c2, c1.opacity(0.92)], startPoint: .topLeading, endPoint: .bottomTrailing)

            Canvas { ctx, size in
                let w = size.width
                let h = size.height

                switch kind {
                case .ditherGlow:
                    // Video 2 Dither Artwork: luminous radial bloom + crisp rhythmic Bayer dot matrix
                    let glowCenter = CGPoint(x: w * 0.72, y: h * 0.28)
                    let glowRect = CGRect(x: glowCenter.x - w * 0.52, y: glowCenter.y - h * 0.65, width: w * 1.04, height: h * 1.30)
                    ctx.fill(Path(ellipseIn: glowRect), with: .color(accent.opacity(0.28)))
                    let step: CGFloat = 8
                    for row in 0...Int(h / step) {
                        for col in 0...Int(w / step) {
                            let x = CGFloat(col) * step
                            let y = CGFloat(row) * step
                            let dx = (x - glowCenter.x) / w
                            let dy = (y - glowCenter.y) / h
                            let dist = sqrt(dx * dx + dy * dy)
                            let intensity = max(0, 1.0 - dist * 1.35)
                            if intensity > 0.08 && ((row + col) % 2 == 0 || intensity > 0.45) {
                                let r = CGFloat(0.9 + intensity * 1.9)
                                let dot = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
                                ctx.fill(dot, with: .color(accent.opacity(0.14 + intensity * 0.44)))
                            }
                        }
                    }

                case .halftoneGrid:
                    // Video 2 Halftone Artwork: diagonal graduated pop-editorial dot gradient
                    let step: CGFloat = 11
                    for row in 0...Int(h / step) + 1 {
                        for col in 0...Int(w / step) + 1 {
                            let x = CGFloat(col) * step + (row % 2 == 0 ? 0 : step * 0.5)
                            let y = CGFloat(row) * step
                            let wave = (sin(Double(x / w) * 3.4 + Double(y / h) * 2.2) + 1.0) * 0.5
                            let r = CGFloat(0.9 + wave * 3.2)
                            let dot = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
                            ctx.fill(dot, with: .color(accent.opacity(0.12 + wave * 0.34)))
                        }
                    }

                case .grainyMesh:
                    // Video 2 Grainy Mesh: soft overlapping chromatic orbs + subtle tactile studio film grain
                    let orb1 = Path(ellipseIn: CGRect(x: -w * 0.15, y: -h * 0.25, width: w * 0.85, height: h * 1.15))
                    let orb2 = Path(ellipseIn: CGRect(x: w * 0.45, y: h * 0.12, width: w * 0.72, height: h * 1.05))
                    let orb3 = Path(ellipseIn: CGRect(x: w * 0.18, y: h * 0.42, width: w * 0.65, height: h * 0.85))
                    ctx.fill(orb1, with: .color(c2.opacity(0.55)))
                    ctx.fill(orb2, with: .color(accent.opacity(0.32)))
                    ctx.fill(orb3, with: .color(Color.white.opacity(0.08)))
                    // Deterministic fine studio grain speckles (zero random flicker!)
                    for i in 0..<180 {
                        let gx = CGFloat((i * 73 + 17) % Int(max(1, w)))
                        let gy = CGFloat((i * 41 + 29) % Int(max(1, h)))
                        ctx.fill(Path(CGRect(x: gx, y: gy, width: 1.3, height: 1.3)), with: .color(Color.white.opacity(i % 3 == 0 ? 0.14 : 0.06)))
                    }

                case .silkWaves:
                    // Video 2 Waves Artwork: layered luminous sculptural ribbon folds
                    for idx in 0..<6 {
                        var p = Path()
                        let yBase = h * (0.14 + CGFloat(idx) * 0.15)
                        p.move(to: CGPoint(x: -12, y: yBase + 16))
                        p.addCurve(to: CGPoint(x: w + 12, y: yBase - 14),
                                   control1: CGPoint(x: w * 0.32, y: yBase - 38),
                                   control2: CGPoint(x: w * 0.68, y: yBase + 42))
                        p.addLine(to: CGPoint(x: w + 12, y: h + 10))
                        p.addLine(to: CGPoint(x: -12, y: h + 10))
                        p.closeSubpath()
                        ctx.fill(p, with: .color(accent.opacity(0.08 + Double(idx) * 0.032)))
                        ctx.stroke(p, with: .color(accent.opacity(0.30 - Double(idx) * 0.02)), lineWidth: 1.1)
                    }

                case .bauhausGeo:
                    // Video 2 Citrus Bauhaus: bold geometric architectural arcs, half-moons & bars
                    let bigCircle = Path(ellipseIn: CGRect(x: w * 0.48, y: -h * 0.18, width: h * 1.15, height: h * 1.15))
                    ctx.fill(bigCircle, with: .color(accent.opacity(0.36)))
                    let midSquare = Path(CGRect(x: w * 0.08, y: h * 0.45, width: w * 0.34, height: h * 0.62))
                    ctx.fill(midSquare, with: .color(c2.opacity(0.60)))
                    var quarter = Path()
                    quarter.move(to: CGPoint(x: w * 0.42, y: h))
                    quarter.addArc(center: CGPoint(x: w * 0.42, y: h), radius: h * 0.56, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
                    quarter.closeSubpath()
                    ctx.fill(quarter, with: .color(Color.white.opacity(0.14)))
                    let accentDot = Path(ellipseIn: CGRect(x: w * 0.70, y: h * 0.54, width: 32, height: 32))
                    ctx.fill(accentDot, with: .color(accent.opacity(0.75)))

                case .duskDunes:
                    // Video 2 Dusk Dunes: layered glowing desert ridge silhouettes + sunset sun orb
                    let sun = Path(ellipseIn: CGRect(x: w * 0.62, y: h * 0.10, width: 54, height: 54))
                    ctx.fill(sun, with: .color(accent.opacity(0.55)))
                    for i in 0..<4 {
                        var dune = Path()
                        let base = h * (0.42 + CGFloat(i) * 0.15)
                        dune.move(to: CGPoint(x: -10, y: base + 14))
                        dune.addQuadCurve(to: CGPoint(x: w * 0.52, y: base - 10), control: CGPoint(x: w * 0.22, y: base - 26))
                        dune.addQuadCurve(to: CGPoint(x: w + 10, y: base + 6), control: CGPoint(x: w * 0.78, y: base + 18))
                        dune.addLine(to: CGPoint(x: w + 10, y: h + 10))
                        dune.addLine(to: CGPoint(x: -10, y: h + 10))
                        dune.closeSubpath()
                        ctx.fill(dune, with: .color(i % 2 == 0 ? c1.opacity(0.68) : c2.opacity(0.54)))
                        ctx.stroke(dune, with: .color(accent.opacity(0.28)), lineWidth: 0.9)
                    }

                case .horizonSun:
                    // Video 2 Horizon Sun: sculptural radiating solar rings over calm dark horizon
                    let cx = w * 0.50
                    let cy = h * 0.56
                    for ring in stride(from: 5, through: 1, by: -1) {
                        let r = CGFloat(ring) * 26
                        let circle = Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
                        ctx.fill(circle, with: .color(accent.opacity(0.08 + Double(6 - ring) * 0.07)))
                    }
                    let horizon = Path(CGRect(x: 0, y: h * 0.60, width: w, height: h * 0.40))
                    ctx.fill(horizon, with: .color(c1.opacity(0.76)))
                    for row in 0..<5 {
                        let y = h * (0.64 + CGFloat(row) * 0.07)
                        let rw = w * (0.42 - CGFloat(row) * 0.06)
                        let bar = Path(roundedRect: CGRect(x: cx - rw / 2, y: y, width: rw, height: 2.2), cornerRadius: 2)
                        ctx.fill(bar, with: .color(accent.opacity(0.45 - Double(row) * 0.07)))
                    }

                case .terrazzo:
                    // Video 2 Sky Terrazzo: artisan geometric terrazzo chips in balanced palette
                    let chips: [(CGFloat, CGFloat, CGFloat, CGFloat, Bool)] = [
                        (0.12, 0.20, 26, 16, true), (0.34, 0.14, 18, 22, false), (0.62, 0.22, 30, 18, true),
                        (0.84, 0.18, 20, 24, false), (0.22, 0.58, 28, 20, false), (0.48, 0.52, 22, 16, true),
                        (0.74, 0.64, 34, 20, true), (0.14, 0.84, 24, 15, true), (0.56, 0.82, 26, 18, false),
                        (0.88, 0.78, 18, 16, true), (0.38, 0.34, 14, 14, false), (0.78, 0.40, 20, 14, false)
                    ]
                    for (idx, chip) in chips.enumerated() {
                        let cx = w * chip.0
                        let cy = h * chip.1
                        var p = Path()
                        p.move(to: CGPoint(x: cx - chip.2 * 0.5, y: cy - chip.3 * 0.25))
                        p.addLine(to: CGPoint(x: cx + chip.2 * 0.35, y: cy - chip.3 * 0.5))
                        p.addLine(to: CGPoint(x: cx + chip.2 * 0.5, y: cy + chip.3 * 0.35))
                        p.addLine(to: CGPoint(x: cx - chip.2 * 0.25, y: cy + chip.3 * 0.5))
                        p.closeSubpath()
                        let fillCol = chip.4 ? accent.opacity(0.42) : (idx % 3 == 0 ? Color.white.opacity(0.22) : c2.opacity(0.55))
                        ctx.fill(p, with: .color(fillCol))
                    }

                case .reefWaves:
                    // Video 2 Reef Waves: concentric sculpted ocean crest contours
                    for i in 0..<9 {
                        var p = Path()
                        let y = h * (0.08 + CGFloat(i) * 0.12)
                        p.move(to: CGPoint(x: -8, y: y))
                        for seg in 0..<6 {
                            let sx = CGFloat(seg) * (w / 5)
                            p.addQuadCurve(to: CGPoint(x: sx + w / 5, y: y),
                                           control: CGPoint(x: sx + w / 10, y: y + (seg % 2 == 0 ? -16 : 16)))
                        }
                        ctx.stroke(p, with: .color(accent.opacity(0.32 - Double(i) * 0.022)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
                    }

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
                    var gloss = Path()
                    gloss.move(to: CGPoint(x: w * 0.42, y: 0))
                    gloss.addLine(to: CGPoint(x: w, y: 0))
                    gloss.addLine(to: CGPoint(x: w, y: h * 0.72))
                    gloss.closeSubpath()
                    ctx.fill(gloss, with: .color(Color.white.opacity(0.07)))
                    let ring1 = Path(ellipseIn: CGRect(x: w * 0.56, y: h * 0.08, width: h * 0.88, height: h * 0.88))
                    let ring2 = Path(ellipseIn: CGRect(x: w * 0.62, y: h * 0.18, width: h * 0.68, height: h * 0.68))
                    ctx.stroke(ring1, with: .color(accent.opacity(0.22)), lineWidth: 1.4)
                    ctx.stroke(ring2, with: .color(Color.white.opacity(0.10)), lineWidth: 0.9)
                }
            }

            // Subtle dark scrim top/bottom so white card typography is ALWAYS >= 7:1 legible
            LinearGradient(
                colors: [Color.black.opacity(0.24), Color.clear, Color.black.opacity(0.32)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}
