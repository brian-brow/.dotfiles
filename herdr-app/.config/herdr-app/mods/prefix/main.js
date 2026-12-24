// tmux-style prefix layer, ported from the herdr TUI's [keys] prefix = "ctrl+a".
// keys.json binds ctrl-a to `mod.open:prefix`; this popup takes the next key,
// runs its command and closes. Esc (or any unbound key) cancels.
// ctrl-a again sends a literal ctrl-a to the focused terminal.

import { View, div } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { run, props, closeOverlay, theme, focused } from "herdr";

// key (keys.json spelling) -> [label, command, args]
const BINDINGS = [
  ["r", "Rename tab", "tab.rename", () => ({ id: focused()?.tab })],
  ["shift-r", "Rename space", "space.rename", () => ({ id: focused()?.space })],
  ["shift-o", "Rename pane", "pane.rename", () => ({ pane: focused()?.pane ?? undefined })],
  ["k", "Close tab", "tab.close", () => ({ id: focused()?.tab })],
  ["shift-k", "Close space", "space.close", () => ({ id: focused()?.space })],
  ["shift-c", "New space", "space.new", () => ({})],
  ["d", "Detach (close window)", "window.close", () => ({})],
  ["ctrl-a", "Send ctrl-a", "terminal.send_key", () => ({ keys: "ctrl-a" })],
];

function chord(e) {
  const m = e.modifiers ?? {};
  const key = String(e.key ?? "").toLowerCase();
  return [m.control && "ctrl", m.alt && "alt", m.shift && "shift", key].filter(Boolean).join("-");
}

export default class Prefix extends View {
  init(_props, cx) {
    this.handle = cx.focus_handle();
    this.handle.focus();
  }

  close() {
    closeOverlay(props().overlay);
  }

  key(e, cx) {
    // Ignore bare modifier presses (holding shift before the letter).
    if (["shift", "control", "alt", "platform", "function"].includes(e.key)) return;
    cx.stop_propagation();
    const b = BINDINGS.find(([k]) => k === chord(e));
    // Gather args (focused target) before closing, then close so a rename prompt gets the keyboard.
    const args = b ? Object.fromEntries(Object.entries(b[3]()).filter(([, v]) => v != null)) : null;
    this.close();
    if (b) run(b[2], args);
  }

  render() {
    const t = theme();
    const row = ([k, label]) =>
      h_flex().gap(10).items_center()
        .child(div().w(64).text_color(t.accent).font_medium().child(k))
        .child(div().text_color(t.foreground).child(label));
    return v_flex()
      .id("prefix")
      .track_focus(this.handle)
      .on_key_down((e, cx) => this.key(e, cx))
      .size_full()
      .p(14)
      .gap(5)
      .bg(t.popover)
      .text_size(12.5)
      .child(h_flex().pb(4).child(div().flex_1().text_size(13).font_semibold().text_color(t.foreground).child("ctrl-a …")).child(div().text_size(11).text_color(t.dim).child("Esc")))
      .children(BINDINGS.map(row));
  }
}
