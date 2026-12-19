#!/usr/bin/env bash
# Waybar Bluetooth status. Replaces the built-in module, which can't show device type.
# `alt` picks the icon in config.jsonc; Type/Battery rows are left out if not reported.

# --auto-start=no: polling must not start a stopped bluetoothd
json=$(timeout 2 busctl --auto-start=no --json=short call org.bluez / \
	org.freedesktop.DBus.ObjectManager GetManagedObjects 2>/dev/null)

jq -c '
def type_name:
	{"audio-card": "Speaker", "input-gaming": "Game controller"}[.]
	// (sub("^(audio|input)-"; "") | gsub("-"; " ") | (.[:1] | ascii_upcase) + .[1:]);

[.data[0][]?] as $objs
| [$objs[]["org.bluez.Adapter1"] // empty | .Powered.data] as $adapters
| [$objs[] | select(."org.bluez.Device1".Connected.data)
	| ."org.bluez.Device1" as $d
	| ."org.bluez.Battery1".Percentage.data as $battery
	| [ "<b>\($d.Alias.data | @html)</b>",
		($d.Icon.data // empty | "Type: \(type_name | @html)"),
		($battery // empty | "Battery: \(.)%"),
		"MAC: \($d.Address.data)" ]
	| join("\n")] as $connected
| if $adapters == [] then {alt: "off", tooltip: "Bluetooth: no controller"}
	elif ($adapters | any | not) then {alt: "off", tooltip: "Bluetooth: off"}
	elif $connected == [] then {alt: "on", tooltip: "Bluetooth: on"}
	else {alt: "connected", tooltip: ($connected | join("\n\n"))} end
| . + {text: .alt, class: .alt}
' <<<"${json:-"{}"}"
