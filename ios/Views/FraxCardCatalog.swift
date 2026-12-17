import SwiftUI

/// Frax v15.0 Video-2 Faithful Card Style Categories — ANY wallet, bank, e-money, or cash account can wear ANY design!
enum CardStyleCategory: String, CaseIterable, Identifiable {
    case all = "Semua"
    case fraxStudio = "Desain Frax"
    case bankWallet = "Semua desain IDR"
    case bcaGroup = "BCA"
    case mandiriBriBni = "Mandiri · BRI · BNI"
    case digitalEwallet = "Digital & E-Wallet"

    var id: String { rawValue }
}

/// Video 2 Exact Visual Painters (Studio Artworks + Iconic Indonesian Bank Editions!)
enum ProceduralPatternKind: String, Codable {
    // Video 2 Studio Artworks (Frames 01-03)
    case horizonSun
    case inkRibbon
    case kawungFade
    case directionalHalftone
    case megaMendungGlow
    case mintTopo
    case neonArcs
    case peachCircles
    case reefWaves
    case duskDunes
    case emberSilk
    case ditherOrb
    case grainyDual
    case wavesCurtain
    case amberWeave
    case citrusBauhaus

    // Video 2 Official Indonesian Bank Edition Signatures (Frames 03-15)
    case bcaCenderawasih     // BCA Paspor Blue/Gold/Platinum GPN
    case bcaFloatingSquares  // BCA Paspor Mastercard Blue/Gold/Platinum
    case bcaBlackPetals      // BCA Black / Mastercard Black / Precious JCB
    case bcaAmexOrnate       // BCA AMEX silver border medallion
    case bcaBatikCrimson     // BCA Platinum Batik / Syariah
    case bcaChromeGlobe      // BCA Platinum Mastercard globe
    case bcaRainbowArc       // BCA Blibli Tiket / Xpresi
    case bniFloralBatik      // BNI Debit GPN / Gold / Silver / Black
    case bniSplitBlock       // BNI Emerald Debit
    case bniGarudaWeave      // BNI Garuda Signature / JCB koi
    case briMonogramDark     // BRI Prioritas Visa Infinite / Nex / Platinum
    case briTokopediaQr      // BRI Tokopedia / Paper Universe / Ovo U
    case mandiriFingerprint  // Mandiri Platinum concentric fingerprint
    case mandiriSolarDots    // Mandiri Prioritas radial dot solar matrix
    case mandiriHeritage     // Mandiri Debit GPN Gold 2026 / Skyz / Bonvoy
    case mandiriAero         // Mandiri MyPertamina / Plus / Shopee / Livin
    case bjbGunungan         // Bank BJB Classic/Gold/Silver Wayang Gunungan
    case bluWave             // blu Garuda / blu Platinum cyan wave
    case bsiCrescent         // BSI Hasanah Gold / Platinum crescent
    case cimbDiamonds        // CIMB Niaga crimson geometric diamonds
    case danamonWave         // Danamon GPN / JCB / Platinum / Privilege / Grab
    case gopayCircuit        // GoPay teal neon circuit / GoPay Later
    case hsbcFacetedLion     // HSBC Premier / Platinum / Signature / Live+
    case kromGiantK          // Krom purple giant K / LINE / LinkAja / Kredivo
    case maybankRibbon       // Maybank Silver / Platinum / Mini
    case megaGiantM          // Mega Gold giant M / First / Bliv
    case ocbcSunWheel        // OCBC Titanium sun-wheel / Voyage satin
    case ovoConcentric       // OVO neon violet rings / AstraPay / Akulaku
    case paninDotMatrix      // Panin Gold dot matrix / Infinite / Platinum
    case permataSignature    // Permata ME / Priority / Preferred / Private / Moxaku
    case uobZenithWave       // UOB Zenith 3D wave / TMRW / Garuda / Privimiles
    case bankOfficial        // Clean official ribbon fallback for regional BPDs & others
}

struct FraxCardDesignItem: Identifiable, Hashable {
    let id: String
    let name: String
    let badgeCode: String
    let category: CardStyleCategory
    let startHex: String
    let endHex: String
    let accentHex: String
    let pattern: ProceduralPatternKind?
    let isBundledAsset: Bool
    let isLightCanvas: Bool
}

