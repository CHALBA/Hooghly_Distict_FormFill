#Requires AutoHotkey v2.0
#SingleInstance Force

global isBusy := false

; ==============================================================================
; Home: IHB বাদে (MASON / ENGINEER / CONTRACTOR / RETAILER / DEALER)
; NAME -> PH NO. -> ADDRESS -> BLOCK -> (STATUS স্কিপ) -> DEALER NAME -> RETAILER NAME
; ==============================================================================
Home::
{
    global isBusy
    if (isBusy)
        return

    rawText := A_Clipboard
    if (Trim(rawText) = "") {
        MsgBox "ক্লিপবোর্ডে কোনো ডেটা নেই! আগে WhatsApp থেকে মেসেজটি কপি করুন।"
        return
    }

    if IsPureIHB_Hooghly(rawText) {
        MsgBox "এটি IHB মেসেজ। IHB ফর্মের জন্য Numpad 8 চাপুন।"
        return
    }

    isBusy := true

    ; ১. NAME
    val_Name := ExtractField(rawText, [
        "Mason Name", "MasonName",
        "Engineer Name", "EngineerName", "Eng Name", "EngName",
        "Contractor Name", "ContractorName",
        "Retailer Name", "RetailerName",
        "Dealer Name", "DealerName",
        "Name"
    ])
    PasteAndNext(val_Name)

    ; ২. PH NO.
    val_Ph := ExtractPhoneNumber(rawText)
    PasteAndNext(val_Ph)

    ; ৩. ADDRESS (Location / Address)
    val_Addr := ExtractField(rawText, [
        "Location", "Site Location", "SiteLocation", "Address"
    ])
    PasteAndNext(val_Addr)

    ; ৪. BLOCK
    val_Block := ExtractField(rawText, [
        "Block", "IHB Block", "IHBBlock"
    ])
    PasteAndNext(val_Block)

    ; ৫. STATUS ফাঁকা রেখে পরের ঘরে যাওয়া + ৬ থেকে ১২ নম্বর ঘর স্কিপ করে ১৩ নম্বর (DEALER NAME)-এ যাওয়া
    Send "{Tab 8}"
    Sleep 25

    ; ১৩. DEALER NAME
    val_Dealer := ExtractField(rawText, [
        "Associate Dealer Name", "AssociateDealerName",
        "Associate Dealer", "AssociateDealer",
        "Dealer Name", "DealerName"
    ])
    PasteAndNext(val_Dealer)

    ; ১৪. RETAILER NAME
    val_Retailer := ExtractField(rawText, [
        "Associate Retailer Name", "AssociateRetailerName",
        "Associate Retailer", "AssociateRetailer",
        "Retailer Name", "RetailerName"
    ])
    if (val_Retailer != "") {
        A_Clipboard := val_Retailer
        ClipWait 0.2
        Send "^v"
        Sleep 25
    }

    A_Clipboard := ""
    Sleep 25
    PlayDoneSound()
    isBusy := false
}

