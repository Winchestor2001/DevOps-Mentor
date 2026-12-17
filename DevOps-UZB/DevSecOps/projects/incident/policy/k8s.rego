package main

import rego.v1

# 1) :latest yoki tagsiz image taqiqlangan
deny contains msg if {
	input.kind == "Deployment"
	some c in input.spec.template.spec.containers
	not contains(c.image, ":")
	msg := sprintf("konteyner %s: image tag yo'q (latest)", [c.name])
}

deny contains msg if {
	input.kind == "Deployment"
	some c in input.spec.template.spec.containers
	endswith(c.image, ":latest")
	msg := sprintf("konteyner %s: :latest tag taqiqlangan", [c.name])
}

# 2) har konteynerda resources.limits bo'lsin
deny contains msg if {
	input.kind == "Deployment"
	some c in input.spec.template.spec.containers
	not c.resources.limits
	msg := sprintf("konteyner %s: resources.limits yo'q", [c.name])
}

# 3) Deployment da metadata.labels.team bo'lsin
deny contains msg if {
	input.kind == "Deployment"
	not input.metadata.labels.team
	msg := "Deployment da metadata.labels.team yo'q"
}

# 4) konteyner root bilan ishlamasin
deny contains msg if {
	input.kind == "Deployment"
	some c in input.spec.template.spec.containers
	not c.securityContext.runAsNonRoot == true
	msg := sprintf("konteyner %s: securityContext.runAsNonRoot: true bo'lishi kerak", [c.name])
}
