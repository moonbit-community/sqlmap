///|
/// Preserve repeated values and SQL fragments beginning with a hyphen.
fn value_option(
  name : StringView,
  about : StringView,
  short? : Char,
  long~ : StringView = name,
) -> @argparse.OptionArg {
  @argparse.OptionArg(
    name,
    short?,
    long~,
    about~,
    action=Append,
    allow_hyphen_values=true,
  )
}

///|
fn cli_command() -> @argparse.Command {
  @argparse.Command(
    "sqlmap",
    version=MODULE_VERSION,
    about=(
      #|SQL injection detection and reporting.
      #|Exit codes: 0 complete with no findings; 1 findings; 2 configuration error or incomplete task (takes priority).
    ),
    flags=[
      @argparse.FlagArg("force-ssl", about="Force HTTPS"),
      @argparse.FlagArg("drop-set-cookie", about="Ignore response cookies"),
      @argparse.FlagArg("ignore-redirects", about="Disable redirects"),
      @argparse.FlagArg("text-only", about="Compare only page text"),
      @argparse.FlagArg("titles", about="Compare only page titles"),
      @argparse.FlagArg(
        "fingerprint",
        short='f',
        about="Fingerprint the database",
      ),
      @argparse.FlagArg(
        "banner",
        short='b',
        about="Retrieve the database banner",
      ),
      @argparse.FlagArg("current-db", about="Retrieve the current database"),
      @argparse.FlagArg("dbs", about="Enumerate databases"),
      @argparse.FlagArg("tables", about="Enumerate tables"),
      @argparse.FlagArg("columns", about="Enumerate columns; requires -T", requires=[
        "table",
      ]),
      @argparse.FlagArg("forms", about="Test forms"),
      @argparse.FlagArg("batch", about="Use default choices (no prompts)"),
      @argparse.FlagArg("fresh-queries", about="Bypass the enumeration cache"),
      @argparse.FlagArg("flush-session", about="Clear the target cache"),
    ],
    options=[
      @argparse.OptionArg(
        "url",
        short='u',
        about="Target URL",
        allow_hyphen_values=true,
      ),
      @argparse.OptionArg(
        "url-file",
        short='m',
        long="",
        about="Read target URLs from a file",
        allow_hyphen_values=true,
      ),
      @argparse.OptionArg(
        "request-file",
        short='r',
        long="",
        about="Read a raw HTTP request from a file",
        allow_hyphen_values=true,
      ),
      value_option("data", "Form or JSON request body; defaults to POST"),
      value_option("method", "HTTP method", short='X'),
      value_option(
        "parameters",
        "Parameter names separated by commas; optional query:/form:/json:/cookie:/header: prefix",
        short='p',
        long="",
      ),
      value_option(
        "header",
        "Repeatable request header in Name: value format",
        short='H',
      ),
      value_option("cookie", "Request cookies"),
      value_option(
        "technique", "B boolean, E error, U UNION, T PostgreSQL time detection (default: BEUT)",
      ),
      value_option("dbms", "Database dialect hint"),
      value_option("prefix", "Injection context prefix"),
      value_option("suffix", "Injection context suffix"),
      value_option("union-cols", "UNION column range (default: 1-10)"),
      value_option("time-sec", "Detection delay in seconds (default: 5)"),
      value_option("string", "Response text indicating a true result"),
      value_option("not-string", "Response text indicating a false result"),
      value_option("regexp", "Response regular expression"),
      value_option("code", "HTTP status indicating a true result"),
      value_option("timeout", "Seconds per request (default: 30)"),
      value_option("retries", "Timeout retries (default: 3)"),
      value_option(
        "threads", "Batch workers, 1-10; targets on the same origin run serially (default: 1)",
      ),
      value_option("delay", "Seconds between requests (default: 0)"),
      value_option("time-limit", "Runtime limit in seconds"),
      value_option(
        "database",
        "Metadata database/schema filter; SQLite/PostgreSQL only",
        short='D',
        long="",
      ),
      value_option(
        "table",
        "Metadata table filter; SQLite/PostgreSQL only",
        short='T',
        long="",
      ),
      value_option(
        "column",
        "Metadata column filter; SQLite/PostgreSQL only",
        short='C',
        long="",
      ),
      value_option("crawl", "Same-origin breadth-first crawl depth"),
      value_option(
        "crawl-exclude", "Exclude URLs matching a regular expression",
      ),
      value_option(
        "crawl-max-pages", "Unique final pages per seed (default: 100)",
      ),
      value_option(
        "output-dir", "Session output directory (default: .sqlmap-output)",
      ),
      value_option(
        "session",
        "Override the session file path",
        short='s',
        long="",
      ),
      value_option("format", "Report format: text or json (default: text)"),
      value_option("output", "Write the report to a file"),
    ],
    groups=[
      @argparse.ArgGroup("input", required=true, multiple=false, args=[
        "url", "url-file", "request-file",
      ]),
    ],
  )
}

///|
pub fn cli_help() -> String {
  cli_command().render_help()
}
