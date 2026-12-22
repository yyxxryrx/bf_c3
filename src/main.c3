module bf_c3;

import std;
import clip;

const sz BUFFER_SIZE = 30_000;
char[BUFFER_SIZE] buf;
sz ptr               = BUFFER_SIZE / 2;

struct Cli {
    bool repl @Short('r') @Flag @Desc("Start an interactive Read-Eval-Print Loop (REPL)");
    bool help @Short('h') @Flag @Desc("Show help");
    bool version @Short('V') @Flag @Desc("Show version");
}

fn int main(String[] args) {
    Command command = clip::gen_command(mem, "", Cli);
    defer command.free();

    ParseResult res = @catch_map(command.parse(mem, args); e) {
        io::eprintfn("err: %s", e);
        return 1;
    };

    Cli cli = res.bind(Cli);

    if (cli.help) {
        @pool() {
            io::printfn("Usage: %s [OPTIONS] [FILE]", args[0].to_tpath().basename() ?? "bf_c3");
            io::printn();
            command.print_options();
        };
        return 0;
    }

    if (cli.version) {
        io::printfn("%s 0.1.0", args[0].file_tbasename().tsplit(".")[0] ?? "bf_c3");
        return 0;
    }

    String code;

    if (!cli.repl) {
        code = @catch_map(get_code(mem, res.ext.is_empty() ? maybe::EMPTY : maybe::value(res.ext[0])); err) {
            io::printfn("err: %s", err);
            return 1;
        };
    } else {
        io::print("> ");
        code = @catch_map(io::readline(mem); e) {
            // EOF, exit
            return 0;
        };
    }

    char[4* mem::KB] stdout_buf @noinit;
    WriteBuffer stdout;
    stdout.init(io::stdout(), &stdout_buf);
    defer (void)stdout.close();

    do {
        int ret = run(code, &stdout);
        if (ret != 0) return ret;
        free(code);
        if (cli.repl) {
            io::print("> ");
            code = @catch_map(io::readline(mem); e) {
                // EOF
                return 0;
            };
        }
    } while (cli.repl);

    return 0;
}