///|
/// A continuity observation. Both line and segment start at 1.
pub struct Sample {
  line : Int32
  segment : Int32
  iteration : Int32
  continuity : Double
}

///|
/// The scan preserves input order and the source lines of questionable rows.
pub struct Trace {
  samples : Array[Sample]
  rejected_lines : Array[Int32]
  repeated_lines : Array[Int32]
  unsupported_headers : Array[Int32]
}

///|
fn fields(raw : StringView) -> Array[String] {
  raw
  .to_owned()
  .replace_all(old="\t", new=" ")
  .trim()
  .split(" ")
  .filter(s => !s.is_empty())
  .map(s => s.to_owned())
  .to_array()
}

///|
/// The prototype recognises only a single, explicitly named continuity column.
/// Repeated headers can change its offset, but do not imply a restart.
pub fn scan(text : String) -> Trace {
  let samples : Array[Sample] = []
  let rejected_lines : Array[Int32] = []
  let repeated_lines : Array[Int32] = []
  let unsupported_headers : Array[Int32] = []
  let mut segment = 1
  let mut column = -1
  let mut line = 0
  for raw in text.split("\n") {
    line += 1
    let cells = fields(raw)
    if cells.is_empty() {
      continue
    }
    if cells[0].to_lower() == "iter" {
      column = -1
      for i, field in cells {
        if field.to_lower() == "continuity" {
          if column != -1 {
            column = -1
            break
          }
          column = i
        }
      }
      if column < 0 {
        unsupported_headers.push(line)
      }
      continue
    }
    if column < 0 {
      continue
    }
    // Ignore ordinary console messages. Validate numerical candidates separately.
    let first = cells[0].get_char(0)
    let negative = cells[0].has_prefix("-") &&
      cells[0].get_char(1) is Some(second) &&
      second.is_ascii_digit()
    guard first is Some(start) && (start.is_ascii_digit() || negative) else {
      continue
    }
    let iter = @string.parse_int(cells[0], radix=10) catch { _ => -1 }
    if iter < 0 || cells.length() <= column {
      rejected_lines.push(line)
      continue
    }
    let value = @string.parse_double(cells[column]) catch { _ => -1.0 }
    if !value.is_finite() || value < 0.0 {
      rejected_lines.push(line)
      continue
    }
    if samples.last() is Some(prev) {
      if iter < prev.iteration {
        segment += 1
      } else if iter == prev.iteration {
        repeated_lines.push(line)
      }
    }
    samples.push({ line, segment, iteration: iter, continuity: value, })
  }
  { samples, rejected_lines, repeated_lines, unsupported_headers, }
}
