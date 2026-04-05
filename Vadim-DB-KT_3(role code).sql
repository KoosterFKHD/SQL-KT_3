do $$
begin
	-- Роль архитектора БД (полный доступ к структуре)
	if not exists (select 1 from pg_roles where rolname = 'rl_architect') then
		create role rl_architect;
	end if;
	
	-- Роль администратора (полный доступ ко всем таблицам)
	if not exists (select 1 from pg_roles where rolname = 'rl_administrator') then
		create role rl_administrator;
	end if;
	
	-- Роль библиотекаря (работа с читателями и расписанием)
	if not exists (select 1 from pg_roles where rolname = 'rl_librarian') then
		create role rl_librarian;
	end if;
	
	-- Роль менеджера читательских групп (управление группами)
	if not exists (select 1 from pg_roles where rolname = 'rl_group_manager') then
		create role rl_group_manager;
	end if;
	
	-- Роль читателя (доступ только к своим данным)
	if not exists (select 1 from pg_roles where rolname = 'rl_reader') then
		create role rl_reader;
	end if;
	
	-- Роль автора (сотрудник, который пишет книги)
	if not exists (select 1 from pg_roles where rolname = 'rl_author') then
		create role rl_author;
	end if;
	
	-- Роль сотрудника отдела (базовый доступ)
	if not exists (select 1 from pg_roles where rolname = 'rl_employee') then
		create role rl_employee;
	end if;
end;
$$;