# Session 15: Build, Test, Scan with Jenkins

This is a separate repository starter for the FastAPI inference example. It does not alter your previous FastAPI project. `predict(x)` returns `x * 2`; that is a teaching placeholder, not a trained model. The pipeline builds once, tests that image, and scans that same image. No publish or deployment stage is included yet.

## Prerequisites

- Jenkins from the companion `jenkins-lab` is configured and running.
- docker-agent is online, has label `docker`, one executor, Docker CLI/Buildx/Compose/Git, and access to the shared engine. The controller built-in node has zero executors.
- Internet access is available for Git checkout, base images, Python packages, the Trivy image, and vulnerability database updates. Do the first downloads and trial run before class.
- The source is stored in a Git repository accessible to this Jenkins installation. An extracted ZIP alone is not a Git checkout.

## Put this starter in Git

Use a separate empty GitHub repository (for example `session15-jenkins-inference`) to avoid changing previous labs or triggering their existing GitHub Actions publish workflows. An instructor can use a public repository containing only these nonsensitive class files. If you use a private repo, configure an appropriate repository-read credential in Jenkins; do not put its value in the Jenkinsfile or remote URL.

For a new, empty GitHub repository, open this extracted folder in VS Code and run:

```sh
git init -b main
git add .
git commit -m "Add Jenkins build test scan lab"
git remote add origin https://github.com/YOUR_USERNAME/session15-jenkins-inference.git
git push -u origin main
```

Replace YOUR_USERNAME and the repository name with your actual empty repository. These commands assume you already have Git identity and GitHub authentication configured. Use your normal Git authentication method; account passwords are not GitHub HTTPS Git credentials. Do not run these initialization commands in an existing unrelated repository. There is no `.github/workflows` folder in this starter.

## Configure Jenkins to read the file from SCM

1. New Item > `inference-ci` > Pipeline > OK.
2. Pipeline > Definition: Pipeline script from SCM.
3. SCM: Git.
4. Repository URL: the HTTPS URL of your class repository. For a public repository, no checkout credential is needed. For a private one, select your repository-read credential.
5. Branch Specifier: `*/main` (or the actual branch if different).
6. Script Path: `Jenkinsfile`, with that capitalization.
7. Save > Build Now > open the build's Console Output.

Declarative Pipeline's normal SCM checkout supplies the source to the agent workspace. The job must retrieve this repository; pasting the Jenkinsfile into a blank UI job without a checkout will not provide ci/ or Dockerfile. This is a regular single-branch Pipeline job; a future `when { branch 'main' }` example requires multibranch context or an appropriately adapted condition.

## Read the pipeline

- `pipeline`: the Declarative definition.
- `agent { label 'docker' }`: allocate the configured build agent/workspace for these stages.
- `options`: total execution timeout after agent allocation and no concurrent runs of this job.
- `stages`: these three sequential phases.
- `stage`: a named phase with status in Jenkins.
- `steps`: actions to perform.
- `sh`: execute a shell command on the Linux agent. A nonzero exit normally fails this pipeline and skips later ordinary stages.

The shell scripts keep the Jenkinsfile short and share the actual build/test logic with other automation tools. Shell scripts use `set -eu` so failures are propagated. The scripts are invoked using `sh`, so a ZIP's executable-bit handling is not a prerequisite.

`ci/common.sh` derives a distinct resource suffix from JOB_NAME and BUILD_NUMBER, avoiding collisions between different runs of this local controller. `ci/build.sh` labels the image with the actual Git revision and prints its image name and commit. The run-derived tag is a teaching convenience, not an immutable digest or complete artifact provenance. Base image tags and transitive dependencies remain mutable; direct Python versions alone are not a full lockfile.

## What Test actually does

The unit tests are passed through stdin into a temporary container running the built image. They check explicit prediction examples and the health response. Then a uniquely named API container starts, without a published host port. `docker exec` runs the HTTP smoke test inside it: health readiness, expected predictions, and HTTP 422 for missing/invalid input. This avoids assuming that localhost in the Jenkins agent reaches another container.

The Test shell's trap removes only this build's API container and preserves a failed exit status. On failure it also prints container logs when available. No broad stop-all/prune command is used. Workspaces inside an agent's volume are not automatically valid host bind-mount paths for sibling containers, so this lab sends tests over stdin.

## What Scan actually does

The supplied agent does not have a bare `trivy` executable. Scan starts `aquasec/trivy:0.77.0`, connects it to the same Docker Engine, and scans the specific built image using `--image-src docker`. Only vulnerability scanning is selected; HIGH or CRITICAL findings cause exit 1. Cache volume: `s15-jenkins-trivy-cache` (left in place to reuse downloaded databases). Scanner operational failures also fail the stage; read the report/log to distinguish policy findings from connectivity or scanner errors.

The scanner's socket mount is read-only at the filesystem level; it does not restrict Docker API methods. This is the same broad engine access already granted to the trusted class agent. Do not run untrusted pull requests in this setup. The cache is shared by this agent; revisit cache concurrency and trust boundaries before adding parallel agents/executors.

Warm the scanner image/database before class from your host terminal:

```sh
docker pull aquasec/trivy:0.77.0
docker volume create s15-jenkins-trivy-cache
docker run --rm \
  --mount type=volume,source=s15-jenkins-trivy-cache,target=/root/.cache/trivy \
  aquasec/trivy:0.77.0 image --download-db-only
```

Expected normal progression: Build passes, Test passes, then Scan produces its real verdict. A green overall build is not guaranteed: findings change with the base image, resolved packages, and vulnerability data. Investigate actual findings and remediate as appropriate. Do not remove the gate, hide failures with `|| true`, or mark findings ignored just to obtain a green screenshot. No publication occurs in this lab.

## Deliberate red/green demonstration

1. Run the unchanged pipeline once and inspect the result of each stage.
2. In app.py change only `x * 2` to `x * 3`.
3. `git add app.py`, `git commit -m "Demonstrate prediction regression"`, `git push`.
4. Click Build Now (no automatic trigger has been configured yet).
5. Build should pass; Test should fail at the explicit prediction expectation; Scan should be skipped because of the earlier failure.
6. Restore `x * 2`, commit and push the correction, and build again.
7. Test should pass again; Scan can still fail if its policy finds HIGH/CRITICAL vulnerabilities. Functional correctness and vulnerability policy are separate checks.

## Retained resources

Temporary test/scanner containers are removed by the scripts, including most ordinary failure paths. A lost agent/daemon or an abrupt machine shutdown can prevent traps from completing. Identify leftovers by the exact names printed in that build's logs before removing anything.

Built images are retained so they can be inspected and used in the later artifact/publish lessons. Remove only specific unneeded image tags once the exercise is finished; do not prune the shared engine or delete the Jenkins controller/agent volumes. Removing a Jenkins job does not automatically remove its Docker images or the scanner cache volume.

## Verification limits

Python files were syntax-checked, POSIX shell scripts were parsed with `sh -n`, fixture-based shell contract checks exercised stage naming/failure propagation/targeted cleanup, and ZIP contents were checked. No image was built or scanned, no real application tests or Jenkins pipeline ran, and no repository was created/pushed by the assistant. Current primary documentation was consulted for Jenkins syntax and Trivy image sources.

## References

- https://www.jenkins.io/doc/book/pipeline/jenkinsfile/
- https://www.jenkins.io/doc/book/pipeline/syntax/
- https://trivy.dev/docs/latest/target/container_image/
