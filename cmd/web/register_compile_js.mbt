///|
extern "js" fn register_compile(f : (String) -> String) -> Unit =
  #| (f) => { globalThis.bfCompile = f; }