; ==============================================================================
; Numpad 8: Hooghly IHB ফুল SMS প্রসেস করে Google Form পূরণ করবে
; ==============================================================================
Numpad8::
{
    global isBusy
    if (isBusy)
        return

    rawText := A_Clipboard
    if (Trim(rawText) = "") {
        MsgBox "ক্লিপবোর্ডে কোনো ডেটা নেই! আগে WhatsApp থেকে মেসেজটি কপি করুন।"
        return
    }

    isBusy := true

    ; ১. NAME
    PasteAndNext(ExtractField(rawText, ["IHB Name", "IHBName", "Consumer Name", "ConsumerName", "Name"]))

    ; ২. PH NO.
    val_IHBPh := ExtractField(rawText, ["IHB No", "IHBNo", "IHB Contact No", "IHBContactNo", "Contact No", "ContactNo", "Ph No", "PhNo"])
    if (val_IHBPh = "")
        val_IHBPh := ExtractPhoneNumber(rawText)
    PasteAndNext(val_IHBPh)

    ; ৩. ADDRESS
    PasteAndNext(ExtractField(rawText, ["Site Location", "SiteLocation", "IHB Location", "IHBLocation", "Location", "Address"]))

    ; ৪. BLOCK
    PasteAndNext(ExtractField(rawText, ["Block", "IHB Block", "IHBBlock"]))

    ; ৫. STATUS
    PasteAndNext(ExtractField(rawText, ["Site Status", "SiteStatus", "Construction Status", "ConstructionStatus", "Contruction Status", "ContructionStatus", "Status"]))

    ; ৬. IHB MSON NAME / ENGINEER NAME
    val_Mason := ExtractField(rawText, ["Associate Mason Name", "AssociateMasonName", "Mason Name", "MasonName"])
    val_Eng := ExtractField(rawText, ["Associate Eng Name", "AssociateEngName", "Engineer Name", "EngineerName", "Eng Name", "EngName"])
    val_MasonEngName := (val_Mason != "") ? val_Mason : val_Eng
    PasteAndNext(val_MasonEngName)

    ; ৭. IHB MASON OR ENGINEER PHN NO.
    val_MasonPh := ExtractMasonOrEngPhone(rawText)
    PasteAndNext(val_MasonPh)

    ; ৮. EXISTING BRAND
    PasteAndNext(ExtractField(rawText, ["Existing Brand", "ExistingBrand", "Current Brand", "CurrentBrand", "Brand Used", "BrandUsed"]))

    ; ৯. CONVERT STATUS
    PasteAndNext(ExtractField(rawText, ["Site Convert (Yes/No)", "Site Convert", "SiteConvert", "Convert Status", "ConvertStatus"]))

    ; ১০. ELEGANT CONSUMED (শুধু প্রকৃত কনজাম্পশন মান থাকলে বসাবে)
    val_Consumed := ExtractField(rawText, ["ELEGANT TMT Consumed", "ELEGANT TMTConsumed", "ELEGANTTMT Consumed", "ELEGANT Consumed", "ELEGANTConsumed", "Steel Lifting in MT", "SteelLiftinginMT", "TMT Consumed", "TMTConsumed"])
    if IsLabelOnly(val_Consumed)
        val_Consumed := ""
    PasteAndNext(val_Consumed)

    ; ১১. CONSUMED MONTH (Date বা Month-এ প্রকৃত মান থাকলে তবেই বসাবে)
    val_DateMonth := ExtractField(rawText, ["Consumed Date", "ConsumedDate", "Consumed Month", "ConsumedMonth", "Month"])
    if IsLabelOnly(val_DateMonth)
        val_DateMonth := ""
    PasteAndNext(val_DateMonth)

    ; ১২. COSUMED FROM
    val_From := ExtractField(rawText, ["Lifting From", "LiftingFrom", "Consumed From", "ConsumedFrom", "Cosumed From", "CosumedFrom"])
    if IsLabelOnly(val_From)
        val_From := ""
    PasteAndNext(val_From)

    ; ১৩. DEALER NAME
    PasteAndNext(ExtractField(rawText, ["Associate Dealer Name", "AssociateDealerName", "Associate Dealer", "AssociateDealer", "Dealer Name", "DealerName"]))

    ; ১৪. RETAILER NAME
    PasteAndNext(ExtractField(rawText, ["Associate Retailer Name", "AssociateRetailerName", "Associate Retailer", "AssociateRetailer", "Retailer Name", "RetailerName"]))

    ; ১৫. REMARKS
    val_Remarks := ExtractField(rawText, ["Remarks"])
    if (val_Remarks != "") {
        A_Clipboard := val_Remarks
        ClipWait 0.2
        Send "^v"
        Sleep 25
    }

    A_Clipboard := ""
    Sleep 25
    PlayDoneSound()
    isBusy := false
}

; ==============================================================================
; F9: ফুল রিসেট — ক্লিপবোর্ড ও ডেটা রিসেট করে ডিপ সাউন্ড দেবে এবং পেজ রিলোড করবে
; ==============================================================================
F9::
{
    global isBusy
    isBusy := false
    A_Clipboard := ""
    PlayResetSound()
    Sleep 150
    Send "^r"
}

