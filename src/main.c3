import std;

const sz BUFFER_SIZE = 30_000;
char[BUFFER_SIZE] buf;

fn String File.read_to_end(&self, Allocator allocator) {
    DString str = dstring::new(allocator);
    defer str.free();
    while (true) {
        // return char or EOF only
        char? c = self.read_byte();
        if (catch c) break;
        str.append_char(c);
    }
    return str.copy_str(allocator);
}

fn int main(String[] args) {
    String code;
    if (args.len <= 1) {
        code = io::stdin().read_to_end(mem);
    } else {
        File? file = file::open(args[1], "r");
        if (catch e = file) {
            io::eprintfn("err: %s", e);
            return 1;
        }
        code = file.read_to_end(mem);
        (void)file.close();
    }
    defer free(code);

    char[4 * mem::KB] stdout_buf @noinit;
    WriteBuffer stdout;
    stdout.init(io::stdout(), &stdout_buf);
    defer (void)stdout.close();

    HashMap{sz, sz} map;
    map.init(mem);
    defer map.free();

    sz ptr = BUFFER_SIZE / 2;
    sz idx;

    while LOOP: (idx < code.len) {
        if (ptr >= BUFFER_SIZE || ptr < 0) {
            io::eprintn("Index out of the bound");
            return 2;
        }
        switch (code[idx]) {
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
                    if (try v = map[idx]) {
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
                    if (try v = map[idx]) {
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
