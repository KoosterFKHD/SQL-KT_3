create or replace procedure Library_Structure_Create ()
language plpgsql

as $$
	begin 
		-- Отделы библиотеки
		create table if not exists Library_Department
		(
			ID_Lib_Department serial not null constraint PK_Library_Department primary key,
			Name_Department Varchar(100) not null 
		);
		create index if not exists index_ID_Lib_Department on Library_Department (ID_Lib_Department);
		create index if not exists index_Name_Department on Library_Department (Name_Department);

		-- Жанры книг
		create table if not exists Genre
		(	
			ID_Genre Serial not null constraint PK_Genre primary key,
			Name_Genre Varchar(50) not null
		);
		create index if not exists index_ID_Genre on Genre (ID_Genre);
		create index if not exists index_Name_Genre on Genre (Name_Genre);

		-- Книги
		create table if not exists Book
		(
			ID_Book Serial not null constraint PK_Book primary key,
			ISBN Varchar(10) not null, 
			Title Varchar(100) not null
		);
		create index if not exists index_ID_Book on Book (ID_Book);
		create index if not exists index_ISBN_Title on Book (ISBN, Title);

		-- Профили пользователей
		create table if not exists User_Profile
		(
			UP_Login Varchar(36) not null constraint PK_User_Profile primary key,
			UP_Password Varchar(36) not null,
			U_Surname Varchar(50) not null,
			U_Name Varchar(50) not null,
			U_Patronymic Varchar(50) null
		);
		create index if not exists index_UP_Login_Password on User_Profile (UP_Login, UP_Password);
		create index if not exists index_U_Surname_Name_Patronymic on User_Profile (U_Surname, U_Name, U_Patronymic);

		-- Секции библиотеки
		create table if not exists Library_Section
		(
			ID_Section Serial not null constraint PK_Library_Section primary key,
			Name_Section Varchar(50) not null
		);
		create index if not exists index_ID_Section on Library_Section (ID_Section);
		create index if not exists index_Name_Section on Library_Section (Name_Section);

		-- Помещения/Комнаты
		create table if not exists Library_Room
		(
			ID_Room Serial not null constraint PK_Library_Room primary key,
			Room_Number Varchar(7) not null
		);
		create index if not exists index_ID_Room on Library_Room (ID_Room);
		create index if not exists index_Room_Number on Library_Room (Room_Number);

		-- Роли сотрудников
		create table if not exists Employee_Role
		(
			ID_Employee_Role Serial not null constraint PK_Employee_Role primary key,
			Name_Role Varchar(50) not null,
			Department_ID Int not null references Library_Department (ID_Lib_Department)
		);
		create index if not exists index_ID_Employee_Role on Employee_Role (ID_Employee_Role);
		create index if not exists index_Name_Role on Employee_Role (Name_Role);

		-- Учет рабочего времени
		create table if not exists Work_Time
		(
			ID_Work_Time Serial not null constraint PK_Work_Time primary key,
			Week_Number Int not null,
			Hours_Work Decimal(5,2) not null,
			Employee_Role_ID Int not null references Employee_Role (ID_Employee_Role)
		);
		create index if not exists index_ID_Work_Time on Work_Time (ID_Work_Time);

		-- Читательские группы
		create table if not exists Reader_Group
		(
			ID_Reader_Group Serial not null constraint PK_Reader_Group primary key,
			Group_Name Varchar(10) not null,
			Date_Created Date not null,
			Work_Time_ID Int not null references Work_Time (ID_Work_Time)
		);
		create index if not exists index_ID_Reader_Group on Reader_Group (ID_Reader_Group);
		create index if not exists index_Group_Name on Reader_Group (Group_Name);
		create index if not exists index_Date_Created on Reader_Group (Date_Created);

		-- Читатели
		create table if not exists Reader
		(
			Login_Reader Varchar(36) not null constraint PK_Reader primary key 
				references User_Profile (UP_Login) on update cascade on delete cascade,
			Library_Card_Number Varchar(13) not null
		);
		create index if not exists index_Login_Reader on Reader (Login_Reader);
		create index if not exists index_Library_Card_Number on Reader (Library_Card_Number);

		-- Сотрудники
		create table if not exists Employee
		(
			Employee_Login Varchar(36) not null constraint PK_Employee primary key
				references User_Profile (UP_Login) on update cascade on delete cascade,
			Personnel_File_Number Varchar(13) not null
		);
		create index if not exists index_Employee_Login on Employee (Employee_Login);
		create index if not exists index_Personnel_File_Number on Employee (Personnel_File_Number);

		-- Книги в наличии (связь с рабочим временем)
		create table if not exists Available_Book
		(
			ID_Available_Book Serial not null constraint PK_Available_Book primary key,
			Copy_Number Int not null,
			Shelf_Number Int not null,
			Work_Time_ID Int not null references Work_Time (ID_Work_Time),
			Book_ID Int not null references Book (ID_Book)
		);
		create index if not exists index_ID_Available_Book on Available_Book(ID_Available_Book);
		create index if not exists index_Copy_Number on Available_Book (Copy_Number);
		create index if not exists index_Shelf_Number on Available_Book (Shelf_Number);

		-- Состав читательских групп
		create table if not exists Group_Members
		(
			ID_Group_Member Serial not null constraint PK_Group_Members primary key,
			Reader_Group_ID Int not null references Reader_Group (ID_Reader_Group),
			Reader_Login Varchar(36) not null references Reader (Login_Reader) on update cascade on delete cascade
		);
		create index if not exists index_ID_Group_Member on Group_Members (ID_Group_Member);

		-- Расположение комнат по секциям
		create table if not exists Room_Section
		(
			ID_Room_Section Serial not null constraint PK_Room_Section primary key,
			Section_ID Int not null references Library_Section (ID_Section),
			Room_ID Int not null references Library_Room (ID_Room)
		);
		create index if not exists index_ID_Room_Section on Room_Section (ID_Room_Section);

		-- Авторы (связь сотрудников с отделами и жанрами)
		create table if not exists Author
		(
			ID_Author Serial not null constraint PK_Author primary key,
			Department_ID Int not null references Library_Department (ID_Lib_Department),
			Genre_ID Int not null references Genre (ID_Genre),
			Login_Employee Varchar(36) not null references Employee (Employee_Login) on update cascade on delete cascade
		);
		create index if not exists index_ID_Author on Author (ID_Author);

		-- Нагрузка/Занятия
		create table if not exists Work_Load
		(
			ID_Work_Load Serial not null constraint PK_Work_Load primary key,
			Hours_Work_Load Decimal(5,1) not null,
			Reader_Group_ID Int references Reader_Group (ID_Reader_Group),
			Available_Book_ID Int references Available_Book (ID_Available_Book),
			Author_ID Int references Author (ID_Author)
		);
		create index if not exists index_ID_Work_Load on Work_Load (ID_Work_Load);

		-- Расписание мероприятий
		create table if not exists Event_Schedule
		(
			ID_Event_Schedule Serial not null constraint PK_Event_Schedule primary key,
			Date_Event Varchar(11) not null,
			Time_Slot Int not null,
			Duration_Hours Int not null,
			Work_Load_ID Int not null references Work_Load (ID_Work_Load),
			Room_Section_ID Int not null references Room_Section (ID_Room_Section)
		);
		create index if not exists index_ID_Event_Schedule on Event_Schedule (ID_Event_Schedule);
		create index if not exists index_Date_Event on Event_Schedule (Date_Event);
		create index if not exists index_Time_Slot on Event_Schedule (Time_Slot);

		-- Права доступа для ролей
		grant select, insert, update on Library_Department to rl_architect;
		grant usage, select on sequence library_department_id_lib_department_seq to rl_architect;
		
		grant select, insert, update on Employee_Role to rl_architect;
		grant usage, select on sequence employee_role_id_employee_role_seq to rl_architect;
		
		grant select on Genre to rl_architect;
		grant select on Reader_Group to rl_architect;
		grant select on Reader to rl_architect;
		grant select on Group_Members to rl_architect;
		grant select on Room_Section to rl_architect;
		grant select on Author to rl_architect;
		grant select on Event_Schedule to rl_architect;
		
		grant select, insert, update, delete on Book to rl_architect;
		grant usage, select on sequence book_id_book_seq to rl_architect;
		
		grant select, insert, update, delete on Work_Time to rl_architect;
		grant usage, select on sequence work_time_id_work_time_seq to rl_architect;
		
		grant select, insert, update, delete on Available_Book to rl_architect;
		grant usage, select on sequence available_book_id_available_book_seq to rl_architect;
		
		grant select, insert, update, delete on Work_Load to rl_architect;
		grant usage, select on sequence work_load_id_work_load_seq to rl_architect;
		
		-- Права для библиотекаря
		grant select, update on User_Profile to rl_librarian;
		grant select on Reader to rl_librarian;
		grant select on Event_Schedule to rl_librarian;
		
		-- Права для читателя
		grant select, update on User_Profile to rl_reader;
		grant select, update on Reader to rl_reader;
		grant select on Event_Schedule to rl_reader;

		-- Права для автора
		grant select, insert, update, delete on Book to rl_author;
		grant usage, select on sequence book_id_book_seq to rl_author;
		grant select on Author to rl_author;
		grant select on Available_Book to rl_author;

		-- Права для сотрудника
		grant select, insert, update, delete on User_Profile to rl_employee;
		
		-- Права для менеджера читательских групп
		grant select, update on User_Profile to rl_group_manager;
		grant select, insert, update, delete on Reader_Group to rl_group_manager;
		grant usage, select on sequence reader_group_id_reader_group_seq to rl_group_manager;
		grant select, insert, update, delete on Reader to rl_group_manager;
		grant select, insert, update, delete on Group_Members to rl_group_manager;
		grant usage, select on sequence group_members_id_group_member_seq to rl_group_manager;
		grant select, insert, update, delete on Event_Schedule to rl_group_manager;
		grant usage, select on sequence event_schedule_id_event_schedule_seq to rl_group_manager;
		
		-- Права для администратора
		grant select, insert, update, delete on Library_Department to rl_administrator;
		grant usage, select on sequence library_department_id_lib_department_seq to rl_administrator;
		grant select, insert, update, delete on Genre to rl_administrator;
		grant usage, select on sequence genre_id_genre_seq to rl_administrator;
		grant select, insert, update, delete on Library_Section to rl_administrator;
		grant usage, select on sequence library_section_id_section_seq to rl_administrator;
		grant select, insert, update, delete on Library_Room to rl_administrator;
		grant usage, select on sequence library_room_id_room_seq to rl_administrator;
		grant select, insert, update, delete on Employee_Role to rl_administrator;
		grant usage, select on sequence employee_role_id_employee_role_seq to rl_administrator;
		grant select, insert, update, delete on Reader to rl_administrator;
		grant select, insert, update, delete on Employee to rl_administrator;
		grant select, insert, update, delete on Room_Section to rl_administrator;
		grant usage, select on sequence room_section_id_room_section_seq to rl_administrator;
		grant select, insert, update, delete on Author to rl_administrator;
		grant usage, select on sequence author_id_author_seq to rl_administrator;
		grant select, insert, update, delete on Event_Schedule to rl_administrator;
		grant usage, select on sequence event_schedule_id_event_schedule_seq to rl_administrator;
		grant select, insert, delete on User_Profile to rl_administrator;
	end;
$$;