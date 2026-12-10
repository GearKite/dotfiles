{ pkgs }:

pkgs.writeShellApplication {
  name = "next-event";

  runtimeInputs = [
    pkgs.khal
    pkgs.coreutils
    pkgs.gnused
    pkgs.jq
  ];

  text = ''
    while true; do
      event="$(
        khal list \
          --format '__ALLDAY__{all-day}|{start-time} - {end-time} {title}' \
          --day-format "" \
          now 16h 2>/dev/null |
          sed -E \
            -e '/^[[:space:]]*$/d' \
            -e 's/([0-9]{2}:[0-9]{2}):[0-9]{2}/\1/g' |
          awk -F '|' 'tolower($1) !~ /true$/ {
            sub(/^[^|]*\|/, "")
            print
            exit
          }' || true
      )"

      jq -cn --arg text "$event" '{text: $text, alt: ""}'
      sleep 30
    done
  '';

}
