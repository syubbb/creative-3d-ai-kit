.PHONY: install install-minimal install-full update check clean

install:
	bash install.sh --profile default

install-minimal:
	bash install.sh --profile minimal

install-full:
	bash install.sh --profile full

update:
	bash install.sh --profile default --update

check:
	bash scripts/doctor.sh

clean:
	rm -rf vendor node_modules .venv
