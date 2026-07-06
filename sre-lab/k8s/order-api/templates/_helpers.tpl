{{- define "order-api.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "order-api.fullname" -}}
{{- printf "%s" (include "order-api.name" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "order-api.labels" -}}
app.kubernetes.io/name: {{ include "order-api.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "order-api.postgresHost" -}}
{{- printf "%s-postgres" (include "order-api.fullname" .) }}
{{- end }}
