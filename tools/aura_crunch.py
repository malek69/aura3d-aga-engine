import sys, struct, zlib

def crunch(src_p, dst_p):
    raw = open(src_p, "rb").read()
    crc = zlib.crc32(raw) & 0xffffffff
    out = bytearray()
    i, n = 0, len(raw)
    while i < n:
        run = 1
        while i + run < n and run < 128 and raw[i + run] == raw[i]:
            run += 1
        if run >= 3:
            out.append(0x80 | (run - 1))
            out.append(raw[i])
            i += run
        else:
            lit_start = i
            lit = 0
            while i < n and lit < 128:
                r = 1
                while i + r < n and r < 3 and raw[i + r] == raw[i]:
                    r += 1
                if r >= 3:
                    break
                i += 1
                lit += 1
            out.append(lit - 1)
            out.extend(raw[lit_start:lit_start + lit])
    hdr = struct.pack(">4sIII", b"ACRN", n, len(out), crc)
    open(dst_p, "wb").write(hdr + out)
    print(f"ACRN OK: {n} B -> {len(out)+16} B ({100*(len(out)+16)//n}%) CRC={crc:08x}")

if __name__ == "__main__":
    crunch(sys.argv[1], sys.argv[2])