; ==============================================================================
; হেল্পার ফাংশনসমূহ
; ==============================================================================
IsLabelOnly(str) {
    s := Trim(RegExReplace(str, "[\*:\-–—]+", ""))
    if (s = "")
        return true
    ; যদি কোনো সংখ্যা বা মাসের নাম না থাকে এবং শুধু লেবেলের মতো শব্দ হয়
    if !RegExMatch(s, "i)(\d|jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec|january|february|march|april|june|july|august|september|october|november|december)") {
        if RegExMatch(s, "i)^(consumed\s*(date|month|from)|lifting\s*from|elegant\s*tmt\s*consumed|tmt\s*required|existing\s*brand|site\s*convert|remarks)$")
            return true
    }
    return false
}

ExtractMasonOrEngPhone(text) {
    lines := StrSplit(text, "`n", "`r")
    for idx, line in lines {
        cleanLine := RegExReplace(line, "[\x00-\x1F\x7F]", " ")
        cleanLine := RegExReplace(cleanLine, "[ \t]+", " ")
        cleanLine := Trim(cleanLine)
        if (cleanLine = "")
            continue

        if RegExMatch(cleanLine, "i)(Mason|Eng|Engineer).*(No|Mob|Mobile|Contact|Ph)", &hMatch) {
            if RegExMatch(cleanLine, "(?<!\d)(\+?\d[\d\s\-]{6,14}\d)(?!\d)", &pMatch) {
                numOnly := RegExReplace(pMatch[1], "[^\d+]", "")
                digitsOnly := RegExReplace(numOnly, "\D", "")
                if (StrLen(digitsOnly) >= 7 && StrLen(digitsOnly) <= 15)
                    return numOnly
            }
        }
    }
    return ""
}

ExtractPhoneNumber(text) {
    lines := StrSplit(text, "`n", "`r")
    for idx, line in lines {
        cleanLine := RegExReplace(line, "[\x00-\x1F\x7F]", " ")
        cleanLine := Trim(cleanLine)
        if (cleanLine = "")
            continue

        if RegExMatch(cleanLine, "(?<!\d)(\+?\d[\d\s\-]{6,14}\d)(?!\d)", &m) {
            numOnly := RegExReplace(m[1], "[^\d+]", "")
            digitsOnly := RegExReplace(numOnly, "\D", "")
            if (StrLen(digitsOnly) >= 7 && StrLen(digitsOnly) <= 15)
                return numOnly
        }
    }
    return ""
}

PlayDoneSound() {
    try SoundBeep 880, 180
    try SoundPlay "*64"
}

PlayResetSound() {
    try SoundBeep 180, 260
    try SoundPlay "*16"
}

IsPureIHB_Hooghly(text) {
    hasIHB := (ExtractField(text, ["IHB Name", "IHBName", "Consumer Name", "ConsumerName", "IHB No", "IHBNo", "IHB Contact No", "IHBContactNo"]) != "")
    hasNonIHB := (ExtractField(text, ["Mason Name", "MasonName", "Engineer Name", "EngineerName", "Eng Name", "EngName", "Contractor Name", "ContractorName", "Retailer Name", "RetailerName", "Dealer Name", "DealerName", "Dealer No", "DealerNo", "Retailer No", "RetailerNo"]) != "")
    return (hasIHB && !hasNonIHB)
}

PasteAndNext(textVal) {
    if (textVal != "") {
        A_Clipboard := textVal
        ClipWait 0.2
        Send "^v"
        Sleep 25
    }
    Send "{Tab}"
    Sleep 25
}

NormalizeLoose(str) {
    s := RegExReplace(str, "\s*\([^)]*\)", "")
    s := RegExReplace(s, "[^A-Za-z0-9]", "")
    return StrLower(s)
}

