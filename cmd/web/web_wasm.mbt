///|
// JS ↔ WASM 文字列ブリッジ
// 線形メモリ上の固定アドレスで入出力をやりとりする。
// MoonBit のデータセグメントは offset=10000 から始まるため、
// 0–4095 (入力) と 4096–9999 (出力) は安全に使用できる。
//
// 入力: UTF-16LE  出力: UTF-16LE

let input_base : Int = 0

let output_base : Int = 4096

// ── 線形メモリ読み書き (inline WAT) ──────────────────────────────────────

///|
extern "wasm" fn load_u8(addr : Int) -> Int =
  #|(func (param i32) (result i32) (i32.load8_u (local.get 0)))

///|
extern "wasm" fn store_u8(addr : Int, val : Int) -> Int =
  #|(func (param i32 i32) (result i32) (i32.store8 (local.get 0) (local.get 1)) (i32.const 0))

// ── 文字列変換ヘルパー ────────────────────────────────────────────────────

fn read_utf16le(base : Int, char_count : Int) -> String {
  let buf = StringBuilder::new()
  for i in 0..<char_count {
    let lo = load_u8(base + i * 2)
    let hi = load_u8(base + i * 2 + 1)
    buf.write_char(Char::from_int(lo | (hi << 8)))
  }
  buf.to_string()
}

fn write_utf16le(base : Int, s : String) -> Int {
  let mut i = 0
  for c in s {
    let cp = c.to_int()
    ignore(store_u8(base + i * 2, cp & 0xFF))
    ignore(store_u8(base + i * 2 + 1, (cp >> 8) & 0xFF))
    i += 1
  }
  i
}

// ── 公開エクスポート ──────────────────────────────────────────────────────

///| JS から呼ぶ: メモリ[0..char_count*2) に UTF-16LE 入力を書き込んでから呼ぶ。
///| 戻り値: メモリ[4096..] に書かれた出力の文字数 (UTF-16LE)
pub fn bf_compile(char_count : Int) -> Int {
  let input = read_utf16le(input_base, char_count)
  let result = @bf_moon.compile(input)
  write_utf16le(output_base, result)
}

///| JS から呼ぶ: メモリ[0..char_count*2) に UTF-16LE の BF コードを書き込んでから呼ぶ。
///| 戻り値: メモリ[4096..] に書かれた出力の文字数 (UTF-16LE)
pub fn bf_execute(char_count : Int) -> Int {
  let input = read_utf16le(input_base, char_count)
  let result = @bf_moon.execute(input)
  write_utf16le(output_base, result)
}
