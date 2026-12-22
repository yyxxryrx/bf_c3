module bf_c3;

import std;


fn int run(String code, WriteBuffer* stdout) {
    HashMap{sz, sz} map;
    map.init(mem);
    defer map.free();

    sz idx;

    while LOOP: (idx < code.len) {
        if (ptr >= BUFFER_SIZE || ptr < 0) {
            io::eprintn("Index out of the bound");
            return 2;
        }
        switch (code[idx]){
            case '+':
                buf[ptr]++;
            case '-':
                buf[ptr]--;
            case '>':
                ptr++;
            case '<':
                ptr--;
            case '.':
                (void)stdout.write_byte(buf[ptr]);
            case ',':
                buf[ptr] = io::stdin().read_byte() ?? 0;
            case '[':
                if (buf[ptr] == 0) {
                    if (try v = map[idx]){
                        idx = v;
                        continue LOOP;
                    }
                    sz old_idx = idx;
                    int depth  = 0;
                    idx++;
                    for (; idx < code.len; idx++) {
                        if (depth == 0 && code[idx] == ']') {
                            map[old_idx] = idx;
                            map[idx] = old_idx;
                            continue LOOP;
                        }
                        if (code[idx] == '[') depth++;
                        if (code[idx] == ']') depth--;
                    }
                    io::eprintn("left bracket not match");
                    return 1;
                }
            case ']':
                if (buf[ptr] != 0) {
                    if (try v = map[idx]){
                        idx = v;
                        continue LOOP;
                    }
                    int depth  = 0;
                    sz old_idx = idx;
                    idx--;
                    for (; idx >= 0; idx--) {
                        if (depth == 0 && code[idx] == '[') {
                            map[old_idx] = idx;
                            map[idx] = old_idx;
                            continue LOOP;
                        }
                        if (code[idx] == ']') depth++;
                        if (code[idx] == '[') depth--;
                    }
                    io::eprintn("right bracket not match");
                    return 1;
                }
        }
        idx++;
    }
    (void)stdout.flush();
    io::printn();
    return 0;
}