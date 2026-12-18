# sre-task-1

SRE challenge, all three parts as code.

- `rdicidr/` React app
- `.github/workflows/ci.yml` CI on every pull request (install, lint, prettier, test, build)
- `terraform/` GCS bucket website for the app
- `jmeter/` load test for the home page
- `terraform-monitoring/` network, firewall and two VMs for Prometheus and Node Exporter
- `vm/` config copied to the Prometheus VM (scrape jobs, localhost binding, NGINX basic auth proxy)
CI runs on every PR to main,