/// Complete Video-2 Faithful Frax v15.0 Card Design Catalog
/// - 30 Exact Video-2 Studio Artworks ("Desain Frax") with subtle engraved `frax.` hallmark!
/// - 125+ Official Indonesian Bank & E-Wallet Editions ("Semua desain IDR") matching Video 2!
enum FraxCardDesignCatalog {
    static let allDesigns: [FraxCardDesignItem] = {
        var list: [FraxCardDesignItem] = []

        func add(_ id: String, _ name: String, _ code: String, _ cat: CardStyleCategory, _ c1: String, _ c2: String, _ acc: String, _ pat: ProceduralPatternKind?, bundled: Bool = false, light: Bool = false) {
            list.append(FraxCardDesignItem(
                id: id, name: name, badgeCode: code, category: cat,
                startHex: c1, endHex: c2, accentHex: acc,
                pattern: pat, isBundledAsset: bundled, isLightCanvas: light
            ))
        }

        // MARK: 1. EXACT VIDEO 2 STUDIO ARTWORKS ("Desain Frax" — Frames 01, 02, 03!)
        add("studio_horizon_sun", "Horizon Sun", "SUN", .fraxStudio, "0A1228", "1D4ED8", "FDE68A", .horizonSun)
        add("studio_ink_gold", "Ink Gold", "FRX", .fraxStudio, "0B0C0E", "16181D", "E2C478", .inkRibbon)
        add("studio_ink_lime", "Ink Lime", "INK", .fraxStudio, "0B0C0D", "131614", "A3E635", .inkRibbon)
        add("studio_kawung_ink", "Kawung Ink", "KWG", .fraxStudio, "0C0D0F", "1A1C16", "C8D654", .kawungFade)
        add("studio_kawung_sogan", "Kawung Sogan", "SGN", .fraxStudio, "24130B", "472716", "D69F6A", .kawungFade)
        add("studio_lime_halftone", "Lime Halftone", "HLF", .fraxStudio, "C8FF00", "9AE600", "121808", .directionalHalftone, light: true)
        add("studio_halftone_sunset", "Halftone Sunset", "HLF", .fraxStudio, "1F0A24", "EA580C", "FDE047", .directionalHalftone)
        add("studio_halftone_ultra", "Halftone Ultraviolet", "HLF", .fraxStudio, "15092B", "7C3AED", "F0ABFC", .directionalHalftone)
        add("studio_mega_mendung", "Mega Mendung", "MGM", .fraxStudio, "0B1836", "142959", "93C5FD", .megaMendungGlow)
        add("studio_mint_topo", "Mint Topo", "MNT", .fraxStudio, "082418", "0F3D29", "34D399", .mintTopo)
        add("studio_neon_arcs", "Neon Arcs", "ARC", .fraxStudio, "0A0D14", "111827", "38BDF8", .neonArcs)
        add("studio_peach_circles", "Peach Circles", "PCH", .fraxStudio, "FCE4D6", "FAD1C8", "F472B6", .peachCircles, light: true)
        add("studio_reef_waves", "Reef Waves", "RWF", .fraxStudio, "0B4C6A", "10B981", "E879F9", .reefWaves)
        add("studio_dusk_dunes", "Dusk Dunes", "DUN", .fraxStudio, "FDBA8C", "9D4E6E", "4338CA", .duskDunes)
        add("studio_ember_silk", "Ember Silk", "SLK", .fraxStudio, "360408", "991B1B", "F87171", .emberSilk)
        add("studio_dither_lime", "Dither Lime", "DTH", .fraxStudio, "0F1A07", "84CC16", "D9F99D", .ditherOrb)
        add("studio_dither_neon", "Dither Neon", "DTH", .fraxStudio, "0E132B", "06B6D4", "EC4899", .ditherOrb)
        add("studio_dither_peach", "Dither Peach", "DTH", .fraxStudio, "B89EA8", "F5B8C8", "FFF1F2", .ditherOrb, light: true)
        add("studio_dither_reef", "Dither Reef", "DTH", .fraxStudio, "066B5E", "10B981", "F0ABFC", .ditherOrb)
        add("studio_dither_sunset", "Dither Sunset", "DTH", .fraxStudio, "250B59", "EA580C", "FACC15", .ditherOrb)
        add("studio_dither_ultra", "Dither Ultraviolet", "DTH", .fraxStudio, "24095C", "6D28D9", "E879F9", .ditherOrb)
        add("studio_grainy_ember", "Grainy Ember", "GRN", .fraxStudio, "B91C1C", "EA580C", "FDE047", .grainyDual)
        add("studio_grainy_horizon", "Grainy Horizon", "GRN", .fraxStudio, "122C54", "2563EB", "E5D4A1", .grainyDual)
        add("studio_grainy_lagoon", "Grainy Lagoon", "GRN", .fraxStudio, "0369A1", "0EA5E9", "67E8F9", .grainyDual)
        add("studio_grainy_lime", "Grainy Lime", "GRN", .fraxStudio, "131F05", "84CC16", "ECFCCB", .grainyDual)
        add("studio_grainy_sunset", "Grainy Sunset", "GRN", .fraxStudio, "3B0764", "DB2777", "FDBA74", .grainyDual)
        add("studio_waves_sunset", "Waves Sunset", "WVS", .fraxStudio, "2B0A4E", "EA580C", "FACC15", .wavesCurtain)
        add("studio_waves_ultra", "Waves Ultraviolet", "WVS", .fraxStudio, "240750", "7C3AED", "F0ABFC", .wavesCurtain)
        add("studio_amber_weave", "Amber Weave", "AMB", .fraxStudio, "2B1A0C", "7C4A19", "E2C478", .amberWeave)
        add("studio_citrus_bauhaus", "Citrus Bauhaus", "BHS", .fraxStudio, "18202C", "D97706", "FDE047", .citrusBauhaus)

        // MARK: 2. EXACT VIDEO 2 OFFICIAL INDONESIAN BANK EDITIONS ("Semua desain IDR" — Frames 03-15!)
        // --- BCA Editions ---
        add("v2_bca_amex", "BCA AMEX", "AMEX", .bcaGroup, "CBD5E1", "94A3B8", "334155", .bcaAmexOrnate, light: true)
        add("v2_bca_black", "BCA Black", "BCA", .bcaGroup, "090B0E", "232730", "E2C478", .bcaBlackPetals)
        add("v2_bca_mc_black", "BCA Mastercard Black", "BCA", .bcaGroup, "0B0C10", "1F232C", "94A3B8", .bcaBlackPetals)
        add("v2_bca_paspor_blue_gpn", "BCA Paspor Blue GPN", "BCA", .bcaGroup, "004C97", "0088CE", "E0F2FE", .bcaCenderawasih)
        add("v2_bca_paspor_gold_gpn", "BCA Paspor Gold GPN", "BCA", .bcaGroup, "7A5610", "C89B2B", "FEF3C7", .bcaCenderawasih)
        add("v2_bca_paspor_plat_gpn", "BCA Paspor Platinum GPN", "BCA", .bcaGroup, "101217", "2D313B", "CBD5E1", .bcaCenderawasih)
        add("v2_bca_paspor_mc_blue", "BCA Paspor Mastercard Blue", "BCA", .bcaGroup, "0267A8", "38BDF8", "BAE6FD", .bcaFloatingSquares)
        add("v2_bca_paspor_mc_gold", "BCA Paspor Mastercard Gold", "BCA", .bcaGroup, "735215", "D4AF37", "FEF08A", .bcaFloatingSquares)
        add("v2_bca_paspor_mc_plat", "BCA Paspor Mastercard Platinum", "BCA", .bcaGroup, "181B22", "4B5563", "E2E8F0", .bcaFloatingSquares)
        add("v2_bca_platinum_batik", "BCA Platinum Batik", "BCA", .bcaGroup, "580614", "991B1B", "E8C372", .bcaBatikCrimson)
        add("v2_bca_platinum_mc", "BCA Platinum Mastercard", "BCA", .bcaGroup, "CBD5E1", "E2E8F0", "1D4ED8", .bcaChromeGlobe, light: true)
        add("v2_bca_precious_jcb", "BCA Precious JCB", "JCB", .bcaGroup, "090A0D", "272B35", "E2E8F0", .bcaBlackPetals)
        add("v2_bca_blibli_tiket", "BCA Blibli Tiket Mastercard", "BCA", .bcaGroup, "091A3E", "1D4ED8", "FDE047", .bcaRainbowArc)
        add("v2_bca_syariah", "BCA Syariah Debit", "BCAS", .bcaGroup, "0E1014", "24262B", "F3E8D0", .bcaBatikCrimson)
        add("v2_bca_xpresi_travel", "BCA Xpresi Traveling", "XPR", .bcaGroup, "99F6E4", "A7F3D0", "0F766E", .bcaRainbowArc, light: true)

        // --- BNI Editions ---
        add("v2_bni_debit_gpn", "BNI Debit GPN", "BNI", .mandiriBriBni, "C2410C", "F97316", "38BDF8", .bniFloralBatik)
        add("v2_bni_debit_gold", "BNI Debit Gold Mastercard", "BNI", .mandiriBriBni, "9A5B06", "EAB308", "DC2626", .bniFloralBatik)
        add("v2_bni_debit_mc", "BNI Debit Mastercard", "BNI", .mandiriBriBni, "111318", "262932", "CBD5E1", .bniFloralBatik)
        add("v2_bni_debit_silver", "BNI Mastercard Debit Silver", "BNI", .mandiriBriBni, "4B5563", "6B7280", "F97316", .bniFloralBatik)
        add("v2_bni_emerald", "BNI Emerald Debit", "EMR", .mandiriBriBni, "374151", "0B0C0E", "E2E8F0", .bniSplitBlock)
        add("v2_bni_garuda", "BNI Garuda Signature", "GA", .mandiriBriBni, "21140B", "784421", "E5C370", .bniGarudaWeave)
        add("v2_bni_jcb_ultimate", "BNI JCB Ultimate", "JCB", .mandiriBriBni, "0D0E12", "232018", "F59E0B", .bniGarudaWeave)
        add("v2_bni_mapclub", "BNI Mapclub", "BNI", .mandiriBriBni, "6B071B", "9F1239", "F43F5E", .cimbDiamonds)

        // --- BRI Editions ---
        add("v2_bri_prioritas_inf", "BRI Prioritas Visa Infinite", "BRI", .mandiriBriBni, "211814", "3A2B22", "E2C478", .briMonogramDark)
        add("v2_bri_nex", "BRI Nex", "NEX", .mandiriBriBni, "0056D6", "0284C7", "E0F2FE", .briMonogramDark)
        add("v2_bri_ovo_u", "BRI Ovo U Card", "OVO", .mandiriBriBni, "FAF3E8", "F5E6D3", "6D28D9", .briTokopediaQr, light: true)
        add("v2_bri_paper_universe", "BRI Paper Universe", "BRI", .mandiriBriBni, "062047", "0F4C81", "84CC16", .briTokopediaQr)
        add("v2_bri_platinum_mc", "BRI Platinum Mastercard", "BRI", .mandiriBriBni, "9CA3AF", "D1D5DB", "F8FAFC", .briMonogramDark, light: true)
        add("v2_bri_samsung_sig", "BRI Samsung Visa Signature", "BRI", .mandiriBriBni, "0A2472", "2563EB", "38BDF8", .bluWave)
        add("v2_bri_tokopedia", "BRI Tokopedia Card", "TKP", .mandiriBriBni, "090B0E", "14181F", "22C55E", .briTokopediaQr)

        // --- Mandiri Editions ---
        add("v2_mandiri_gpn_gold_2026", "Mandiri Debit GPN Gold 2026", "MDR", .mandiriBriBni, "2B1D0A", "785219", "F5D06B", .mandiriHeritage)
        add("v2_mandiri_platinum", "Mandiri Platinum", "MDR", .mandiriBriBni, "0D0F14", "242832", "CBD5E1", .mandiriFingerprint)
        add("v2_mandiri_prioritas", "Mandiri Prioritas Credit", "PRI", .mandiriBriBni, "090A0D", "1B1E26", "E2C478", .mandiriSolarDots)
        add("v2_mandiri_bonvoy", "Mandiri Bonvoy", "MDR", .mandiriBriBni, "091C42", "173673", "60A5FA", .mandiriHeritage)
        add("v2_mandiri_plus", "Mandiri Plus Card", "MDR", .mandiriBriBni, "0D1E63", "1E40AF", "F59E0B", .mandiriAero)
        add("v2_mandiri_mypertamina", "Mandiri MyPertamina", "MDR", .mandiriBriBni, "0F1115", "2E323B", "94A3B8", .mandiriAero)
        add("v2_mandiri_shopee", "Mandiri Shopee", "MDR", .mandiriBriBni, "DC2626", "F97316", "1E3A8A", .mandiriAero)
        add("v2_mandiri_livin_everyday", "Mandiri Livin Everyday", "MDR", .mandiriBriBni, "0B0D11", "16241B", "22C55E", .mandiriAero)

        // --- BJB, BSI, blu, CIMB, Danamon, HSBC, Maybank, Mega, OCBC, Panin, Permata, UOB, Digital & E-Wallet ---
        add("v2_bjb_classic", "BJB Classic GPN", "BJB", .bankWallet, "005AA7", "0EA5E9", "BAE6FD", .bjbGunungan)
        add("v2_bjb_gold", "BJB Gold GPN", "BJB", .bankWallet, "8C6310", "EAB308", "FEF08A", .bjbGunungan)
        add("v2_bjb_silver", "BJB Silver GPN", "BJB", .bankWallet, "6B7280", "CBD5E1", "F8FAFC", .bjbGunungan, light: true)
        add("v2_blu_garuda", "Blu Garuda Debit", "blu", .digitalEwallet, "09192F", "0F2E52", "22D3EE", .bluWave)
        add("v2_blu_platinum", "Blu Platinum Debit", "blu", .digitalEwallet, "0D1117", "161B24", "22D3EE", .bluWave)
        add("v2_bsi_hasanah_gold", "BSI Hasanah Gold", "BSI", .bankWallet, "6E501A", "C79E42", "FEF3C7", .bsiCrescent)
        add("v2_bsi_hasanah_plat", "BSI Hasanah Platinum", "BSI", .bankWallet, "1C2129", "4B5563", "E2E8F0", .bsiCrescent)
        add("v2_cimb_debit_mc", "CIMB Debit Mastercard", "CIMB", .bankWallet, "7F0812", "DC2626", "FCA5A5", .cimbDiamonds)
        add("v2_danamon_gpn", "Danamon Debit GPN", "BDMN", .bankWallet, "991B1B", "EF4444", "FDE047", .danamonWave)
        add("v2_danamon_mc", "Danamon Debit Mastercard", "BDMN", .bankWallet, "C2410C", "F59E0B", "FEF08A", .danamonWave)
        add("v2_danamon_jcb", "Danamon JCB Precious", "JCB", .bankWallet, "0C0D10", "1F2229", "F59E0B", .danamonWave)
        add("v2_danamon_optimal", "Danamon Optimal Debit", "BDMN", .bankWallet, "064E3B", "047857", "34D399", .danamonWave)
        add("v2_danamon_platinum", "Danamon Platinum Visa", "BDMN", .bankWallet, "23130E", "6E3B2B", "FDBA74", .danamonWave)
        add("v2_danamon_privilege", "Danamon Privilege Debit", "BDMN", .bankWallet, "0B0C0E", "1E2026", "94A3B8", .danamonWave)
        add("v2_danamon_grab", "Danamon Visa Grab", "GRAB", .bankWallet, "F8FAFC", "F1F5F9", "16A34A", .danamonWave, light: true)
        add("v2_gopay_teal", "GoPay", "gp", .digitalEwallet, "044D54", "0D7377", "5EEAD4", .gopayCircuit)
        add("v2_gopay_later", "GoPay Later", "gp+", .digitalEwallet, "07243D", "0F3D5E", "38BDF8", .gopayCircuit)
        add("v2_hsbc_liveplus", "HSBC Live+ Visa", "HSBC", .bankWallet, "991B1B", "1D4ED8", "FCA5A5", .hsbcFacetedLion)
        add("v2_hsbc_premier", "HSBC Premier Mastercard", "HSBC", .bankWallet, "160B36", "3B1E7A", "A78BFA", .hsbcFacetedLion)
        add("v2_hsbc_platinum", "HSBC Visa Platinum", "HSBC", .bankWallet, "64748B", "CBD5E1", "F8FAFC", .hsbcFacetedLion, light: true)
        add("v2_hsbc_signature", "HSBC Visa Signature", "HSBC", .bankWallet, "0E1015", "2D323E", "CBD5E1", .hsbcFacetedLion)
        add("v2_jenius_mystic", "Jenius Mystic Green", "JNS", .digitalEwallet, "143D30", "7F1D1D", "F5E1A4", .bniSplitBlock)
        add("v2_jenius_plat_blue", "Jenius Platinum Blue", "JNS", .digitalEwallet, "072959", "0284C7", "7DD3FC", .bniSplitBlock)
        add("v2_kb_gpn", "KB Bank GPN Debit", "KBB", .bankWallet, "2563EB", "60A5FA", "E0F2FE", .bcaCenderawasih)
        add("v2_kb_mc", "KB Bank Mastercard Debit", "KBB", .bankWallet, "B45309", "FACC15", "FEF08A", .bcaCenderawasih)
        add("v2_kredivo", "Kredivo", "KRD", .digitalEwallet, "FAEDE4", "F5E0D0", "EA580C", .kromGiantK, light: true)
        add("v2_krom_debit", "Krom Debit", "KRM", .digitalEwallet, "2E0E70", "5B21B6", "C4B5FD", .kromGiantK)
        add("v2_line_bank", "LINE Bank Visa Debit", "LINE", .digitalEwallet, "3B1385", "6D28D9", "F472B6", .kromGiantK)
        add("v2_linkaja", "LinkAja", "LA", .digitalEwallet, "7F091A", "B91C1C", "FCA5A5", .kromGiantK)
        add("v2_maybank_silver", "Maybank Debit Silver", "MAYB", .bankWallet, "6B7280", "CBD5E1", "FACC15", .maybankRibbon, light: true)
        add("v2_maybank_mini", "Maybank Mini Visa Infinite", "MAYB", .bankWallet, "090A0D", "1D1F25", "94A3B8", .maybankRibbon)
        add("v2_maybank_platinum", "Maybank Platinum", "MAYB", .bankWallet, "0B0C0F", "262A34", "E2E8F0", .maybankRibbon)
        add("v2_mega_bliv_navy", "Mega Bliv Navy", "MEGA", .bankWallet, "0E2A5E", "1E3A8A", "D9F99D", .megaGiantM)
        add("v2_mega_bliv_yellow", "Mega Bliv Yellow", "MEGA", .bankWallet, "EAB308", "FACC15", "DC2626", .megaGiantM, light: true)
        add("v2_mega_first", "Mega First", "MEGA", .bankWallet, "081736", "0F2859", "E2C478", .megaGiantM)
        add("v2_mega_gold", "Mega Gold", "MEGA", .bankWallet, "8C5E12", "D9A436", "FEF08A", .megaGiantM)
        add("v2_ocbc_titanium", "OCBC Titanium", "OCBC", .bankWallet, "003B8E", "06B6D4", "67E8F9", .ocbcSunWheel)
        add("v2_ocbc_voyage", "OCBC Voyage", "OCBC", .bankWallet, "857052", "C4AE8E", "FAF3E0", .ocbcSunWheel)
        add("v2_ocbc_premier", "OCBC Premier Debit", "OCBC", .bankWallet, "0A0B0E", "1F222A", "E2C478", .ocbcSunWheel)
        add("v2_ovo", "OVO", "OVO", .digitalEwallet, "2E146B", "4C1D95", "A78BFA", .ovoConcentric)
        add("v2_panin_gold", "Panin Visa Gold Credit", "PNBN", .bankWallet, "3B270B", "855B19", "FEF08A", .paninDotMatrix)
        add("v2_panin_infinite", "Panin Visa Infinite Credit", "PNBN", .bankWallet, "081838", "0F295C", "E2C478", .paninDotMatrix)
        add("v2_panin_platinum", "Panin Visa Platinum Credit", "PNBN", .bankWallet, "2D313A", "525866", "E2E8F0", .paninDotMatrix)
        add("v2_permata_me_credit", "Permata ME Credit", "ME", .bankWallet, "0A0B0F", "1E2028", "EC4899", .permataSignature)
        add("v2_permata_me_debit", "Permata ME Debit", "ME", .bankWallet, "046C4E", "10B981", "67E8F9", .permataSignature)
        add("v2_permata_moxaku", "Permata Moxaku Debit", "PRM", .bankWallet, "0A1D56", "1E3A8A", "FACC15", .permataSignature)
        add("v2_permata_preferred", "Permata Preferred Debit", "PRM", .bankWallet, "5E0510", "B91C1C", "FCA5A5", .permataSignature)
        add("v2_permata_priority", "Permata Priority Debit", "PRM", .bankWallet, "0E0C0A", "261E14", "E2C478", .permataSignature)
        add("v2_permata_private", "Permata Private Debit", "PRM", .bankWallet, "07142E", "102B5C", "38BDF8", .permataSignature)
        add("v2_permata_reward", "Permata Reward Card", "PRM", .bankWallet, "14161B", "363B47", "E2E8F0", .permataSignature)
        add("v2_pluang", "Pluang", "PLG", .digitalEwallet, "1E1CE6", "3B38F5", "E0E7FF", .kromGiantK)
        add("v2_spaylater", "SPayLater", "SPL", .digitalEwallet, "6E1D0C", "9A3412", "FDBA74", .kromGiantK)
        add("v2_akulaku", "Akulaku", "AKL", .digitalEwallet, "7F091A", "991B1B", "F87171", .ovoConcentric)
        add("v2_astrapay", "AstraPay", "AST", .digitalEwallet, "093180", "1D4ED8", "93C5FD", .ovoConcentric)
        add("v2_tpaylater", "TPayLater", "TPL", .digitalEwallet, "0B2B6B", "1D4ED8", "60A5FA", .bluWave)
        add("v2_uob_garuda", "UOB Garuda", "UOB", .bankWallet, "0C0D10", "22252D", "CBD5E1", .uobZenithWave)
        add("v2_uob_preferred", "UOB Preferred", "UOB", .bankWallet, "041847", "1D4ED8", "60A5FA", .uobZenithWave)
        add("v2_uob_privimiles", "UOB Privimiles", "UOB", .bankWallet, "121419", "2C303A", "E2E8F0", .uobZenithWave)
        add("v2_uob_tmrw", "UOB TMRW", "TMRW", .digitalEwallet, "3B0764", "EC4899", "F59E0B", .uobZenithWave)
        add("v2_uob_tmrw_gpn", "UOB TMRW GPN Debit", "TMRW", .digitalEwallet, "FACC15", "EC4899", "2563EB", .uobZenithWave, light: true)
        add("v2_uob_zenith", "UOB Zenith", "UOB", .bankWallet, "141B24", "273444", "64748B", .uobZenithWave)

        // MARK: 3. ALL 75 BASE OFFICIAL PRESETS (Incl. Bundled Crisp JPEGs: BCA Prioritas, Mandiri Gold, Bank NTT, ShopeePay, GoPay, DANA, OVO, BRI, BNI, BSI, Jago, SeaBank...)
        for p in ALL_ACCOUNT_PRESETS {
            let isBundled = p.assetName.hasPrefix("card_")
            let cat: CardStyleCategory = {
                let low = p.name.lowercased()
                if low.contains("bca") && !low.contains("blu") { return .bcaGroup }
                if low.contains("mandiri") || low.contains("bri") || low.contains("bni") { return .mandiriBriBni }
                if p.type == .ewallet || low.contains("jago") || low.contains("seabank") || low.contains("blu") || low.contains("jenius") || low.contains("neo") || low.contains("allo") || low.contains("superbank") || low.contains("krom") || low.contains("saqu") || low.contains("line") {
                    return .digitalEwallet
                }
                return .bankWallet
            }()
            add(p.assetName, p.name, p.shortCode, cat, p.startHex, p.endHex, p.badgeHex, isBundled ? nil : .bankOfficial, bundled: isBundled)
        }

        // Strict deduplication by ID so ForEach & Dictionary NEVER collide!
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
        switch category {
        case .all: return allDesigns
        case .bankWallet: return allDesigns.filter { $0.category != .fraxStudio }
        default: return allDesigns.filter { $0.category == category }
        }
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

enum FraxWatermarkPosition {
    case centerMiddle   // Clean quiet zone centered between EMV chip & VISA badge on live cards!
    case bottomRight    // Clean micro-hallmark corner on Gallery thumbnails!
}

/// High-Craft 120fps Card Artwork Renderer with Subtle Engraved `frax.` Hallmark + NSCache GPU Bitmap Acceleration!
struct FraxCardArtworkView: View {
    let assetId: String
    var useBitmapCache: Bool = false
    var showWatermark: Bool = true
    var watermarkPosition: FraxWatermarkPosition = .centerMiddle

    @State private var cachedImage: UIImage? = nil

    var body: some View {
        let item = FraxCardDesignCatalog.item(for: assetId)
        let isLight = item?.isLightCanvas ?? false

        ZStack {
            if let item, !item.isBundledAsset, let kind = item.pattern {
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

            // Tasteful, Subtle Engraved `frax.` Hallmark — ZERO Overlap with VISA, EMV Chip, or Edit Icon!
            if showWatermark {
                let mark = HStack(spacing: 0) {
                    Text("frax")
                        .font(FraxFont.display(8.5))
                        .tracking(0.35)
                        .foregroundStyle(isLight ? Color.black.opacity(0.36) : Color.white.opacity(0.38))
                    Text(".")
                        .font(FraxFont.display(9.5))
                        .foregroundStyle(FraxTheme.goldLight.opacity(isLight ? 0.78 : 0.82))
                }

                Group {
                    switch watermarkPosition {
                    case .centerMiddle:
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                mark
                                Spacer()
                            }
                            .padding(.bottom, 16)
                        }
                    case .bottomRight:
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                mark
                            }
                            .padding(.trailing, 10)
                            .padding(.bottom, 8)
                        }
                    }
                }
                .allowsHitTesting(false)
            }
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
            LinearGradient(colors: [c1, c2], startPoint: .topLeading, endPoint: .bottomTrailing)

            Canvas { ctx, size in
                let w = size.width
                let h = size.height

                switch kind {
                // MARK: Video 2 Studio Artworks
                case .horizonSun:
                    // Deep indigo twilight sky + striped cream half-sun + horizontal water reflection bars!
                    let sky = Path(CGRect(x: 0, y: 0, width: w, height: h * 0.66))
                    ctx.fill(sky, with: .linearGradient(Gradient(colors: [c1, c2]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.66)))
                    let sea = Path(CGRect(x: 0, y: h * 0.66, width: w, height: h * 0.34))
                    ctx.fill(sea, with: .color(Color(hex: "080F20")))
                    // Sun disc clipped above horizon with subtle scan-lines
                    let sx = w * 0.72, sy = h * 0.66, sr = h * 0.24
                    var sun = Path()
                    sun.addArc(center: CGPoint(x: sx, y: sy), radius: sr, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
                    sun.closeSubpath()
                    ctx.fill(sun, with: .color(accent))
                    for band in 0..<5 {
                        let by = sy - CGFloat(band) * 4.5 - 2
                        ctx.fill(Path(CGRect(x: sx - sr, y: by, width: sr * 2, height: 1.2)), with: .color(c2.opacity(0.45)))
                    }
                    // Calm glowing reflection bars on water
                    for r in 0..<6 {
                        let ry = sy + 4 + CGFloat(r) * 4.8
                        let rw = sr * (1.8 - CGFloat(r) * 0.24)
                        ctx.fill(Path(CGRect(x: sx - rw / 2, y: ry, width: rw, height: 1.4)), with: .color(accent.opacity(0.32 - Double(r) * 0.045)))
                    }

                case .inkRibbon:
                    // Pure matte obsidian + luminous organic silk beam hugging bottom-right (Video 2 `Ink Lime` / `Ink Gold`!)
                    for layer in 0..<5 {
                        var p = Path()
                        let lift = CGFloat(layer) * 5
                        p.move(to: CGPoint(x: w * 0.34, y: h + 10))
                        p.addCurve(to: CGPoint(x: w + 10, y: h * 0.56 - lift),
                                   control1: CGPoint(x: w * 0.60, y: h * 0.88 - lift),
                                   control2: CGPoint(x: w * 0.84, y: h * 0.76 - lift))
                        ctx.stroke(p, with: .color(accent.opacity(0.10 + Double(4 - layer) * 0.08)), style: StrokeStyle(lineWidth: CGFloat(18 - layer * 3), lineCap: .round))
                    }

                case .kawungFade:
                    // Video 2 `Kawung Ink` & `Kawung Sogan`: smooth dark left fading into geometric Kawung petals on right!
                    let step: CGFloat = 20
                    for row in 0...Int(h / step) + 1 {
                        for col in 0...Int(w / step) + 1 {
                            let cx = CGFloat(col) * step
                            let cy = CGFloat(row) * step
                            let fade = max(0.0, min(1.0, (cx / w - 0.28) / 0.72))
                            guard fade > 0.04 else { continue }
                            for a in 0..<4 {
                                let rad = CGFloat(a) * .pi / 2 + .pi / 4
                                let ox = cx + cos(rad) * 5.2
                                let oy = cy + sin(rad) * 5.2
                                let oval = Path(ellipseIn: CGRect(x: ox - 4.0, y: oy - 2.6, width: 8.0, height: 5.2))
                                ctx.stroke(oval, with: .color(accent.opacity(0.42 * fade)), lineWidth: 0.8)
                            }
                            ctx.fill(Path(ellipseIn: CGRect(x: cx - 1.3, y: cy - 1.3, width: 2.6, height: 2.6)), with: .color(accent.opacity(0.50 * fade)))
                        }
                    }

                case .directionalHalftone:
                    // Video 2 `Lime Halftone` / `Halftone Sunset`: crisp left-to-right growing dot matrix!
                    let step: CGFloat = 7.5
                    for row in 0...Int(h / step) {
                        for col in 0...Int(w / step) {
                            let x = CGFloat(col) * step
                            let y = CGFloat(row) * step
                            let t = max(0, (x / w - 0.34) / 0.66)
                            if t > 0.05 {
                                let r = CGFloat(t * 2.55)
                                ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(accent.opacity(0.20 + t * 0.75)))
                            }
                        }
                    }

                case .megaMendungGlow:
                    // Video 2 `Mega Mendung`: deep midnight navy + soft glowing luminous cyan-white clouds on edges!
                    let clouds: [(CGFloat, CGFloat, CGFloat)] = [
                        (w * 0.92, h * 0.14, 24), (w * 0.84, h * 0.18, 17),
                        (w * 0.82, h * 0.76, 32), (w * 0.70, h * 0.80, 22), (w * 0.94, h * 0.78, 22),
                        (w * 0.44, h * 0.96, 26), (w * 0.34, h * 0.98, 18)
                    ]
                    for (cx, cy, r) in clouds {
                        ctx.fill(Path(ellipseIn: CGRect(x: cx - r * 1.45, y: cy - r * 1.15, width: r * 2.9, height: r * 2.3)), with: .color(accent.opacity(0.24)))
                        ctx.fill(Path(ellipseIn: CGRect(x: cx - r * 1.15, y: cy - r * 0.85, width: r * 2.3, height: r * 1.7)), with: .color(Color.white.opacity(0.84)))
                    }

                case .mintTopo:
                    // Video 2 `Mint Topo`: deep forest green with tight delicate concentric contour loops on right!
                    for ring in 0..<18 {
                        let r = 8.0 + Double(ring) * 8.5
                        var p = Path()
                        for deg in stride(from: 0.0, through: 360.0, by: 6.0) {
                            let rad = deg * .pi / 180.0
                            let warp = sin(rad * 3.0 + Double(ring) * 0.35) * 6.0 + cos(rad * 4.0) * 3.5
                            let pt = CGPoint(x: w * 0.68 + CGFloat(cos(rad) * (r + warp)), y: h * 0.62 + CGFloat(sin(rad) * (r * 0.76 + warp * 0.5)))
                            if deg == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                        }
                        p.closeSubpath()
                        ctx.stroke(p, with: .color(accent.opacity(0.28 - Double(ring) * 0.011)), lineWidth: 0.75)
                    }

                case .neonArcs:
                    // Video 2 `Neon Arcs`: matte obsidian with crisp thin quarter-circle rings from bottom-left!
                    let origin = CGPoint(x: 0, y: h)
                    for ring in 1...14 {
                        let r = CGFloat(ring) * 14.5
                        var arc = Path()
                        arc.addArc(center: origin, radius: r, startAngle: .degrees(270), endAngle: .degrees(360), clockwise: false)
                        ctx.stroke(arc, with: .color(Color.white.opacity(0.18 - Double(ring) * 0.008)), lineWidth: 0.85)
                    }

                case .peachCircles:
                    // Video 2 `Peach Circles`: warm blush cream with soft translucent overlapping rose orbs!
                    let orbs: [(CGFloat, CGFloat, CGFloat, Double)] = [
                        (w * 0.88, h * 0.34, h * 0.42, 0.24),
                        (w * 0.78, h * 0.66, h * 0.52, 0.34),
                        (w * 0.56, h * 0.90, h * 0.46, 0.28)
                    ]
                    for (cx, cy, r, op) in orbs {
                        ctx.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(accent.opacity(op)))
                    }

                case .reefWaves:
                    // Video 2 `Reef Waves`: vivid layered ocean bands (deep teal -> emerald -> aqua -> lilac surf!)
                    let bands: [(CGFloat, Color)] = [
                        (0.24, Color(hex: "0F6C82")),
                        (0.42, Color(hex: "10B981")),
                        (0.60, Color(hex: "2DD4BF")),
                        (0.76, Color(hex: "7DD3FC")),
                        (0.88, Color(hex: "E879F9"))
                    ]
                    for (idx, b) in bands.enumerated() {
                        var p = Path()
                        let y = h * b.0
                        p.move(to: CGPoint(x: -10, y: y))
                        p.addCurve(to: CGPoint(x: w * 0.50, y: y - 8 + CGFloat(idx % 2 == 0 ? 12 : -8)),
                                   control1: CGPoint(x: w * 0.18, y: y - 22),
                                   control2: CGPoint(x: w * 0.36, y: y + 18))
                        p.addCurve(to: CGPoint(x: w + 10, y: y - 4),
                                   control1: CGPoint(x: w * 0.68, y: y - 20),
                                   control2: CGPoint(x: w * 0.84, y: y + 16))
                        p.addLine(to: CGPoint(x: w + 10, y: h + 10))
                        p.addLine(to: CGPoint(x: -10, y: h + 10))
                        p.closeSubpath()
                        ctx.fill(p, with: .color(b.1))
                    }

                case .duskDunes:
                    // Video 2 `Dusk Dunes`: warm peach sunset sky + cream sun + mauve/violet/navy layered hills!
                    let sky = Path(CGRect(x: 0, y: 0, width: w, height: h * 0.56))
                    ctx.fill(sky, with: .linearGradient(Gradient(colors: [Color(hex: "FCD5A8"), Color(hex: "F59E84")]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.56)))
                    ctx.fill(Path(ellipseIn: CGRect(x: w * 0.18, y: h * 0.16, width: 28, height: 28)), with: .color(Color(hex: "FFF7ED")))
                    let hills: [(CGFloat, Color)] = [
                        (0.46, Color(hex: "A8536B")),
                        (0.62, Color(hex: "5E3AE2")),
                        (0.76, Color(hex: "2A1E80")),
                        (0.88, Color(hex: "121445"))
                    ]
                    for (i, hl) in hills.enumerated() {
                        var p = Path()
                        let by = h * hl.0
                        p.move(to: CGPoint(x: -10, y: by))
                        p.addQuadCurve(to: CGPoint(x: w * 0.55, y: by - (i % 2 == 0 ? 12 : -10)), control: CGPoint(x: w * 0.25, y: by - 22))
                        p.addQuadCurve(to: CGPoint(x: w + 10, y: by + 6), control: CGPoint(x: w * 0.82, y: by + 16))
                        p.addLine(to: CGPoint(x: w + 10, y: h + 10))
                        p.addLine(to: CGPoint(x: -10, y: h + 10))
                        p.closeSubpath()
                        ctx.fill(p, with: .color(hl.1))
                    }

                case .emberSilk:
                    let glow = Path(ellipseIn: CGRect(x: w * 0.18, y: h * 0.42, width: w * 0.92, height: h * 0.88))
                    ctx.fill(glow, with: .color(accent.opacity(0.28)))

                case .ditherOrb:
                    // Video 2 `Dither Sunset/Reef/Lime/Neon/Peach/Ultraviolet`: glowing radial orb + tactile stipple!
                    let center = CGPoint(x: w * 0.52, y: h * 0.52)
                    for ring in stride(from: 6, through: 1, by: -1) {
                        let r = min(w, h) * CGFloat(ring) * 0.14
                        ctx.fill(Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
                                 with: .color(ring <= 2 ? accent.opacity(0.46) : c2.opacity(0.24)))
                    }
                    for i in 0..<240 {
                        let gx = CGFloat((i * 79 + 13) % Int(max(1, w)))
                        let gy = CGFloat((i * 43 + 29) % Int(max(1, h)))
                        ctx.fill(Path(CGRect(x: gx, y: gy, width: 1.5, height: 1.5)), with: .color(Color.white.opacity(i % 2 == 0 ? 0.15 : 0.06)))
                    }

                case .grainyDual:
                    let o1 = Path(ellipseIn: CGRect(x: -w * 0.10, y: h * 0.30, width: w * 0.72, height: h * 0.95))
                    let o2 = Path(ellipseIn: CGRect(x: w * 0.48, y: -h * 0.15, width: w * 0.70, height: h * 0.95))
                    ctx.fill(o1, with: .color(accent.opacity(0.48)))
                    ctx.fill(o2, with: .color(c2.opacity(0.50)))
                    for i in 0..<200 {
                        let gx = CGFloat((i * 67 + 11) % Int(max(1, w)))
                        let gy = CGFloat((i * 37 + 19) % Int(max(1, h)))
                        ctx.fill(Path(CGRect(x: gx, y: gy, width: 1.2, height: 1.2)), with: .color(Color.white.opacity(0.11)))
                    }

                case .wavesCurtain:
                    for idx in 0..<5 {
                        var p = Path()
                        let y = h * (0.42 + CGFloat(idx) * 0.12)
                        p.move(to: CGPoint(x: -10, y: y + 18))
                        p.addCurve(to: CGPoint(x: w + 10, y: y - 10),
                                   control1: CGPoint(x: w * 0.30, y: y - 48),
                                   control2: CGPoint(x: w * 0.66, y: y + 42))
                        p.addLine(to: CGPoint(x: w + 10, y: h + 10))
                        p.addLine(to: CGPoint(x: -10, y: h + 10))
                        p.closeSubpath()
                        ctx.fill(p, with: .color(idx % 2 == 0 ? c2.opacity(0.44) : accent.opacity(0.30)))
                    }

                case .amberWeave:
                    for row in 0...Int(h / 18) + 1 {
                        let y = CGFloat(row) * 18
                        var p = Path()
                        for col in 0...Int(w / 24) + 2 {
                            let x = CGFloat(col) * 24
                            let dy: CGFloat = col % 2 == 0 ? -5 : 5
                            if col == 0 { p.move(to: CGPoint(x: x, y: y + dy)) } else { p.addLine(to: CGPoint(x: x, y: y + dy)) }
                        }
                        ctx.stroke(p, with: .color(accent.opacity(0.28)), lineWidth: 1.2)
                    }

                case .citrusBauhaus:
                    ctx.fill(Path(ellipseIn: CGRect(x: w * 0.48, y: -h * 0.15, width: h * 1.15, height: h * 1.15)), with: .color(accent.opacity(0.42)))
                    ctx.fill(Path(CGRect(x: w * 0.08, y: h * 0.48, width: w * 0.36, height: h * 0.56)), with: .color(c2.opacity(0.65)))
                    ctx.fill(Path(ellipseIn: CGRect(x: w * 0.72, y: h * 0.54, width: 30, height: 30)), with: .color(accent.opacity(0.85)))

                // MARK: Video 2 Official Indonesian Bank Edition Painters!
                case .bcaCenderawasih:
                    // Flowing stylized Cenderawasih wing filigree arcs across center-right (BCA Paspor GPN!)
                    for i in 0..<7 {
                        var plume = Path()
                        let spread = CGFloat(i) * 11
                        plume.move(to: CGPoint(x: w * 0.24, y: h * 0.78))
                        plume.addCurve(to: CGPoint(x: w * 0.78 - spread * 0.25, y: h * 0.18 + spread * 0.75),
                                       control1: CGPoint(x: w * 0.42, y: h * 0.22 + spread * 0.4),
                                       control2: CGPoint(x: w * 0.64, y: h * 0.56 - spread * 0.2))
                        ctx.stroke(plume, with: .color(accent.opacity(0.55 - Double(i) * 0.05)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                    }
                    let seal = Path(ellipseIn: CGRect(x: w * 0.42, y: h * 0.32, width: 44, height: 44))
                    ctx.stroke(seal, with: .color(accent.opacity(0.28)), lineWidth: 1.1)

                case .bcaFloatingSquares:
                    // Translucent floating rounded glass squares (BCA Paspor Mastercard Blue/Gold/Platinum!)
                    let rects: [(CGFloat, CGFloat, CGFloat, Double)] = [
                        (0.06, 0.28, 36, 0.16), (0.20, 0.14, 44, 0.22), (0.34, 0.42, 34, 0.18),
                        (0.14, 0.64, 40, 0.20), (0.48, 0.22, 30, 0.15), (0.28, 0.72, 26, 0.14)
                    ]
                    for (rx, ry, s, op) in rects {
                        let sq = Path(roundedRect: CGRect(x: w * rx, y: h * ry, width: s, height: s), cornerRadius: 9)
                        ctx.fill(sq, with: .color(Color.white.opacity(op * 0.7)))
                        ctx.stroke(sq, with: .color(accent.opacity(op * 2.2)), lineWidth: 1.0)
                    }
                    // Sweeping decorative cursive arc on right
                    var sweep = Path()
                    sweep.move(to: CGPoint(x: w * 0.46, y: h * 0.85))
                    sweep.addCurve(to: CGPoint(x: w * 0.82, y: h * 0.24), control1: CGPoint(x: w * 0.58, y: h * 0.22), control2: CGPoint(x: w * 0.90, y: h * 0.56))
                    ctx.stroke(sweep, with: .color(accent.opacity(0.32)), lineWidth: 2.2)

                case .bcaBlackPetals:
                    // Sculpted gloss-black interlocking petal curves (BCA Black / Precious JCB!)
                    let p1 = Path(ellipseIn: CGRect(x: w * 0.22, y: -h * 0.28, width: h * 0.92, height: h * 0.92))
                    let p2 = Path(ellipseIn: CGRect(x: w * 0.34, y: h * 0.34, width: h * 0.96, height: h * 0.96))
                    ctx.fill(p1, with: .color(Color.white.opacity(0.07)))
                    ctx.stroke(p1, with: .color(Color.white.opacity(0.24)), lineWidth: 1.2)
                    ctx.fill(p2, with: .color(Color.white.opacity(0.09)))
                    ctx.stroke(p2, with: .color(accent.opacity(0.32)), lineWidth: 1.3)

                case .bcaAmexOrnate:
                    // Classic silver banknote border + central circular guilloché medallion!
                    let frame1 = Path(roundedRect: CGRect(x: 9, y: 9, width: w - 18, height: h - 18), cornerRadius: 10)
                    let frame2 = Path(roundedRect: CGRect(x: 13, y: 13, width: w - 26, height: h - 26), cornerRadius: 8)
                    ctx.stroke(frame1, with: .color(accent.opacity(0.50)), lineWidth: 1.6)
                    ctx.stroke(frame2, with: .color(accent.opacity(0.26)), style: StrokeStyle(lineWidth: 0.9, dash: [3, 2]))
                    let med = Path(ellipseIn: CGRect(x: w * 0.38, y: h * 0.24, width: h * 0.52, height: h * 0.52))
                    ctx.fill(med, with: .color(accent.opacity(0.14)))
                    ctx.stroke(med, with: .color(accent.opacity(0.46)), lineWidth: 1.3)

                case .bcaBatikCrimson:
                    for idx in -4...12 {
                        var p = Path()
                        let bx = CGFloat(idx) * 26
                        p.move(to: CGPoint(x: bx, y: -8))
                        p.addLine(to: CGPoint(x: bx + 84, y: h + 8))
                        ctx.stroke(p, with: .color(accent.opacity(0.32)), style: StrokeStyle(lineWidth: 1.4, dash: [6, 4]))
                    }

                case .bcaChromeGlobe:
                    let globe = Path(ellipseIn: CGRect(x: w * 0.34, y: h * 0.16, width: h * 0.68, height: h * 0.68))
                    ctx.fill(globe, with: .radialGradient(Gradient(colors: [Color(hex: "38BDF8"), Color(hex: "1D4ED8"), Color(hex: "0F172A")]), center: CGPoint(x: w * 0.45, y: h * 0.42), startRadius: 4, endRadius: h * 0.42))
                    ctx.stroke(globe, with: .color(Color.white.opacity(0.55)), lineWidth: 1.2)

                case .bcaRainbowArc:
                    var arc = Path()
                    arc.addArc(center: CGPoint(x: w * 0.85, y: h * 0.20), radius: h * 0.86, startAngle: .degrees(90), endAngle: .degrees(200), clockwise: false)
                    ctx.stroke(arc, with: .linearGradient(Gradient(colors: [Color(hex: "FDE047"), Color(hex: "22D3EE"), Color(hex: "3B82F6")]), startPoint: CGPoint(x: w * 0.4, y: 0), endPoint: CGPoint(x: w, y: h)), style: StrokeStyle(lineWidth: 26, lineCap: .round))

                case .bniFloralBatik:
                    // Indonesian floral batik border sweeping along bottom!
                    for i in 0..<7 {
                        let cx = w * (0.08 + CGFloat(i) * 0.15)
                        let cy = h * (0.86 + (i % 2 == 0 ? -0.04 : 0.04))
                        let petal = Path(ellipseIn: CGRect(x: cx - 18, y: cy - 16, width: 36, height: 32))
                        ctx.fill(petal, with: .color(i % 2 == 0 ? accent.opacity(0.40) : Color.white.opacity(0.18)))
                        ctx.stroke(petal, with: .color(Color.white.opacity(0.36)), lineWidth: 1.0)
                    }
                    for row in 0...Int(h / 24) {
                        for col in 0...Int(w / 24) {
                            let d = Path(ellipseIn: CGRect(x: CGFloat(col) * 24, y: CGFloat(row) * 24, width: 10, height: 10))
                            ctx.stroke(d, with: .color(Color.white.opacity(0.08)), lineWidth: 0.7)
                        }
                    }

                case .bniSplitBlock:
                    ctx.fill(Path(CGRect(x: w * 0.66, y: 0, width: w * 0.34, height: h)), with: .color(c2))
                    var div = Path(); div.move(to: CGPoint(x: w * 0.66, y: 0)); div.addLine(to: CGPoint(x: w * 0.66, y: h))
                    ctx.stroke(div, with: .color(accent.opacity(0.24)), lineWidth: 1.0)

                case .bniGarudaWeave:
                    for i in 0..<4 {
                        var curve = Path()
                        let y = h * (0.28 + CGFloat(i) * 0.18)
                        curve.move(to: CGPoint(x: -10, y: y + 14))
                        curve.addCurve(to: CGPoint(x: w + 10, y: y - 14), control1: CGPoint(x: w * 0.36, y: y - 28), control2: CGPoint(x: w * 0.68, y: y + 28))
                        ctx.stroke(curve, with: .color(accent.opacity(0.45 - Double(i) * 0.08)), lineWidth: 1.8)
                    }

                case .briMonogramDark:
                    let ring = Path(roundedRect: CGRect(x: 16, y: h * 0.38, width: 58, height: 58), cornerRadius: 14)
                    ctx.stroke(ring, with: .color(accent.opacity(0.16)), lineWidth: 4.5)
                    let inner = Path(roundedRect: CGRect(x: 28, y: h * 0.45, width: 34, height: 34), cornerRadius: 8)
                    ctx.stroke(inner, with: .color(accent.opacity(0.12)), lineWidth: 2.5)

                case .briTokopediaQr:
                    let cell: CGFloat = 14
                    for row in 1..<Int(h / cell) - 1 {
                        for col in 2..<Int(w / cell) - 2 {
                            if (row * 7 + col * 11) % 3 == 0 {
                                let sq = Path(roundedRect: CGRect(x: CGFloat(col) * cell, y: CGFloat(row) * cell, width: 9, height: 9), cornerRadius: 2.5)
                                ctx.fill(sq, with: .color((row + col) % 2 == 0 ? accent.opacity(0.42) : Color(hex: "38BDF8").opacity(0.32)))
                            }
                        }
                    }

                case .mandiriFingerprint:
                    // Video 2 `Mandiri Platinum`: dramatic silver concentric fingerprint arches on left half!
                    let cx = w * 0.28, cy = h * 0.66
                    for i in 1...14 {
                        let r = CGFloat(i) * 7.2
                        var arc = Path()
                        arc.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: .degrees(190), endAngle: .degrees(380), clockwise: false)
                        ctx.stroke(arc, with: .color(accent.opacity(0.40 - Double(i) * 0.018)), lineWidth: 1.3)
                    }

                case .mandiriSolarDots:
                    // Video 2 `Mandiri Prioritas`: matte obsidian radial solar dotted rings!
                    let cx = w * 0.52, cy = h * 0.52
                    for ring in 1...8 {
                        let r = CGFloat(ring) * 14
                        let count = ring * 8
                        for k in 0..<count {
                            let ang = CGFloat(k) / CGFloat(count) * .pi * 2
                            let pt = CGPoint(x: cx + cos(ang) * r, y: cy + sin(ang) * r)
                            ctx.fill(Path(ellipseIn: CGRect(x: pt.x - 1.2, y: pt.y - 1.2, width: 2.4, height: 2.4)), with: .color(accent.opacity(0.34)))
                        }
                    }

                case .mandiriHeritage:
                    let s: CGFloat = 22
                    for row in 0...Int(h / s) + 1 {
                        for col in 0...Int(w / s) + 1 {
                            let cx = CGFloat(col) * s + (row % 2 == 0 ? 0 : s / 2)
                            let cy = CGFloat(row) * s
                            var d = Path()
                            d.move(to: CGPoint(x: cx, y: cy - 8)); d.addLine(to: CGPoint(x: cx + 8, y: cy))
                            d.addLine(to: CGPoint(x: cx, y: cy + 8)); d.addLine(to: CGPoint(x: cx - 8, y: cy))
                            d.closeSubpath()
                            ctx.stroke(d, with: .color(accent.opacity(0.28)), lineWidth: 0.9)
                        }
                    }

                case .mandiriAero:
                    for i in 0..<4 {
                        var p = Path()
                        let y = h * (0.28 + CGFloat(i) * 0.16)
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addQuadCurve(to: CGPoint(x: w, y: y + 26), control: CGPoint(x: w * 0.54, y: y - 24))
                        ctx.stroke(p, with: .color(accent.opacity(0.36 - Double(i) * 0.06)), lineWidth: 2.4)
                    }

                case .bjbGunungan:
                    // Video 2 `BJB Classic/Gold/Silver`: Javanese Wayang Gunungan silhouette in center!
                    var gun = Path()
                    gun.move(to: CGPoint(x: w * 0.50, y: h * 0.08))
                    gun.addCurve(to: CGPoint(x: w * 0.72, y: h * 0.88), control1: CGPoint(x: w * 0.62, y: h * 0.34), control2: CGPoint(x: w * 0.74, y: h * 0.62))
                    gun.addLine(to: CGPoint(x: w * 0.28, y: h * 0.88))
                    gun.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.08), control1: CGPoint(x: w * 0.26, y: h * 0.62), control2: CGPoint(x: w * 0.38, y: h * 0.34))
                    gun.closeSubpath()
                    ctx.fill(gun, with: .color(Color.black.opacity(0.14)))
                    ctx.stroke(gun, with: .color(accent.opacity(0.55)), lineWidth: 1.4)

                case .bluWave:
                    var wave = Path()
                    wave.move(to: CGPoint(x: 0, y: h * 0.72))
                    wave.addCurve(to: CGPoint(x: w, y: h * 0.58), control1: CGPoint(x: w * 0.34, y: h * 0.44), control2: CGPoint(x: w * 0.66, y: h * 0.84))
                    wave.addLine(to: CGPoint(x: w, y: h)); wave.addLine(to: CGPoint(x: 0, y: h)); wave.closeSubpath()
                    ctx.fill(wave, with: .color(accent.opacity(0.75)))

                case .bsiCrescent:
                    let big = Path(ellipseIn: CGRect(x: w * 0.24, y: -h * 0.22, width: h * 1.15, height: h * 1.15))
                    ctx.stroke(big, with: .color(accent.opacity(0.45)), lineWidth: 3.0)
                    ctx.fill(big, with: .color(Color.white.opacity(0.06)))

                case .cimbDiamonds:
                    let pts: [(CGFloat, CGFloat, CGFloat)] = [(0.52, 0.32, 34), (0.70, 0.46, 38), (0.62, 0.68, 30), (0.84, 0.30, 26)]
                    for (px, py, s) in pts {
                        var d = Path()
                        let cx = w * px, cy = h * py
                        d.move(to: CGPoint(x: cx, y: cy - s)); d.addLine(to: CGPoint(x: cx + s, y: cy))
                        d.addLine(to: CGPoint(x: cx, y: cy + s)); d.addLine(to: CGPoint(x: cx - s, y: cy)); d.closeSubpath()
                        ctx.fill(d, with: .color(accent.opacity(0.24)))
                    }

                case .danamonWave:
                    for i in 0..<4 {
                        var p = Path()
                        let y = h * (0.34 + CGFloat(i) * 0.14)
                        p.move(to: CGPoint(x: -10, y: y + 18))
                        p.addCurve(to: CGPoint(x: w + 10, y: y - 10), control1: CGPoint(x: w * 0.38, y: y - 36), control2: CGPoint(x: w * 0.68, y: y + 32))
                        ctx.stroke(p, with: .color(accent.opacity(0.55 - Double(i) * 0.10)), lineWidth: 2.2)
                    }

                case .gopayCircuit:
                    // Video 2 `GoPay` teal neon circuit trace lines!
                    for i in 0..<3 {
                        var trace = Path()
                        let y0 = h * (0.42 + CGFloat(i) * 0.18)
                        trace.move(to: CGPoint(x: w * 0.36, y: y0))
                        trace.addLine(to: CGPoint(x: w * (0.58 + CGFloat(i) * 0.06), y: y0))
                        trace.addLine(to: CGPoint(x: w * (0.64 + CGFloat(i) * 0.06), y: y0 - 14))
                        trace.addLine(to: CGPoint(x: w, y: y0 - 14))
                        ctx.stroke(trace, with: .color(accent.opacity(0.65)), style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round))
                        ctx.fill(Path(ellipseIn: CGRect(x: w * 0.36 - 3, y: y0 - 3, width: 6, height: 6)), with: .color(accent))
                    }

