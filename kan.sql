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
position varchar (100) not null,
phone varchar(20),
email varchar(100)
);
create table if not exists properties (
id int primary key auto_increment,
cadastral_number varchar(30) not null unique,
type_id int not null,
address_id int not null,
apartment_number varchar(20),
area decimal(10,2) not null,
registration_date date,
status enum ('Зарегистрирован','На рассмотрении','Приостановлен','Снят с учёта')
not null default 'На рассмотрении',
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
owner_id int not null,
property_id int not null,
share_percent decimal(5,2) not null,
ownership_date date not null
);
alter table ownership add foreign KEY (owner_id) references owners(id);
alter table ownership add foreign KEY (property_id) references properties(id);

create table if not exists application_types (
id int auto_increment primary key,
type_name varchar(100) not null unique 
);

create table if not exists applications (
id int auto_increment primary key,
application_type_id int not null,
owner_id int not null,
property_id int not null,
employee_id int,
submission_date date not null,
status enum ('Новая','В работе','Выполнена','Отклонена') not null default 'Новая',
foreign key(application_type_id) references application_types(id),
foreign key(owner_id) references owners(id),
foreign key (property_id) references properties(id),
foreign key(employee_id) references employees(id)
);

create table if not exists users (
id int auto_increment primary key,
login varchar(50) not null unique,
password_hash varchar(255) not null,
role enum ('admin','employee','owner') not null,
employee_id int unique,
owner_id int unique,
foreign key (employee_id) references employees(id),
foreign key (owner_id) references owners(id),
constraint chk_user check (
(role = 'admin'    AND employee_id IS NULL AND owner_id IS NULL) OR
(role = 'employee' AND employee_id IS NOT NULL AND owner_id IS NULL) OR
(role = 'owner'    AND owner_id IS NOT NULL AND employee_id IS NULL)
)

);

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

INSERT INTO employees (full_name, position, phone, email) VALUES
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

INSERT INTO application_types (type_name) VALUES
    ('Регистрация права'),
    ('Переход права'),
    ('Выписка из реестра'),
    ('Прекращение права'),
    ('Изменение сведений об объекте');

INSERT INTO applications
    (application_type_id, owner_id, property_id, employee_id, submission_date, status)
VALUES
    (1, 1, 1, 1,    '2026-03-10', 'Выполнена'),
    (3, 2, 1, 2,    '2026-09-01', 'В работе'),
    (2, 3, 4, null, '2026-09-05', 'Новая'),
    (5, 1, 2, 1,    '2026-09-12', 'Выполнена'),
    (4, 2, 1, 2,    '2026-09-20', 'Отклонена');
    INSERT INTO users (login, password_hash, role, employee_id, owner_id) VALUES
    ('admin',   SHA2('admin123', 256), 'admin',    NULL, NULL),
    ('ivanov',  SHA2('pass1234', 256), 'employee', 1,    NULL),
    ('alekseev',  SHA2('pass1111', 256), 'owner',    NULL, 1),
    ('borisova', SHA2('pass2222', 256), 'owner',   NULL, 2);


CREATE ROLE if not exists 'admin';
GRANT ALL PRIVILEGES ON kan.* TO 'admin';

CREATE ROLE if not exists 'employee';
GRANT SELECT ON kan.* TO 'employee';
GRANT INSERT, UPDATE ON kan.applications TO 'employee';
GRANT INSERT, UPDATE ON kan.properties   TO 'employee';
GRANT INSERT, UPDATE ON kan.owners       TO 'employee';
GRANT INSERT, UPDATE ON kan.ownership    TO 'employee';

CREATE ROLE if not exists 'viewer';
GRANT SELECT ON kan.* TO 'viewer';

CREATE USER if not exists 'admin_user'@'localhost'    IDENTIFIED BY 'Admin_123!';
CREATE USER if not exists 'employee_user'@'localhost' IDENTIFIED BY 'Employee_123!';
CREATE USER if not exists 'viewer_user'@'localhost'   IDENTIFIED BY 'Viewer_123!';

GRANT 'admin'    TO 'admin_user'@'localhost';
GRANT 'employee' TO 'employee_user'@'localhost';
GRANT 'viewer'   TO 'viewer_user'@'localhost';

CREATE ROLE IF NOT EXISTS 'owner_site';
GRANT SELECT ON kan.properties TO 'owner_site';
GRANT SELECT ON kan.property_types TO 'owner_site';
GRANT SELECT ON kan.addresses TO 'owner_site';
GRANT SELECT ON kan.ownership TO 'owner_site';
GRANT SELECT, INSERT ON kan.applications TO 'owner_site';
GRANT SELECT ON kan.application_types TO 'owner_site';
REVOKE SELECT ON kan.* FROM 'employee', 'viewer';
GRANT SELECT ON kan.properties        TO 'employee', 'viewer';
GRANT SELECT ON kan.property_types    TO 'employee', 'viewer';
GRANT SELECT ON kan.addresses         TO 'employee', 'viewer';
GRANT SELECT ON kan.employees         TO 'employee', 'viewer';
GRANT SELECT ON kan.owners            TO 'employee', 'viewer';
GRANT SELECT ON kan.ownership         TO 'employee', 'viewer';
GRANT SELECT ON kan.applications      TO 'employee', 'viewer';
GRANT SELECT ON kan.application_types TO 'employee', 'viewer';
CREATE USER IF NOT EXISTS 'owner_user'@'localhost' IDENTIFIED BY 'Owner_123!';
GRANT 'owner_site' TO 'owner_user'@'localhost';
SET DEFAULT ROLE 'owner_site' TO 'owner_user'@'localhost';

