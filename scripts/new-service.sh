#!/usr/bin/env bash
set -euo pipefail

NAME="${1:?Usage: ./scripts/new-service.sh <service-name>}"

cp chart/values.yaml "chart/values-${NAME}.yaml"
sed -i '' "s/appName: expense-app/appName: ${NAME}/" "chart/values-${NAME}.yaml"

cat > "k8s/app-${NAME}.yaml" <<EOF
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
	name: ${NAME}
	namespace: argocd
spec:
	project: default
	source:
		repoURL: https://github.com/hadyatotakhail08-web/expense-tracker.git
		targetRevision: main
		path: chart
		helm:
			valueFiles:
				- values-${NAME}.yaml
	destination:
		server: https://kubernetes.default.svc
		namespace: default
	syncPolicy:
		automated:
			prune: true
			selfHeal: true
EOF

echo "✅ ${NAME} scaffolded."
echo "Next steps:"
echo "  1. Edit chart/values-${NAME}.yaml (image repo, ingress host, port)"
echo "  2. git add chart/ k8s/ && git commit -m 'Add ${NAME}' && git push"
echo "  3. ArgoCD picks it up within ~3 minutes"