                case .hsbcFacetedLion:
                    // Video 2 `HSBC`: crisp faceted low-poly triangular crystal mesh!
                    let cols = 6, rows = 4
                    let cw = w / CGFloat(cols), ch = h / CGFloat(rows)
                    for r in 0..<rows {
                        for c in 0..<cols {
                            let x0 = CGFloat(c) * cw, y0 = CGFloat(r) * ch
                            var t1 = Path()
                            t1.move(to: CGPoint(x: x0, y: y0)); t1.addLine(to: CGPoint(x: x0 + cw, y: y0)); t1.addLine(to: CGPoint(x: x0 + cw * 0.5, y: y0 + ch)); t1.closeSubpath()
                            ctx.fill(t1, with: .color((r + c) % 2 == 0 ? Color.white.opacity(0.08) : accent.opacity(0.14)))
                            ctx.stroke(t1, with: .color(accent.opacity(0.22)), lineWidth: 0.6)
                        }
                    }

                case .kromGiantK:
                    var diag = Path()
                    diag.move(to: CGPoint(x: w * 0.52, y: 0)); diag.addLine(to: CGPoint(x: w * 0.96, y: 0))
                    diag.addLine(to: CGPoint(x: w * 0.64, y: h)); diag.addLine(to: CGPoint(x: w * 0.24, y: h)); diag.closeSubpath()
                    ctx.fill(diag, with: .color(accent.opacity(0.24)))

