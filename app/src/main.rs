// 16 kHz mono f32 audio on stdin -> text on stdout. Args: model vad [words-file]
use std::io::Read;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let mut m = tinyasr::Models::load_file(&a[1], &a[2]).unwrap_or_else(|e| fail(&e.to_string()));
    m.set_threads(4);
    let mut raw = Vec::new();
    std::io::stdin().read_to_end(&mut raw).unwrap_or_else(|e| fail(&e.to_string()));
    let pcm: Vec<f32> = raw.chunks_exact(4).map(|b| f32::from_le_bytes([b[0], b[1], b[2], b[3]])).collect();
    let mut t = tinyasr::Transcription::new(&m, "hi", 4).unwrap_or_else(|e| fail(&e));
    let list = a.get(3).and_then(|p| std::fs::read_to_string(p).ok()).unwrap_or_default();
    let words: Vec<&str> = list.lines().map(str::trim).filter(|l| !l.is_empty() && !l.starts_with('#')).collect();
    t.set_context_phrases(&words, 0.0);
    t.push(&pcm);
    t.finish();
    let mut out: Vec<String> = Vec::new();
    for piece in t { for w in piece { out.push(w.text.to_string()); } }
    println!("{}", out.join(" ").split_whitespace().collect::<Vec<_>>().join(" "));
}
fn fail(e: &str) -> ! { eprintln!("hinglish: {e}"); std::process::exit(1) }
