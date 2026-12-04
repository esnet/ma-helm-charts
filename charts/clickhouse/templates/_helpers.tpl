{{/*
Recursively flatten a settings profile map into the Altinity operator's
slash-path notation, e.g.:
  readonly:
    readonly: 1
    constraints:
      max_execution_time:
        changeable_in_readonly: 1
becomes:
  readonly/readonly: "1"
  readonly/constraints/max_execution_time/changeable_in_readonly: "1"

This lets config.ch.profiles express any ClickHouse profile setting and
constraint (min/max/readonly/changeable_in_readonly/disallowed), not just
the readonly/max_memory_usage shorthand fields the chart originally
supported. A nil leaf (e.g. an override setting a field to null) is
skipped rather than rendered, matching the nil-safety used elsewhere in
this chart.
*/}}
{{- define "clickhouse.profileSettings" -}}
{{- $prefix := .prefix -}}
{{- range $key, $value := .settings }}
{{- if kindIs "map" $value }}
{{- include "clickhouse.profileSettings" (dict "prefix" (printf "%s/%s" $prefix $key) "settings" $value) }}
{{- else if not (kindIs "invalid" $value) }}
{{ $prefix }}/{{ $key }}: {{ $value | quote }}
{{- end }}
{{- end }}
{{- end }}