SET DEFAULT ROLE 'admin'    TO 'admin_user'@'localhost';
SET DEFAULT ROLE 'employee' TO 'employee_user'@'localhost';
SET DEFAULT ROLE 'viewer'   TO 'viewer_user'@'localhost';


alter table properties 
add constraint chk_area check (area > 0);
alter table ownership 
add constraint chk_share check (share_percent > 0 and share_percent <= 100),
add constraint uq_owner_property unique (owner_id, property_id);
ALTER TABLE owners
    ADD CONSTRAINT chk_passport CHECK (passport_number REGEXP '^[0-9]{10}$'),
    ADD CONSTRAINT chk_owner_phone CHECK (phone REGEXP '^[+][0-9]{11}$');

ALTER TABLE employees
    ADD CONSTRAINT chk_emp_phone CHECK (phone REGEXP '^[+][0-9]{11}$'),
    ADD CONSTRAINT chk_emp_email CHECK (email LIKE '%_@_%._%');
    
    
    -- Запросы
SELECT cadastral_number, area, status
FROM properties
WHERE area > 100
ORDER BY area DESC;

-- 1.2 Объекты с конкретными статусами 
SELECT cadastral_number, status
FROM properties
WHERE status IN ('Зарегистрирован', 'Приостановлен');

-- 1.3 Площадь в диапазоне 
SELECT cadastral_number, area
FROM properties
WHERE area BETWEEN 50 AND 300;

-- 1.4 Поиск по части ФИО 
SELECT full_name, phone
FROM owners
WHERE full_name LIKE 'А%';

-- 1.5 Объекты, у которых нет номера квартиры 
SELECT cadastral_number, area
FROM properties
WHERE apartment_number IS NULL;

-- 1.6 Уникальные города 
SELECT DISTINCT city FROM addresses ORDER BY city;

-- 1.7 Три самых недавних объекта 
SELECT cadastral_number, registration_date
FROM properties
ORDER BY registration_date DESC
LIMIT 3;

-- 2.1 объекты с типом и адресом
SELECT p.cadastral_number, t.type_name, a.city, a.street, a.house, p.area
FROM properties p
JOIN property_types t ON t.id = p.type_id
JOIN addresses a      ON a.id = p.address_id;

-- 2.2 Кто чем владеет 
SELECT o.full_name AS owner, p.cadastral_number, t.type_name, w.share_percent
FROM ownership w
JOIN owners o         ON o.id = w.owner_id
JOIN properties p     ON p.id = w.property_id
JOIN property_types t ON t.id = p.type_id
ORDER BY o.full_name;

-- 2.3  все заявки, даже если сотрудник не назначен
SELECT a.id, t.type_name, o.full_name AS applicant,
       e.full_name AS employee, a.status
FROM applications a
JOIN application_types t ON t.id = a.application_type_id
JOIN owners o            ON o.id = a.owner_id
LEFT JOIN employees e    ON e.id = a.employee_id;

-- 2.4  собственники, у которых нет объектов
SELECT o.full_name
FROM owners o
LEFT JOIN ownership w ON w.owner_id = o.id
WHERE w.id IS NULL;

-- 3.1 Общая статистика по объектам
SELECT COUNT(*) AS total, SUM(area) AS total_area,
       ROUND(AVG(area), 2) AS avg_area,
       MIN(area) AS min_area, MAX(area) AS max_area
FROM properties;

-- 3.2 Сколько объектов каждого типа
SELECT t.type_name, COUNT(p.id) AS cnt
FROM property_types t
LEFT JOIN properties p ON p.type_id = t.id
GROUP BY t.id, t.type_name;

-- 3.3 Сколько объектов у каждого собственника
SELECT o.full_name, COUNT(w.id) AS objects_count
FROM owners o
LEFT JOIN ownership w ON w.owner_id = o.id
GROUP BY o.id, o.full_name
ORDER BY objects_count DESC;

-- 3.4 HAVING: собственники с двумя и более объектами
SELECT o.full_name, COUNT(w.id) AS objects_count
FROM owners o
JOIN ownership w ON w.owner_id = o.id
GROUP BY o.id, o.full_name
HAVING COUNT(w.id) >= 2;

