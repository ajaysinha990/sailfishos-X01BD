#!/usr/bin/env python3
# Copyright (c) 2026 Ajay Sinha
# SPDX-License-Identifier: MIT
import os, struct, subprocess, zipfile

PKG = "org.waydroid.overlay.fixedvolume"
OUT_UNSIGNED = "/home/predator990/.gemini/antigravity/brain/9e8c05c0-34f0-4df0-a687-dc7cdafbd59e/scratch/WaydroidFixedVolume_unsigned.apk"
OUT_SIGNED = "/home/predator990/.gemini/antigravity/brain/9e8c05c0-34f0-4df0-a687-dc7cdafbd59e/scratch/WaydroidFixedVolume.apk"
KEYSTORE = "/home/predator990/.gemini/antigravity/brain/9e8c05c0-34f0-4df0-a687-dc7cdafbd59e/scratch/rro_test.jks"

def make_utf16_str_pool(strings):
    offsets = []
    blob = bytearray()
    for s in strings:
        offsets.append(len(blob))
        u16 = s.encode("utf-16le")
        blob += struct.pack("<H", len(s)) + u16 + b"\x00\x00"
    while len(blob) % 4:
        blob += b"\x00"
    hsz = 28
    strings_start = hsz + 4 * len(strings)
    chunk_size = strings_start + len(blob)
    hdr = struct.pack("<HHIIIIIII", 0x0001, hsz, chunk_size, len(strings), 0, 0, strings_start, 0, 0)[:28]
    # Exact 28B header: type(H), hsz(H), size(I), strCnt(I), styleCnt(I), flags(I), strStart(I), styleStart(I)
    hdr = struct.pack("<HHIIIIII", 0x0001, hsz, chunk_size, len(strings), 0, 0, strings_start, 0)
    return hdr + struct.pack(f"<{len(strings)}I", *offsets) + bytes(blob)

def make_utf8_str_pool(strings):
    offsets = []
    blob = bytearray()
    for s in strings:
        offsets.append(len(blob))
        u8 = s.encode("utf-8")
        # assuming lengths < 128
        blob += bytes([len(s), len(u8)]) + u8 + b"\x00"
    while len(blob) % 4:
        blob += b"\x00"
    hsz = 28
    strings_start = hsz + 4 * len(strings) if strings else 0
    chunk_size = hsz + 4 * len(strings) + len(blob)
    hdr = struct.pack("<HHIIIIII", 0x0001, hsz, chunk_size, len(strings), 0, 0x0100, strings_start, 0)
    if strings:
        return hdr + struct.pack(f"<{len(strings)}I", *offsets) + bytes(blob)
    return hdr

