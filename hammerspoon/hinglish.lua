-- Ctrl+Option+Space: start recording. Press again: stop, turn into text, paste.
-- Needs ./install.sh first. Never presses Enter.
local M = {}

local H = os.getenv("HOME") .. "/.hinglish"
local FFMPEG = hs.fs.attributes("/opt/homebrew/bin/ffmpeg") and "/opt/homebrew/bin/ffmpeg" or "/usr/local/bin/ffmpeg"
local TO_TEXT = [[
set -o pipefail
"$1" -nostdin -loglevel error -i "$2" -ar 16000 -ac 1 -f f32le - |
  "$3/bin/hinglish-asr" "$3/models/hi-mr-ur.tzf" "$3/models/silero_vad.onnx" "$3/words.txt"
]]

local state = "idle"
local task, wav, errors, status

local function show(text, seconds)
  if status then hs.alert.closeSpecific(status, 0) end
  status = hs.alert.show(text, { textSize = 18, radius = 10 }, hs.screen.mainScreen(), seconds or "until closed")
end

local function finish(message)
  if wav then os.remove(wav) end
  wav, task, state = nil, nil, "idle"
  if message then
    show(message, 4)
  elseif status then
    hs.alert.closeSpecific(status, 0)
    status = nil
  end
end

function M.transcribe(path, done)
  task = hs.task.new("/bin/bash", function(code, out, err)
    -- Not %s: on macOS it can match bytes inside Devanagari letters.
    local text = out:gsub("[\r\n]+", " "):gsub("^ +", ""):gsub(" +$", "")
    done(code == 0, text, err)
  end, { "-c", TO_TEXT, "hinglish", FFMPEG, path, H })
  if not task:start() then done(false, "", "could not start") end
end

function M.paste(text)
  local old = hs.pasteboard.readAllData()
  -- The extra type asks clipboard managers not to save this text.
  hs.pasteboard.writeAllData({ ["public.utf8-plain-text"] = text, ["org.nspasteboard.TransientType"] = "" })
  local ours = hs.pasteboard.changeCount()
  hs.eventtap.keyStroke({ "cmd" }, "v")
  hs.timer.doAfter(0.8, function()
    if hs.pasteboard.changeCount() ~= ours then return end
    if old and next(old) then hs.pasteboard.writeAllData(old) else hs.pasteboard.clearContents() end
  end)
end

local function pasteWhenKeysAreUp(text)
  hs.timer.waitUntil(function() return next(hs.eventtap.checkKeyboardModifiers()) == nil end, function()
    finish()
    M.paste(text)
  end, 0.05)
end

local function recordingEnded()
  if state ~= "stopping" then
    print("hinglish: " .. errors)
    return finish("Recording failed. See the Hammerspoon Console.")
  end
  if (hs.fs.attributes(wav, "size") or 0) == 0 then return finish("Nothing was recorded") end
  show("Writing…")
  M.transcribe(wav, function(ok, text, err)
    if not ok then
      print("hinglish: " .. err)
      return finish("Could not turn speech into text. See the Hammerspoon Console.")
    end
    if text == "" then return finish("No speech heard. Check the microphone.") end
    pasteWhenKeysAreUp(text)
  end)
end

local function start()
  if not hs.accessibilityState(true) then return show("Allow Hammerspoon in Accessibility, then try again", 4) end
  if not hs.microphoneState() then
    hs.microphoneState(true)
    return show("Allow Hammerspoon to use the microphone, then try again", 4)
  end
  state, errors = "recording", ""
  wav = os.tmpname()
  local listening = false
  show("Starting…")
  task = hs.task.new(FFMPEG, recordingEnded, function(_, out, err)
    errors = errors .. (err or "")
    -- The microphone needs a moment to open; say "Listening" only when sound is arriving.
    if not listening and state == "recording" and (out or ""):find("out_time_us=[1-9]") then
      listening = true
      show("● Listening\nPress Ctrl+Option+Space again to finish")
    end
    return true
  end, { "-nostdin", "-loglevel", "error", "-progress", "pipe:1", "-stats_period", "0.1", "-y",
    "-f", "avfoundation", "-i", ":default", "-ar", "16000", "-ac", "1", "-f", "wav", wav })
  if not task:start() then finish("Could not start ffmpeg. Run ./install.sh first.") end
end

function M.toggle()
  if state == "idle" then
    start()
  elseif state == "recording" then
    state = "stopping"
    task:terminate()
  end
end

M.hotkey = hs.hotkey.bind({ "ctrl", "alt" }, "space", M.toggle)

return M
