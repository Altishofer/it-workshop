#!/usr/bin/env bash
# Ship a new image to an ECS service: copy its current task definition with the new
# image, register it, roll the service and wait until the new copies are healthy.
#   .github/scripts/roll-ecs.sh CLUSTER SERVICE IMAGE
set -euo pipefail
cluster="$1" service="$2" image="$3"

current=$(aws ecs describe-services --cluster "$cluster" --services "$service" \
  --query 'services[0].taskDefinition' --output text)
aws ecs describe-task-definition --task-definition "$current" --query taskDefinition \
  | jq --arg image "$image" '
      .containerDefinitions[0].image = $image
      | {family, executionRoleArn, taskRoleArn, networkMode, containerDefinitions, volumes,
         placementConstraints, requiresCompatibilities, cpu, memory, runtimePlatform}
      | with_entries(select(.value != null))' > task-definition.json

new=$(aws ecs register-task-definition --cli-input-json file://task-definition.json \
  --query taskDefinition.taskDefinitionArn --output text)
echo "Registered $new"

aws ecs update-service --cluster "$cluster" --service "$service" --task-definition "$new" >/dev/null
echo "Rolling $service, waiting until the new copies are healthy..."
aws ecs wait services-stable --cluster "$cluster" --services "$service"

# If the new version never became healthy, ECS rolled back to the old one: that is a failure.
running=$(aws ecs describe-services --cluster "$cluster" --services "$service" \
  --query 'services[0].taskDefinition' --output text)
if [[ "$running" != "$new" ]]; then
  echo "The new version did not become healthy; ECS rolled back to $running." >&2
  exit 1
fi
echo "Shipped $image"
