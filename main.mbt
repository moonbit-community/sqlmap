///|
async fn run() -> Int32 {
  let config = match @parse.cli(@env.args()[1:].to_owned()) {
    Help => {
      @stdio.stdout.text.write(@parse.cli_help())
      return 0
    }
    Version(text) => {
      @stdio.stdout.text.write(text + "\n")
      return 0
    }
    Run(config) => config
  }
  let options = config.options
  let templates : Array[@core.RequestTemplate] = []
  let errors : Array[@core.ScanReport] = []
  if config.input_file is Some(path) {
    let content = @fs.read_text(path)
    if config.raw_file {
      templates.push(@parse.raw_request(content, options, source=path))
    } else {
      for index, line in content.split("\n").to_array() {
        let url = line.trim().to_owned()
        if url.is_empty() || url.has_prefix("#") {
          continue
        }
        let source : @core.TargetSource = {
          kind: "url_file",
          origin: path + ":\{index + 1}",
          depth: 0,
        }
        let t = @parse.template(url, options, source~) catch {
          ConfigError(message) => {
            errors.push(@controller.configuration_error(url, message, source~))
            continue
          }
        }
        templates.push(t)
      }
      if templates.is_empty() && errors.is_empty() {
        raise @core.ConfigError("URL file contains no targets")
      }
    }
  } else {
    templates.push(@parse.template(config.url, options))
  }
  let path = if options.session_file is Some(path) {
    path
  } else {
    @fs.mkdir(
      options.output_dir,
      recursive=true,
      allow_existing=true,
      permission=0o700,
    )
    options.output_dir + "/session.sqlite3"
  }
  let session = @session.SqliteSession::open(path)
  defer session.close()
  @stdio.stderr.text.write(
    "Starting scan: \{templates.length()} seeds, up to \{options.threads} target tasks\n",
  )
  let scanned = @controller.scan_batch(
    templates,
    options,
    @request.HttpTransport::{ },
    session~,
  )
  let reports = errors.copy()
  reports.append(scanned.reports)
  let batch : @core.BatchReport = {
    reports,
    complete: reports.all(r => r.complete),
  }
  let output = if config.input_file is None &&
    options.crawl == 0 &&
    !options.forms &&
    reports.length() == 1 {
    @report.render(reports[0], config.format)
  } else {
    @report.render_batch(batch, config.format)
  }
  if config.output is Some(path) {
    @fs.write_text(path, output)
  } else {
    @stdio.stdout.text.write(output)
  }
  batch.exit_code()
}

///|
async fn write_failure(message : String) -> Int32 {
  @stdio.stderr.text.write(message + "\n") catch {
    @io.WriterError::_ => ()
  }
  2
}

///|
async fn main {
  let code = run() catch {
    @core.ConfigError(message) =>
      write_failure("Configuration error: \{message}")
    // The CLI boundary converts all remaining execution failures to exit code 2.
    err => write_failure("Execution failed: \{err}")
  }
  @env.exit(code)
}