-- 3.5 Сколько заявок в каждом статусе
SELECT status, COUNT(*) AS cnt
FROM applications
GROUP BY status;

-- 3.6 Загрузка сотрудников: сколько объектов зарегистрировал каждый
SELECT e.full_name, COUNT(p.id) AS registered
FROM employees e
LEFT JOIN properties p ON p.employee_id = e.id
GROUP BY e.id, e.full_name;

-- 3.7 Сумма долей по каждому объекту (должна быть 100)
SELECT property_id, SUM(share_percent) AS total_share
FROM ownership
GROUP BY property_id;


-- 4.1 Объекты с площадью больше средней
SELECT cadastral_number, area
FROM properties
WHERE area > (SELECT AVG(area) FROM properties);

-- 4.2 IN: объекты, по которым есть заявки
SELECT cadastral_number
FROM properties
WHERE id IN (SELECT property_id FROM applications);

-- 4.3 NOT IN: объекты, по которым заявок нет
SELECT cadastral_number
FROM properties
WHERE id NOT IN (SELECT property_id FROM applications);

-- 4.4 EXISTS: собственники, подававшие заявки
SELECT o.full_name
FROM owners o
WHERE EXISTS (SELECT 1 FROM applications a WHERE a.owner_id = o.id);

-- 4.5 Самый большой объект
SELECT cadastral_number, area
FROM properties
WHERE area = (SELECT MAX(area) FROM properties);

-- 6.1 CASE: размер объекта словами
SELECT cadastral_number, area,
       CASE
           WHEN area < 50  THEN 'Малый'
           WHEN area < 200 THEN 'Средний'
           ELSE 'Крупный'
       END AS size_class
FROM properties;

-- 6.2 Дата и время: сколько дней прошло с регистрации
SELECT cadastral_number, registration_date,
       DATEDIFF(CURRENT_DATE, registration_date) AS days_ago
FROM properties;

-- 6.3 Объекты, зарегистрированные в определённом месяце
SELECT cadastral_number, registration_date
FROM properties
WHERE MONTH(registration_date) = 3 AND YEAR(registration_date) = 2026;

-- 6.4 Строковые функции: полный адрес одной строкой
SELECT CONCAT(city, ', ул. ', street, ', д. ', house) AS full_address
FROM addresses;

-- 7  ПРЕДСТАВЛЕНИЯ (VIEW)
CREATE OR REPLACE VIEW v_applications AS
SELECT a.id, t.type_name, o.full_name AS applicant,
       p.cadastral_number, e.full_name AS employee,
       a.submission_date, a.status
FROM applications a
JOIN application_types t ON t.id = a.application_type_id
JOIN owners o            ON o.id = a.owner_id
JOIN properties p        ON p.id = a.property_id
LEFT JOIN employees e    ON e.id = a.employee_id;

-- 8 ХРАНИМАЯ ПРОЦЕДУРА
DROP PROCEDURE IF EXISTS take_application;
DELIMITER $$
CREATE PROCEDURE take_application(IN app_id INT, IN emp_id INT)
BEGIN
    UPDATE applications
    SET employee_id = emp_id, status = 'В работе'
    WHERE id = app_id;
END$$
DELIMITER ;


DELIMITER $$

-- триггеры
-- 1. Права собственности
--    а) сумма долей по объекту не больше 100%
--    б) право не может возникнуть раньше регистрации объекта

DROP TRIGGER IF EXISTS trg_ownership_before_insert$$
CREATE TRIGGER trg_ownership_before_insert
BEFORE INSERT ON ownership
FOR EACH ROW
BEGIN
    DECLARE total DECIMAL(6,2);
    DECLARE reg_date DATE;

    SELECT IFNULL(SUM(share_percent), 0) INTO total
    FROM ownership
    WHERE property_id = NEW.property_id;

    IF total + NEW.share_percent > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Сумма долей по объекту не может превышать 100%';
    END IF;

    SELECT registration_date INTO reg_date
    FROM properties
    WHERE id = NEW.property_id;

    IF reg_date IS NOT NULL AND NEW.ownership_date < reg_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Право не может возникнуть раньше регистрации объекта';
    END IF;
END$$


-- 2. Права собственности

DROP TRIGGER IF EXISTS trg_ownership_before_update$$
CREATE TRIGGER trg_ownership_before_update
BEFORE UPDATE ON ownership
FOR EACH ROW
BEGIN
    DECLARE total DECIMAL(6,2);
    DECLARE reg_date DATE;

    SELECT IFNULL(SUM(share_percent), 0) INTO total
    FROM ownership
    WHERE property_id = NEW.property_id AND id <> OLD.id;

    IF total + NEW.share_percent > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Сумма долей по объекту не может превышать 100%';
    END IF;

    SELECT registration_date INTO reg_date
    FROM properties
    WHERE id = NEW.property_id;

    IF reg_date IS NOT NULL AND NEW.ownership_date < reg_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Право не может возникнуть раньше регистрации объекта';
    END IF;
END$$

