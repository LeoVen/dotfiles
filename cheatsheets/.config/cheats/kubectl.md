# kubectl

All commands have omitted `--context` or `--namespace`.

## Basics

---

Be as specific as possible as to where to run the command by specifying both the context and the namespace:

    $ kubectl --context <ctx-name> -n <namespace-name> MY_COMMAND...

## Pods

---

Check why a Pod terminated:

    $ kubectl get pod <pod-id> -o jsonpath='{.status.containerStatuses[0].lastState.terminated}' | jq

---

Filter and transform each log line from all pods in a deployment:

    $ kubectl logs deploy/my-deployment --all-containers=true -f | sed -u -n '/ERROR/p' | jq --unbuffered -c '{ts: .timestamp, method: .span.method, uri: .span.uri}'

*NOTE*: use `sed -u` and `jq --unbuffered` to not buffer the output

---

Last reason for why pod terminated

    $ kubectl get pod <pod-id> -o jsonpath='{.status.containerStatuses[0].lastState.terminated}' | jq

---

## Cronjobs

---

Run all cronjobs

    $ kubectl get cronjob -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | xargs -I {} kubectl create job --from=cronjob/{} {}-manual-$(date +%s)

---

## Exec

---

Execute a command that takes a file as input, but this file is in your local workstation:

    kubectl exec -i deploy/my-deployment -- my-command subcommand --file /dev/stdin < ./path/to/file.md
    # or pipe it:
    cat ./path/to/file.md | kubectl exec -i deploy/my-deployment -- my-command subcommand --file /dev/stdin

*NOTE*: the use of `-i` and `/dev/stdin`.

---

## Resources

---

List total CPU and Memory Requests and Limits by deployment:

    $ kubectl get deploy -o custom-columns='NAME:.metadata.name,REPLICAS:.spec.replicas,CPU_REQ:.spec.template.spec.containers[*].resources.requests.cpu,CPU_LIM:.spec.template.spec.containers[*].resources.limits.cpu,MEM_REQ:.spec.template.spec.containers[*].resources.requests.memory,MEM_LIM:.spec.template.spec.containers[*].resources.limits.memory'

---

Edit resource using `EDITOR` or `KUBE_EDITOR`:

    $ kubectl edit <resource>

*NOTE*: You can edit the yaml configuration of any resource.

---

