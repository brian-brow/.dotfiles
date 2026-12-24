// Battery glyphs for each 10% band, from empty to full (Omarchy's set).
const onBattery = ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"];
const pluggedIn = ["󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"];

export function iconFor(present, fraction, plugged, full) {
  if (!present) return "";
  if (full) return "󰂅";

  const index = Math.max(0, Math.min(9, Math.floor(fraction * 10)));
  return plugged ? pluggedIn[index] : onBattery[index];
}
