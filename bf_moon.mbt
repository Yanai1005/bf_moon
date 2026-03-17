///|
fn repeat_char(c : Char, n : Int) -> String {
  let buf = StringBuilder::new()
  for _ in 0..<n {
    buf.write_char(c)
  }
  buf.to_string()
}

///|
fn char_to_utf8(c : Char) -> Array[Int] {
  let cp = c.to_int()
  if cp < 0x80 {
    [cp]
  } else if cp < 0x800 {
    [0xC0 | (cp >> 6), 0x80 | (cp & 0x3F)]
  } else if cp < 0x10000 {
    [0xE0 | (cp >> 12), 0x80 | ((cp >> 6) & 0x3F), 0x80 | (cp & 0x3F)]
  } else {
    [
      0xF0 | (cp >> 18),
      0x80 | ((cp >> 12) & 0x3F),
      0x80 | ((cp >> 6) & 0x3F),
      0x80 | (cp & 0x3F),
    ]
  }
}

///|
fn string_to_bytes(s : String) -> Array[Int] {
  let result : Array[Int] = Array::new()
  for c in s {
    for b in char_to_utf8(c) {
      result.push(b)
    }
  }
  result
}

///|
fn best_from_zero(n : Int) -> (Int, String) {
  if n == 0 {
    return (0, "")
  }
  let direct_cost = if n <= 128 { n } else { 256 - n }
  let direct_code = if n <= 128 {
    repeat_char('+', n)
  } else {
    repeat_char('-', 256 - n)
  }
  let mut best_cost = direct_cost
  let mut best_code = direct_code
  for a in 2..<17 {
    for db in 0..<2 {
      let b = n / a + db
      if b > 0 {
        let r = n - a * b
        let abs_r = if r >= 0 { r } else { -r }
        let cost = a + b + 7 + abs_r
        if cost < best_cost {
          best_cost = cost
          let adj = if r > 0 {
            repeat_char('+', r)
          } else if r < 0 {
            repeat_char('-', -r)
          } else {
            ""
          }
          best_code = ">" +
            repeat_char('+', a) +
            "[<" +
            repeat_char('+', b) +
            ">-]<" +
            adj
        }
      }
    }
  }
  (best_cost, best_code)
}

///|
fn gen_byte(target : Int, current : Int) -> String {
  let forward = (target - current + 256) % 256
  let backward = (current - target + 256) % 256
  let delta_cost = if forward <= backward { forward } else { backward }
  let delta_code = if forward <= backward {
    repeat_char('+', forward)
  } else {
    repeat_char('-', backward)
  }
  let (zero_cost, zero_code) = best_from_zero(target)
  let reset_cost = if current == 0 { 0 } else { 3 }
  let reset_code = if current == 0 { "" } else { "[-]" }
  let strat2_cost = reset_cost + zero_cost
  let strat2_code = reset_code + zero_code
  if delta_cost <= strat2_cost {
    delta_code + "."
  } else {
    strat2_code + "."
  }
}

///|
pub fn compile(input : String) -> String {
  let bytes = string_to_bytes(input)
  let buf = StringBuilder::new()
  let mut current = 0
  for b in bytes {
    buf.write_string(gen_byte(b, current))
    current = b
  }
  buf.to_string()
}
///|
pub fn compile_last_char(word : String) -> String {
  if word.is_empty() {
    return ""
  }
  let mut last_char = ' '
  for c in word {
    last_char = c
  }
  compile(String::make(1, last_char))
}

// ── Brainfuck インタープリタ ──────────────────────────────────────────────

///|
pub fn execute(code : String) -> String {
  let mem : FixedArray[Int] = FixedArray::make(30000, 0)
  let code_len = code.length()

  // [ のジャンプ先を事前計算
  let jumps : FixedArray[Int] = FixedArray::make(code_len, -1)
  let stack : Array[Int] = Array::new()
  for i in 0..<code_len {
    let c = code.unsafe_charcode_at(i)
    if c == 91 {
      // '['
      stack.push(i)
    } else if c == 93 {
      // ']'
      match stack.pop() {
        Some(open) => {
          jumps[open] = i
          jumps[i] = open
        }
        None => ()
      }
    }
  }

  let out = StringBuilder::new()
  let mut ptr = 0
  let mut ip = 0
  let max_steps = 1000000
  let mut steps = 0
  while ip < code_len && steps < max_steps {
    let c = code.unsafe_charcode_at(ip)
    if c == 43 {
      // '+'
      mem[ptr] = (mem[ptr] + 1) % 256
    } else if c == 45 {
      // '-'
      mem[ptr] = (mem[ptr] + 255) % 256
    } else if c == 62 {
      // '>'
      ptr = (ptr + 1) % 30000
    } else if c == 60 {
      // '<'
      ptr = (ptr + 29999) % 30000
    } else if c == 46 {
      // '.'
      out.write_char(Char::from_int(mem[ptr]))
    } else if c == 91 {
      // '['
      if mem[ptr] == 0 {
        ip = jumps[ip]
      }
    } else if c == 93 {
      // ']'
      if mem[ptr] != 0 {
        ip = jumps[ip]
      }
    }
    ip += 1
    steps += 1
  }
  out.to_string()
}