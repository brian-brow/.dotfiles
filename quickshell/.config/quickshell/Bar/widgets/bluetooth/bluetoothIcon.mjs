export function iconFor(present, powered, connected) {
  if (!present) return "";
  if (!powered) return "󰂲";
  if (connected) return "󰂱";
  return "󰂯";
}
