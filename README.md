# hinglish-voice

Free Hinglish voice typing for Mac. Press a shortcut, speak, and the text is pasted into the window you are in. It also works in the terminal and with Claude Code.

- **Private:** speech is turned into text on your own Mac.
- **Free:** no account, API key or subscription.
- **Small:** the speech model is a download of about 32 MB.
- **Mixed language:** Hindi in Devanagari and most English words in English, in the same sentence.
- **Your words:** add names and technical terms to a word list.
- **Recordings too:** turn m4a, mp3, wav, ogg and other files into text.

![Text spoken into a Claude Code prompt with the shortcut](docs/any-window.png)

```
$ hinglish
● Speak now. Press Enter when you are done.
भाई तू पागल है क्या, deadline कल है.
```

It writes Hindi in Devanagari and keeps most English words in English.

## Install

You need a Mac with [Homebrew](https://brew.sh).

```bash
git clone https://github.com/gullycoder/hinglish-voice.git
cd hinglish-voice
./install.sh
```

Then open a new terminal window. The installer adds ffmpeg and Rust through Homebrew if they are missing, downloads a Hindi model of about 32 MB, and puts everything else in `~/.hinglish` (about 60 MB).

The first time you record, macOS asks to let your terminal use the microphone. Allow it.

## Use

| Command | What it does |
| --- | --- |
| `hinglish` | Speak, press Enter, get the text. It is also copied, ready to paste. |
| `hinglish note.m4a` | Turn a recording into text. Works with m4a, mp3, wav, ogg and more. |
| `hinglish claude` | Speak, check the text, then press Enter to start Claude Code with it. |
| `hinglish claude -c` | The same, but continue your last Claude Code conversation. |
| `hinglish words` | Edit your list of names and technical words. |

Add the names and terms you use to the word list. With "Docker" on the list, a test clip that came out as "डॉक्टर कंटेनर" became "Docker container".

`hinglish claude` always shows you the text first. Once you send it, the text goes to Claude like any other prompt.

![The hinglish command in a Mac terminal](docs/terminal.png)

## Type into any window

With [Hammerspoon](https://www.hammerspoon.org), Ctrl+Option+Space works in every app. Press it, wait for "● Listening", speak, and press it again. The text is pasted where your cursor is, using the same model and word list. It never presses Enter, and your old clipboard is put back. See [hammerspoon/SETUP.md](hammerspoon/SETUP.md).

## How it works

```
microphone or file -> ffmpeg (16 kHz sound) -> Silero VAD (finds speech) -> TinyASR (Hindi model) + your word list -> text
```

`bin/hinglish` is the terminal command, `app/` is a small Rust program that runs the model, and `hammerspoon/` holds the shortcut. Microphone recordings are temporary files, deleted once the text is ready.

## Accuracy

The model got 17.9% of words wrong on the 45 clips of [hinglish-asr-bench](https://github.com/awesamarth/hinglish-asr-bench), where a right word in the wrong script counts as wrong. The best result published there is 22.4%. That run used no word list. The clips are short, quiet and from one speaker, so expect more mistakes in noisy group discussions. Check names and key words.

## Status

Tested on 30 December 2026 on an Apple silicon Mac with macOS 27.0.1 and Hammerspoon 1.1.1.

| Test | Result |
| --- | --- |
| `install.sh` | Finished without errors |
| Short computer-spoken Hinglish clip | Correct text in 0.9 seconds |
| Real 41-minute Hinglish recording (mp3) | Text in 28 seconds. Mostly understandable, with some wrong words. Two of five sampled minutes gave very little text although they were not silent, so speech may have been missed. |
| `hinglish` with the Mac microphone | Works |
| Ctrl+Option+Space, pasting into Claude Code in Terminal | Works |

Not tested on this Mac: `hinglish claude`, `uninstall.sh`, Intel Macs, and the shortcut in other apps.

## Uninstall

```bash
./uninstall.sh
```

## Credits

The speech recognition is [TinyASR](https://github.com/dkaraush/tinyasr) (Apache 2.0), the model family Telegram released. Speech detection uses [Silero VAD](https://github.com/snakers4/silero-vad) (MIT). The shortcut uses [Hammerspoon](https://www.hammerspoon.org) (MIT). The engine and models are downloaded during installation and are not included here. This project is not affiliated with Telegram or Anthropic.

## License

MIT