ExtractField(text, keys) {
    allKeys := [
        "IHB Name", "IHBName", "Consumer Name", "ConsumerName", "Name",
        "IHB No", "IHBNo", "IHB Contact No", "IHBContactNo", "Contact No", "ContactNo", "Ph No", "PhNo",
        "Site Location", "SiteLocation", "IHB Location", "IHBLocation", "Location", "Address",
        "Block", "IHB Block", "IHBBlock",
        "Area", "Construction Area", "ConstructionArea",
        "Mason Status", "MasonStatus", "Dealer Status", "DealerStatus", "Retailer Status", "RetailerStatus",
        "Site Status", "SiteStatus", "Construction Status", "ConstructionStatus", "Contruction Status", "ContructionStatus", "Status",
        "Associate Mason Name", "AssociateMasonName", "Mason Name", "MasonName",
        "Associate Mason No", "AssociateMasonNo", "Mason Contact No", "MasonContactNo", "Mason No", "MasonNo",
        "Associate Eng Name", "AssociateEngName", "Engineer Name", "EngineerName", "Eng Name", "EngName",
        "Associate Eng No", "AssociateEngNo", "Engineer Contact No", "EngineerContactNo", "Eng No", "EngNo",
        "Existing Brand", "ExistingBrand", "Current Brand", "CurrentBrand", "Brand Used", "BrandUsed", "Brand Preference", "BrandPreference",
        "TMT Required at site", "TMTRequiredatsite", "Total Steel Requirment in MT", "Total Steel Requirement in MT", "Total Steel Requirment", "Total Steel Requirement",
        "Site Convert (Yes/No)", "Site Convert", "SiteConvert", "Convert Status", "ConvertStatus",
        "ELEGANT TMT Consumed", "ELEGANT TMTConsumed", "ELEGANTTMT Consumed", "ELEGANT Consumed", "ELEGANTConsumed", "Steel Lifting in MT", "SteelLiftinginMT", "TMT Consumed", "TMTConsumed",
        "Consumed Month", "ConsumedMonth", "Consumed Date", "ConsumedDate",
        "Lifting From", "LiftingFrom", "Consumed From", "ConsumedFrom", "Cosumed From", "CosumedFrom",
        "Associate Dealer Name", "AssociateDealerName", "Associate Dealer", "AssociateDealer", "Dealer Name", "DealerName",
        "Associate Retailer Name", "AssociateRetailerName", "Associate Retailer", "AssociateRetailer", "Retailer Name", "RetailerName",
        "Remarks"
    ]

    lines := StrSplit(text, "`n", "`r")
    for idx, line in lines {
        cleanLine := RegExReplace(line, "[\x00-\x1F\x7F]", " ")
        cleanLine := RegExReplace(cleanLine, "[ \t]+", " ")
        cleanLine := Trim(cleanLine)
        if (cleanLine = "")
            continue

        for kIdx, key in keys {
            escKey := EscapeRegex(key)
            pattern := "i)^[\s\*\-•]*" . escKey . "(?:\s*\([^)]*\))?[\*\s:\-–—]*(.+)$"
            if RegExMatch(cleanLine, pattern, &match) {
                val := Trim(match[1])
                val := RegExReplace(val, "^[\*:\-–—\s]+", "")

                for oIdx, otherKey in allKeys {
                    if (NormalizeLoose(otherKey) = NormalizeLoose(key))
                        continue
                    escOther := EscapeRegex(otherKey)
                    if RegExMatch(val, "i)[\s\*:\-–—]*" . escOther . ".*$", &cutMatch) {
                        pos := cutMatch.Pos
                        if (pos > 1)
                            val := SubStr(val, 1, pos - 1)
                    }
                }

                val := RegExReplace(val, "[\*:\-–—\s]+$", "")
                val := Trim(val)
                if (val = "" || val = "-" || val = "–" || val = "—")
                    return ""
                return val
            }
        }
    }
    return ""
}

EscapeRegex(str) {
    return RegExReplace(str, "([\\\.\+\*\?\[\^\]\$\(\)\{\}\=\!\<\>\|\:\-])", "\$1")
}