.PHONY: deps lint validate package

deps:
	python3 -m pip install --upgrade ansible-core ansible-lint yamllint pyyaml
	ansible-galaxy collection install -r requirements.yml

lint:
	yamllint .
	ansible-lint

validate:
	./scripts/validate-inventory.py inventory/example/hosts.yml

package:
	cd .. && zip -r netbox-ha-ansible.zip netbox-ha-ansible -x 'netbox-ha-ansible/.git/*' 'netbox-ha-ansible/.venv/*'