                case .maybankRibbon:
                    var rib = Path()
                    rib.move(to: CGPoint(x: -10, y: h * 0.72))
                    rib.addCurve(to: CGPoint(x: w + 10, y: h * 0.28), control1: CGPoint(x: w * 0.36, y: h * 0.14), control2: CGPoint(x: w * 0.66, y: h * 0.88))
                    ctx.stroke(rib, with: .color(accent.opacity(0.45)), lineWidth: 16)
                    ctx.stroke(rib, with: .color(Color.white.opacity(0.32)), lineWidth: 2.0)

                case .megaGiantM:
                    // Sculptural golden sweeping M-ribbon!
                    var m = Path()
                    m.move(to: CGPoint(x: w * 0.12, y: h * 0.90))
                    m.addLine(to: CGPoint(x: w * 0.28, y: h * 0.18))
                    m.addLine(to: CGPoint(x: w * 0.50, y: h * 0.68))
                    m.addLine(to: CGPoint(x: w * 0.72, y: h * 0.18))
                    m.addLine(to: CGPoint(x: w * 0.88, y: h * 0.90))
                    ctx.stroke(m, with: .color(accent.opacity(0.45)), style: StrokeStyle(lineWidth: 16, lineCap: .round, lineJoin: .round))

                case .ocbcSunWheel:
                    let cx = w * 0.82, cy = h * 0.50
                    for r in [24.0, 42.0, 62.0] {
                        ctx.stroke(Path(ellipseIn: CGRect(x: cx - CGFloat(r), y: cy - CGFloat(r), width: CGFloat(r * 2), height: CGFloat(r * 2))), with: .color(accent.opacity(0.34)), lineWidth: 1.5)
                    }
                    for a in 0..<8 {
                        let rad = CGFloat(a) * .pi / 4
                        var ray = Path(); ray.move(to: CGPoint(x: cx, y: cy)); ray.addLine(to: CGPoint(x: cx + cos(rad) * 76, y: cy + sin(rad) * 76))
                        ctx.stroke(ray, with: .color(accent.opacity(0.28)), lineWidth: 1.2)
                    }