def make_manifest():
    # First 10 strings match RES_XML_RESOURCE_MAP_TYPE order
    strings = [
        "priority",                  # 0: 0x0101001c
        "targetPackage",             # 1: 0x01010021
        "minSdkVersion",             # 2: 0x0101020c
        "versionCode",               # 3: 0x0101021b
        "versionName",               # 4: 0x0101021c
        "targetSdkVersion",          # 5: 0x01010270
        "extractNativeLibs",         # 6: 0x010104ea
        "isStatic",                  # 7: 0x0101055a
        "compileSdkVersion",         # 8: 0x01010572
        "compileSdkVersionCodename", # 9: 0x01010573
        "1.0",                       # 10
        "11",                        # 11
        "android",                   # 12
        "application",               # 13
        PKG,                         # 14
        "http://schemas.android.com/apk/res/android", # 15
        "manifest",                  # 16
        "overlay",                   # 17
        "package",                   # 18
        "platformBuildVersionCode",  # 19
        "platformBuildVersionName",  # 20
        "uses-sdk",                  # 21
    ]
    res_ids = [
        0x0101001c, 0x01010021, 0x0101020c, 0x0101021b, 0x0101021c,
        0x01010270, 0x010104ea, 0x0101055a, 0x01010572, 0x01010573,
    ]
    str_pool = make_utf16_str_pool(strings)
    res_map = struct.pack(f"<HHI{len(res_ids)}I", 0x0180, 8, 8 + 4 * len(res_ids), *res_ids)

    NO_STR = 0xFFFFFFFF
    NS = 15  # http://schemas.android.com/apk/res/android

    def ns_start():
        return struct.pack("<HHIIIIII", 0x0100, 0x10, 24, 1, NO_STR, 12, NS) # prefix="android", uri=NS
    # Wait: node header is type(H), hsz(H)=0x10, size(I)=24, lineNumber(I), comment(I)=NO_STR, then ext: prefix(I), uri(I)
    def xml_ns(ctype, prefix, uri):
        return struct.pack("<HHIIII", ctype, 0x10, 24, 1, NO_STR, prefix) + struct.pack("<I", uri)

    def attr(ns, name, raw_val, vtype, vdata):
        return struct.pack("<IIIHBBI", ns, name, raw_val, 8, 0, vtype, vdata)

    def start_elem(name_idx, attrs):
        sz = 36 + 20 * len(attrs)
        # type(H), hsz(H)=0x10, size(I), line(I), comment(I), ns(I), name(I), attrStart(H)=20, attrSize(H)=20, attrCount(H), idIndex(H), classIndex(H), styleIndex(H)
        hdr = struct.pack("<HHIIIIIHHHHHH", 0x0102, 0x10, sz, 1, NO_STR, NO_STR, name_idx, 20, 20, len(attrs), 0, 0, 0)
        return hdr + b"".join(attrs)

    def end_elem(name_idx):
        return struct.pack("<HHIIIII", 0x0103, 0x10, 24, 1, NO_STR, NO_STR, name_idx)

    TYPE_STR = 0x03
    TYPE_INT = 0x10
    TYPE_BOOL = 0x12

    manifest_attrs = [
        attr(NS, 3, NO_STR, TYPE_INT, 1),          # versionCode=1
        attr(NS, 4, 10, TYPE_STR, 10),             # versionName="1.0"
        attr(NS, 8, NO_STR, TYPE_INT, 30),         # compileSdkVersion=30
        attr(NS, 9, 11, TYPE_STR, 11),             # compileSdkVersionCodename="11"
        attr(NO_STR, 18, 14, TYPE_STR, 14),        # package=PKG
        attr(NO_STR, 19, NO_STR, TYPE_INT, 30),    # platformBuildVersionCode=30
        attr(NO_STR, 20, 11, TYPE_STR, 11),        # platformBuildVersionName="11"
    ]
    # Note: AAPT sorts attributes by resource ID / name; matching GmsConfigOverlayCommon order:
    manifest_attrs = [
        attr(NS, 3, NO_STR, TYPE_INT, 1),
        attr(NS, 4, 10, TYPE_STR, 10),
        attr(NS, 8, NO_STR, TYPE_INT, 30),
        attr(NS, 9, 11, TYPE_STR, 11),
        attr(NO_STR, 18, 14, TYPE_STR, 14),
        attr(NO_STR, 19, NO_STR, TYPE_INT, 30),
        attr(NO_STR, 20, 11, TYPE_STR, 11),
    ]
    overlay_attrs = [
        attr(NS, 0, NO_STR, TYPE_INT, 100),        # priority=100
        attr(NS, 1, 12, TYPE_STR, 12),             # targetPackage="android"
        attr(NS, 7, NO_STR, TYPE_BOOL, 0xFFFFFFFF),# isStatic=true
    ]
    uses_sdk_attrs = [
        attr(NS, 2, NO_STR, TYPE_INT, 30),         # minSdkVersion=30
        attr(NS, 5, NO_STR, TYPE_INT, 30),         # targetSdkVersion=30
    ]
    app_attrs = [
        attr(NS, 6, NO_STR, TYPE_BOOL, 0),         # extractNativeLibs=false
    ]

    body = (
        str_pool
        + res_map
        + xml_ns(0x0100, 12, NS)
        + start_elem(16, manifest_attrs)
        + start_elem(17, overlay_attrs) + end_elem(17)
        + start_elem(21, uses_sdk_attrs) + end_elem(21)
        + start_elem(13, app_attrs) + end_elem(13)
        + end_elem(16)
        + xml_ns(0x0101, 12, NS)
    )
    return struct.pack("<HHI", 0x0003, 8, 8 + len(body)) + body

