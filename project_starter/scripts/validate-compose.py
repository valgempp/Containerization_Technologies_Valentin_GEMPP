import json
import sys

with open(sys.argv[1]) as f:
    config = json.load(f)

services = config["services"]

for name in ("delivery-api", "postgres"):
    assert not services[name].get("ports"), name

for name in ("delivery-api", "proxy"):
    service = services[name]
    assert service.get("read_only"), name
    assert "ALL" in service.get("cap_drop", []), name
    assert any(
        "no-new-privileges" in value
        for value in service.get("security_opt", [])
    ), name
    assert not service.get("privileged"), name

ports = services["proxy"]["ports"]
assert len(ports) == 1
assert ports[0]["host_ip"] == "127.0.0.1"
assert str(ports[0]["published"]) == "8080"

assert config["networks"]["data"]["internal"]

for service in services.values():
    for volume in service.get("volumes", []):
        assert volume.get("source") != "/var/run/docker.sock"

print("PASS: Compose security validation")
