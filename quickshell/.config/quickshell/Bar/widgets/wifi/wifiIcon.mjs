export function iconFor(kind, strength, limited) {
  switch (kind) {
    case "wifi":
      if (limited) {
        return "󰤩"
      }
      return strength >= 60
        ? "󰤨"
        : strength >= 50
          ? "󰤥"
          : strength >= 40
            ? "󰤢"
            : strength >= 15
              ? "󰤟"
              : "󰤯"
    case "ethernet":
      if (limited) {
        return "󰈂"
      }
      return "󰈀"
    case "none":
    default:
      return "󰤮";
  }
}
