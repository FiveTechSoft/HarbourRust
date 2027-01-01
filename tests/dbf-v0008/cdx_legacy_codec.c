/* B04B: fixed fixture from Harbour's build_fixture.prg, no runtime DLL. */
#include "hrcdx.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CHECK(c) do { if (!(c)) { fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #c); return 1; } } while (0)

static size_t read_file(const char *path, unsigned char *b, size_t cap) {
    FILE *f = fopen(path, "rb");
    size_t n;
    if (!f) return 0;
    n = fread(b, 1, cap, f);
    if (ferror(f) || fgetc(f) != EOF) n = 0;
    fclose(f);
    return n;
}

static hrntx_error open_index(hrntx_index *x, const unsigned char *b, size_t n,
                             const hrdbf_area *d, hrntx_entry *entries) {
    unsigned char scratch[16];
    return hrcdx_open(x, b, n, d, entries, 8, scratch, sizeof scratch);
}

static int seek_record(const hrntx_index *x, const char *key) {
    int found;
    uint32_t pos = hrntx_seek(x, (const unsigned char *)key, strlen(key), 0, 0, &found);
    return found && pos < x->count ? (int)x->entries[pos].recno : 0;
}

int main(int argc, char **argv) {
    unsigned char dbf[512], original[4096], image[4096], rebuilt[4096];
    static hrdbf_area d;
    hrntx_index x = {0};
    hrntx_entry entries[8];
    union { uint64_t align; unsigned char bytes[16*8]; } sort;
    size_t dbsize, size, got;
    unsigned i, modern;
    CHECK(argc == 3);
    dbsize = read_file(argv[1], dbf, sizeof dbf);
    size = read_file(argv[2], original, sizeof original);
    CHECK(dbsize == 235 && size == 3072);
    CHECK(hrdbf_open(&d, dbf, dbsize) == HRDBF_OK && d.count == 8);
    CHECK(open_index(&x, original, size, &d, entries) == HRNTX_OK);
    CHECK(x.count == 8 && x.width == 6);
    for (i=0; i<8; ++i) CHECK(entries[i].recno == i+1);
    CHECK(seek_record(&x, "K00003") == 3);
    puts("PASS Harbour legacy header and compressed tree");

    for (modern=0; modern<2; ++modern) {
        memcpy(image, original, size);
        if (modern) {
            /* Same tree with the previously supported explicit-size profile. */
            image[17] = image[1536+17] = 4;
            image[19] = image[1536+19] = 2;
            memcpy(image+20, "RCHB", 4);
        }
        CHECK(open_index(&x, image, size, &d, entries) == HRNTX_OK);
        CHECK(seek_record(&x, "K00003") == 3);
        memcpy(dbf+d.header+2*d.record+d.fields[0].offset, "K00009", 6);
        got = hrcdx_build(rebuilt, image, size, &x, &d, sort.bytes, sizeof sort.bytes);
        CHECK(got == size);
        CHECK(!memcmp(rebuilt+12, image+12, 12));
        CHECK(!memcmp(rebuilt+1536+12, image+1536+12, 12));
        hrntx_close(&x);
        CHECK(open_index(&x, rebuilt, got, &d, entries) == HRNTX_OK);
        CHECK(seek_record(&x, "K00003") == 0 && seek_record(&x, "K00009") == 3);
        CHECK(entries[0].recno == 1 && entries[7].recno == 3);
        memcpy(dbf+d.header+2*d.record+d.fields[0].offset, "K00003", 6);
        CHECK(open_index(&x, rebuilt, got, &d, entries) == HRNTX_MISMATCH);
        puts(modern ? "PASS explicit-size profile rebuild/reopen" : "PASS legacy profile rebuild/reopen");
    }

    memcpy(image, original, size);
    image[1536+17] = 4; image[1536+19] = 2;
    CHECK(open_index(&x, image, size, &d, entries) == HRNTX_SUBSET);
    memcpy(image, original, size);
    image[17] = 4; image[19] = 2; /* missing marker */
    CHECK(open_index(&x, image, size, &d, entries) == HRNTX_SUBSET);
    memcpy(image, original, size);
    image[20] = 'X';
    CHECK(open_index(&x, image, size, &d, entries) == HRNTX_SUBSET);
    memcpy(image, original, size);
    image[1536+24] = 1;
    CHECK(open_index(&x, image, size, &d, entries) == HRNTX_SUBSET);
    memcpy(image, original, size);
    image[17] = 8;
    CHECK(open_index(&x, image, size, &d, entries) == HRNTX_SUBSET);
    memcpy(image, original, size);
    image[2560+12] ^= 1;
    CHECK(open_index(&x, image, size, &d, entries) == HRNTX_FORMAT);
    CHECK(open_index(&x, original, size-512, &d, entries) == HRNTX_FORMAT);
    CHECK(open_index(&x, original, size, &d, entries) == HRNTX_OK);
    puts("PASS reject mixed profiles, unknown metadata, corrupted/truncated trees, and mismatched DBF");
    return 0;
}
