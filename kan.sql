create database if not exists kan;
use kan;

create table if not exists property_types(
id int primary key auto_increment,
type_name varchar(50) NOT NULL UNIQUE
);
create table if not exists addresses (
id int primary key auto_increment,
region varchar(100) not null,
city varchar(100) not null,
street varchar(100) not null,
house varchar(20) not null
);
create table  if not exists employees (
id int primary key auto_increment,
full_name varchar(150) not null,
positon varchar (100) not null,
phone varchar(20),
email varchar(100)
);
create table if not exists properties (
id int primary key auto_increment,
cadastral_number varchar(30) not null unique,
type_id int,
address_id int,
apartment_number varchar(20),
area decimal(10,2) not null,
registration_date date,
status enum ('Зарегистрирован','На рассмотрении','Приостановлен','Снят с учёта'),
employee_id int
);
alter table properties add foreign KEY (type_id) references property_types(id);
alter table properties add foreign key (address_id) references addresses(id);
alter table properties add foreign key (employee_id) references employees(id);

create table if not exists owners ( 
id int primary key auto_increment,
full_name varchar (150) not null,
passport_number varchar(20) unique,
phone varchar(20)
);
create table if not exists ownership (
id int primary key auto_increment,
owner_id int,
property_id int,
share_percent decimal(5,2) not null,
ownership_date date not null
);
alter table ownership add foreign KEY (owner_id) references owners(id);
alter table ownership add foreign KEY (property_id) references properties(id);

INSERT INTO property_types (type_name) VALUES
('Квартира'),
('Частный дом'),
('Земельный участок'),
('Коммерческая недвижимость'),
('Дача'),
('Гараж');


INSERT INTO addresses (region, city, street, house) VALUES
('Московская область', 'Москва', 'Ленина', '15'),
('Ленинградская область', 'Санкт-Петербург', 'Невский проспект', '25'),
('Республика Татарстан', 'Казань', 'Баумана', '10'),
('Свердловская область', 'Екатеринбург', 'Мира', '42'),
('Краснодарский край', 'Краснодар', 'Красная', '18'),
('Новосибирская область', 'Новосибирск', 'Советская', '30');

INSERT INTO employees (full_name, positon, phone, email) VALUES
('Иванов Иван Иванович', 'Регистратор', '+79991112233', 'ivanov@mail.ru'),
('Петров Петр Сергеевич', 'Юрист', '+79992223344', 'petrov@mail.ru'),
('Сидоров Алексей Николаевич', 'Кадастровый инженер', '+79993334455', 'sidorov@mail.ru'),
('Смирнова Анна Викторовна', 'Менеджер', '+79994445566', 'smirnova@mail.ru'),
('Кузнецов Дмитрий Олегович', 'Начальник отдела', '+79995556677', 'kuznetsov@mail.ru'),
('Васильева Мария Андреевна', 'Регистратор', '+79996667788', 'vasileva@mail.ru');

INSERT INTO employees (full_name, positon, phone, email) VALUES
('Иванов Иван Иванович', 'Регистратор', '+79991112233', 'ivanov@mail.ru'),
('Петров Петр Сергеевич', 'Юрист', '+79992223344', 'petrov@mail.ru'),
('Сидоров Алексей Николаевич', 'Кадастровый инженер', '+79993334455', 'sidorov@mail.ru'),
('Смирнова Анна Викторовна', 'Менеджер', '+79994445566', 'smirnova@mail.ru'),
('Кузнецов Дмитрий Олегович', 'Начальник отдела', '+79995556677', 'kuznetsov@mail.ru'),
('Васильева Мария Андреевна', 'Регистратор', '+79996667788', 'vasileva@mail.ru');

INSERT INTO properties
(cadastral_number, type_id, address_id, apartment_number, area, registration_date, status, employee_id)
VALUES
('77:01:0001001:101', 1, 1, '45', 65.50, '2026-01-15', 'Зарегистрирован', 1),
('78:02:0002002:102', 2, 2, NULL, 120.00, '2026-02-20', 'Зарегистрирован', 2),
('16:03:0003003:103', 3, 3, NULL, 850.00, '2026-03-10', 'На рассмотрении', 3),
('66:04:0004004:104', 4, 4, NULL, 200.75, '2026-04-05', 'Зарегистрирован', 4),
('23:05:0005005:105', 5, 5, NULL, 90.00, '2026-05-12', 'Приостановлен', 5),
('54:06:0006006:106', 6, 6, NULL, 25.00, '2026-06-18', 'Зарегистрирован', 6);

INSERT INTO owners (full_name, passport_number, phone) VALUES
('Алексеев Максим Олегович', '4500112233', '+79991110001'),
('Борисова Екатерина Игоревна', '4500223344', '+79992220002'),
('Волков Андрей Петрович', '4500334455', '+79993330003'),
('Григорьева Ольга Сергеевна', '4500445566', '+79994440004'),
('Дмитриев Сергей Викторович', '4500556677', '+79995550005'),
('Егорова Наталья Андреевна', '4500667788', '+79996660006');

INSERT INTO ownership (owner_id, property_id, share_percent, ownership_date) VALUES
(1, 1, 100.00, '2026-01-20'),
(2, 2, 100.00, '2026-02-25'),
(3, 3, 50.00, '2026-03-15'),
(4, 3, 50.00, '2026-03-15'),
(5, 4, 100.00, '2026-04-10'),
(6, 5, 100.00, '2026-05-20'),
(1, 6, 100.00, '2026-06-25');

select  * from owners;
select *from addresses;
select * from employees;
select * from ownership;
select * from properties;
select * from property_types;