def make_arsc():
    global_pool = make_utf8_str_pool([])
    type_pool = make_utf8_str_pool(["bool"])
    key_pool = make_utf8_str_pool(["config_useFixedVolume"])

    # RES_TABLE_TYPE_SPEC_TYPE (0x0202)
    spec = struct.pack("<HHIBBHI", 0x0202, 16, 20, 1, 0, 0, 1) + struct.pack("<I", 0)

    # RES_TABLE_TYPE_TYPE (0x0201), headerSize=84 (20 + 64 ResTable_config), id=1, entryCount=1
    config = struct.pack("<I", 64) + b"\x00" * 60
    ent_offsets = struct.pack("<I", 0)
    entry = struct.pack("<HHI", 8, 0, 0) + struct.pack("<HBBI", 8, 0, 0x12, 0xFFFFFFFF)
    ttype_hsz = 20 + 64
    entries_start = ttype_hsz + len(ent_offsets)
    ttype_sz = entries_start + len(entry)
    ttype = struct.pack("<HHIBBHII", 0x0201, ttype_hsz, ttype_sz, 1, 0, 0, 1, entries_start) + config + ent_offsets + entry

    pkg_hsz = 288
    pkg_name = PKG.encode("utf-16le").ljust(256, b"\x00")[:256]
    type_strings_off = pkg_hsz
    key_strings_off = type_strings_off + len(type_pool)
    pkg_body = type_pool + key_pool + spec + ttype
    pkg_sz = pkg_hsz + len(pkg_body)
    pkg_hdr = struct.pack("<HHII", 0x0200, pkg_hsz, pkg_sz, 0x7f) + pkg_name + struct.pack("<IIIII", type_strings_off, 0, key_strings_off, 0, 0)
    pkg_chunk = pkg_hdr + pkg_body

    table_sz = 12 + len(global_pool) + len(pkg_chunk)
    return struct.pack("<HHII", 0x0002, 12, table_sz, 1) + global_pool + pkg_chunk

def zipalign_4(in_apk, out_apk):
    # Standard zipalign-4: shifts local header offsets + pads 'extra' ONLY for STORED entries (resources.arsc)
    # without altering any file payloads or META-INF signatures.
    data = open(in_apk, "rb").read()
    eocd_pos = data.rfind(b"PK\x05\x06")
    cd_cnt = struct.unpack_from("<H", data, eocd_pos + 10)[0]
    cd_sz, cd_off = struct.unpack_from("<II", data, eocd_pos + 12)

    # Parse Central Directory entries
    cd_entries = []
    p = cd_off
    for _ in range(cd_cnt):
        assert data[p:p+4] == b"PK\x01\x02"
        fn_len, ex_len, cm_len = struct.unpack_from("<HHH", data, p + 28)
        lh_off = struct.unpack_from("<I", data, p + 42)[0]
        rec_end = p + 46 + fn_len + ex_len + cm_len
        cd_entries.append((lh_off, bytearray(data[p:rec_end])))
        p = rec_end

    # Sort by local header offset and rebuild entries stream
    out_entries = bytearray()
    new_cd = bytearray()
    cd_sorted = sorted(enumerate(cd_entries), key=lambda x: x[1][0])
    new_lh_offs = {}
    for idx, (lh_off, cd_rec) in cd_sorted:
        assert data[lh_off:lh_off+4] == b"PK\x03\x04"
        comp_method = struct.unpack_from("<H", data, lh_off + 8)[0]
        comp_sz = struct.unpack_from("<I", data, lh_off + 18)[0]
        fn_len, ex_len = struct.unpack_from("<HH", data, lh_off + 26)
        # Note: if data descriptor flag (bit 3) is set, comp_sz comes from CD!
        flags = struct.unpack_from("<H", data, lh_off + 6)[0]
        if flags & 0x08:
            comp_sz = struct.unpack_from("<I", cd_rec, 20)[0]
        fname = data[lh_off+30 : lh_off+30+fn_len]
        old_ex = data[lh_off+30+fn_len : lh_off+30+fn_len+ex_len]
        hdr_start = len(out_entries)
        new_lh_offs[idx] = hdr_start
        pad = 0
        if comp_method == 0: # ZIP_STORED -> 4-byte align data offset
            cur_data_off = hdr_start + 30 + fn_len + ex_len
            pad = (4 - (cur_data_off % 4)) % 4
        new_ex = old_ex + (b"\x00" * pad)
        lh = bytearray(data[lh_off : lh_off+30])
        struct.pack_into("<H", lh, 28, len(new_ex))
        payload_start = lh_off + 30 + fn_len + ex_len
        payload_end = payload_start + comp_sz
        if flags & 0x08 and data[payload_end:payload_end+4] == b"PK\x07\x08":
            payload_end += 16
        elif flags & 0x08:
            payload_end += 12
        out_entries += lh + fname + new_ex + data[payload_start:payload_end]

    for idx, (_, cd_rec) in enumerate(cd_entries):
        struct.pack_into("<I", cd_rec, 42, new_lh_offs[idx])
        new_cd += cd_rec

    new_eocd = bytearray(data[eocd_pos:])
    struct.pack_into("<II", new_eocd, 12, len(new_cd), len(out_entries))
    with open(out_apk, "wb") as f:
        f.write(out_entries + new_cd + new_eocd)

