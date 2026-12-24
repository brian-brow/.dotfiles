export function iconFor(kind, value) {
  if (kind === "volume-muted") return "";

  if (kind === "volume") {
    if (value > 66) return "";
    if (value > 33) return "";
    return "";
  }

  if (kind === "brightness") return "󰍹";

  return "X";
}
