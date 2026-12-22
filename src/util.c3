module bf_c3;

import std::io, std::collections::maybe;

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

fn String? get_code(Allocator allocator, Maybe{String} file_path) {
    String code;
    if (try path = file_path.get()) {
        File file = file::open(path, "r")!;
        code = file.read_to_end(allocator);
        (void)file.close();
    } else {
        code = io::stdin().read_to_end(allocator);
    }
    return code;
}

<*
 @require @kindof(#expr) == OPTIONAL
*>
macro @catch_map(#expr; @body(fault err)) {
	var res = #expr;
	if (catch e = res) @body(e);
	return res;
}