man = make_manifest()
arsc = make_arsc()
with zipfile.ZipFile(OUT_UNSIGNED, "w") as z:
    zi2 = zipfile.ZipInfo("resources.arsc", date_time=(2009, 1, 1, 0, 0, 0))
    zi2.compress_type = zipfile.ZIP_STORED
    z.writestr(zi2, arsc)
    zi1 = zipfile.ZipInfo("AndroidManifest.xml", date_time=(2009, 1, 1, 0, 0, 0))
    zi1.compress_type = zipfile.ZIP_DEFLATED
    z.writestr(zi1, man)

if not os.path.exists(KEYSTORE):
    subprocess.run([
        "keytool", "-genkeypair", "-v", "-keystore", KEYSTORE,
        "-storepass", "android", "-keypass", "android", "-alias", "rrokey",
        "-keyalg", "RSA", "-keysize", "2048", "-validity", "10000",
        "-dname", "CN=WaydroidLocal,O=Waydroid,C=US"
    ], check=True)

SCRATCH = os.path.dirname(OUT_SIGNED)
v1_raw = os.path.join(SCRATCH, "v1_raw.apk")
v1_aligned = os.path.join(SCRATCH, "v1_aligned.apk")
for f in (v1_raw, v1_aligned, OUT_SIGNED):
    if os.path.exists(f): os.remove(f)

subprocess.run([
    "jarsigner", "-keystore", KEYSTORE, "-storepass", "android",
    "-keypass", "android", "-sigalg", "SHA256withRSA", "-digestalg", "SHA-256",
    "-signedjar", v1_raw, OUT_UNSIGNED, "rrokey"
], check=True)

zipalign_4(v1_raw, v1_aligned)
subprocess.run(["jarsigner", "-verify", v1_aligned], check=True)

subprocess.run(["javac", os.path.join(SCRATCH, "ApkV2Sign.java")], check=True)
subprocess.run(["java", "-cp", SCRATCH, "ApkV2Sign", v1_aligned, OUT_SIGNED, KEYSTORE, "android", "rrokey"], check=True)
subprocess.run(["jarsigner", "-verify", OUT_SIGNED], check=True)

with zipfile.ZipFile(OUT_SIGNED) as z:
    for info in z.infolist():
        data_off = info.header_offset + 30 + len(info.filename.encode("utf-8")) + len(info.extra)
        print(info.filename, "ctype=", info.compress_type, "hdr_off=", info.header_offset, "data_off=", data_off, "mod4=", data_off % 4, "size=", info.file_size)
print("Built:", OUT_SIGNED)