                case .ovoConcentric:
                    let cx = w * 0.78, cy = h * 0.74
                    for (r, op) in [(54.0, 0.26), (36.0, 0.36), (18.0, 0.50)] {
                        ctx.fill(Path(ellipseIn: CGRect(x: cx - CGFloat(r), y: cy - CGFloat(r), width: CGFloat(r * 2), height: CGFloat(r * 2))), with: .color(accent.opacity(op)))
                    }

                case .paninDotMatrix:
                    let step: CGFloat = 10
                    for row in 2..<Int(h / step) - 2 {
                        for col in 1..<Int(w / step) - 1 {
                            let wave = sin(Double(col) * 0.45 + Double(row) * 0.3)
                            if wave > 0.1 {
                                let r = CGFloat(1.0 + wave * 1.8)
                                ctx.fill(Path(ellipseIn: CGRect(x: CGFloat(col) * step - r, y: CGFloat(row) * step - r, width: r * 2, height: r * 2)), with: .color(accent.opacity(0.45)))
                            }
                        }
                    }

                case .permataSignature:
                    for i in 0..<5 {
                        var loop = Path()
                        let off = CGFloat(i) * 5
                        loop.addEllipse(in: CGRect(x: w * 0.18 + off, y: h * 0.24 + off * 0.5, width: w * 0.56, height: h * 0.52))
                        ctx.stroke(loop, with: .color(accent.opacity(0.42 - Double(i) * 0.06)), lineWidth: 1.8)
                    }

