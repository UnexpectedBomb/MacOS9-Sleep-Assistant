#!/usr/bin/env python3
"""check-package.py <final.bin> <expected Mac name> <expected tag> ship|dev -- check Sleep Assistant's MacBinary before it
goes to a Mac. Exit 0 = every check passed; it prints what it read either way.

  * the MacBinary II header: the internal name (what StuffIt Expander names the file), type INIT / creator RSED, the
    hasCustomIcon Finder flag (0x0400), a valid CRC-16;
  * the resource fork: 'INIT' 128, 'PPC ' 128, the whole custom icon family at -16455 (ICN#, icl4, icl8, ics#,
    ics4, ics8, icns);
  * the 'PPC ' fragment must carry the tag (its log's first line has it): a stale PEF in a new package fails. It must be a DEV
    build's ("DEV BUILD" in that line) if and only if the package is one.
The version is check-vers.py's to check, in every variant: Get Info shows the number and the product line, nothing else.
"""
import struct
import sys

WANT_ICONS = ('ICN#', 'icl4', 'icl8', 'ics#', 'ics4', 'ics8', 'icns')


def crc16(data):
    crc = 0
    for b in data:
        crc ^= b << 8
        for _ in range(8):
            crc = ((crc << 1) ^ 0x1021) & 0xFFFF if crc & 0x8000 else (crc << 1) & 0xFFFF
    return crc


def main():
    if len(sys.argv) != 5 or sys.argv[4] not in ('ship', 'dev'):
        print(__doc__.strip().splitlines()[0])
        return 2
    path, want_name, want_tag, kind = sys.argv[1:]
    d = open(path, 'rb').read()
    bad = []
    n = d[1]
    name = d[2:2 + n].decode('mac-roman')
    ftype, creator = d[65:69], d[69:73]
    flags = (d[73] << 8) | d[101]
    crc_ok = struct.unpack('>H', d[124:126])[0] == crc16(d[0:124])
    print('check-package: %s' % path)
    print('  MacBinary name %r, type %r creator %r, Finder flags 0x%04X, CRC %s'
          % (name, ftype, creator, flags, 'ok' if crc_ok else 'BAD'))
    if name != want_name:
        bad.append('the name is %r, not %r' % (name, want_name))
    if ftype != b'INIT' or creator != b'RSED':
        bad.append('type/creator %r/%r, not INIT/RSED' % (ftype, creator))
    if not flags & 0x0400:
        bad.append('hasCustomIcon (0x0400) is not set')
    if not crc_ok:
        bad.append('the MacBinary CRC is wrong (StuffIt Expander would refuse it)')

    dl = struct.unpack('>I', d[83:87])[0]
    rl = struct.unpack('>I', d[87:91])[0]
    rs = 128 + ((dl + 127) // 128) * 128
    rf = d[rs:rs + rl]
    d_off, m_off, _, m_len = struct.unpack('>IIII', rf[0:16])
    m = rf[m_off:m_off + m_len]
    tl = struct.unpack('>H', m[24:26])[0]
    nt = struct.unpack('>h', m[tl:tl + 2])[0] + 1
    res = {}
    for t in range(nt):
        e = tl + 2 + t * 8
        typ = m[e:e + 4].decode('mac-roman')
        cnt = struct.unpack('>h', m[e + 4:e + 6])[0] + 1
        rlo = struct.unpack('>H', m[e + 6:e + 8])[0]
        for k in range(cnt):
            r = tl + rlo + k * 12
            rid = struct.unpack('>h', m[r:r + 2])[0]
            dofs = struct.unpack('>I', b'\0' + m[r + 5:r + 8])[0]
            blen = struct.unpack('>I', rf[d_off + dofs:d_off + dofs + 4])[0]
            res[(typ, rid)] = rf[d_off + dofs + 4:d_off + dofs + 4 + blen]
    print('  resources: %s' % ', '.join('%s %d (%d)' % (t, i, len(b)) for (t, i), b in sorted(res.items())))
    for key in (('INIT', 128), ('PPC ', 128)):
        if key not in res:
            bad.append('no %r %d' % key)
    missing = [t for t in WANT_ICONS if (t, -16455) not in res]
    if missing:
        bad.append('the icon family lacks %s at -16455' % ', '.join(missing))
    # uwake11: the CODE must carry the tag too (its log banner prints kUwTag). The build script once packaged the
    # previous build's PEF after a failed compile; the vers string, from Rez, still read the new tag.
    ppc = res.get(('PPC ', 128))
    if ppc is not None:
        found = want_tag.encode('ascii') in ppc
        print('  PPC 128 carries the tag %r: %s' % (want_tag, 'yes' if found else 'NO'))
        if not found:
            bad.append("the 'PPC ' fragment does not carry the tag %r: a stale PEF" % want_tag)
        dev = b'DEV BUILD' in ppc
        print('  PPC 128 is a %s build' % ('DEV (status row painted)' if dev else 'ship (no status row)'))
        if dev != (kind == 'dev'):
            bad.append("a %s package holds a %s build's code" % (kind, 'DEV' if dev else 'ship'))
    if bad:
        for b in bad:
            print('  FAIL: ' + b)
        return 1
    print('  all checks passed')
    return 0


if __name__ == '__main__':
    sys.exit(main())
