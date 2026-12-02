FORCE:



open_db: FORCE
	@ sudo -u postgres psql -d dhcp_store

create_db: FORCE
	sudo -u postgres psql -d postgres -c "CREATE DATABASE dhcp_store;"
	sudo -u postgres psql -d dhcp_store -c "CREATE SCHEMA IF NOT EXISTS dhcp_store; SET search_path TO dhcp_store, public;"

drop_db: FORCE
	sudo -u postgres psql -d postgres -c "DROP DATABASE IF EXISTS dhcp_store WITH (FORCE);"

create_tables: FORCE
	sudo -u postgres psql -d dhcp_store -f database/ddl/catalog.sql
	sudo -u postgres psql -d dhcp_store -f database/ddl/inventory.sql
	sudo -u postgres psql -d dhcp_store -f database/ddl/orders_and_configs.sql
	sudo -u postgres psql -d dhcp_store -f database/ddl/sales_and_requests.sql
	sudo -u postgres psql -d dhcp_store -f database/ddl/build_and_tests.sql

add_start_data: FORCE
	sudo -u postgres psql -d dhcp_store -f database/init/start_data.sql

generate_test_data: FORCE
	python3 scripts/fill_database_test_data.py
	sudo -u postgres psql -d dhcp_store -f database/init/generated_test_data.sql

pipeline: drop_db
	@ make create_db
	@ make create_tables
	@ make add_start_data

pipeline_test: pipeline
	@ make generate_test_data
	
query_1: FORCE
	sudo -u postgres psql -d dhcp_store -f database/queries/1_lab_query.sql
query_2: FORCE
	sudo -u postgres psql -d dhcp_store -f database/queries/2_lab_query.sql
query_3: FORCE
	sudo -u postgres psql -d dhcp_store -f database/queries/3_lab_query.sql
query_4: FORCE
	sudo -u postgres psql -d dhcp_store -f database/queries/4_lab_query.sql
query_5: FORCE
	sudo -u postgres psql -d dhcp_store -f database/queries/5_lab_query.sql


trigger_1: FORCE
	sudo -u postgres psql -d dhcp_store -f database/triggers/1_trigger.sql

trigger_2: FORCE
	sudo -u postgres psql -d dhcp_store -f database/triggers/2_trigger.sql


check_trigger_1: FORCE
	sudo -u postgres psql -d dhcp_store -f database/tests/bad_query_for_1_trigger_check.sql

check_trigger_2: FORCE
	sudo -u postgres psql -d dhcp_store -f database/tests/bad_query_for_2_trigger_check.sql

procedure_1: FORCE
	sudo -u postgres psql -d dhcp_store -f database/procedures/1_procedure.sql

procedure_2: FORCE
	sudo -u postgres psql -d dhcp_store -f database/procedures/2_procedure.sql

check_procedure_1: FORCE
	sudo -u postgres psql -d dhcp_store -f database/tests/test_for_1_procedure.sql

check_procedure_2: FORCE
	sudo -u postgres psql -d dhcp_store -f database/tests/test_for_2_procedure.sql