                case .uobZenithWave:
                    for row in 0..<7 {
                        var p = Path()
                        let y = CGFloat(row) * (h / 6)
                        p.move(to: CGPoint(x: -10, y: y))
                        for seg in 0..<6 {
                            let sx = CGFloat(seg) * (w / 5)
                            p.addQuadCurve(to: CGPoint(x: sx + w / 5, y: y), control: CGPoint(x: sx + w / 10, y: y + (row % 2 == 0 ? -12 : 12)))
                        }
                        ctx.stroke(p, with: .color(accent.opacity(0.32)), lineWidth: 2.0)
                    }

                case .bankOfficial:
                    for i in 0..<4 {
                        var wave = Path()
                        let yOff = h * (0.22 + CGFloat(i) * 0.18)
                        wave.move(to: CGPoint(x: -20, y: yOff + 20))
                        wave.addCurve(to: CGPoint(x: w + 20, y: yOff - 16), control1: CGPoint(x: w * 0.35, y: yOff - 24), control2: CGPoint(x: w * 0.68, y: yOff + 30))
                        ctx.stroke(wave, with: .color(accent.opacity(i == 1 ? 0.34 : 0.14)), lineWidth: i == 1 ? 2.0 : 1.0)
                    }
                }
            }

            // Smart readability scrim: dark scrim on dark cards, subtle vignette on light studio cards
            if !item.isLightCanvas {
                LinearGradient(
                    colors: [Color.black.opacity(0.24), Color.clear, Color.black.opacity(0.30)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
    }
}
