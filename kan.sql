drop database if exists kan;

create database if not exists kan;
use kan;

CREATE TABLE users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    login         VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('admin', 'employee', 'client') NOT NULL,
    CONSTRAINT chk_login_len CHECK (CHAR_LENGTH(login) >= 3)
);

CREATE TABLE property_types (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE addresses (
    id     INT AUTO_INCREMENT PRIMARY KEY,
    region VARCHAR(100) NOT NULL,
    city   VARCHAR(100) NOT NULL,
    street VARCHAR(100) NOT NULL,
    house  VARCHAR(20)  NOT NULL
);

CREATE TABLE employees (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position  VARCHAR(100) NOT NULL,
    phone     VARCHAR(20),
    email     VARCHAR(100),
    user_id   INT UNIQUE,
    CONSTRAINT fk_employee_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT chk_emp_phone CHECK (phone REGEXP '^[+][0-9]{11}$'),
    CONSTRAINT chk_emp_email CHECK (email LIKE '%_@_%._%')
);

CREATE TABLE properties (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    cadastral_number  VARCHAR(30) NOT NULL UNIQUE,
    type_id           INT NOT NULL,
    address_id        INT NOT NULL,
    apartment_number  VARCHAR(20),
    area              DECIMAL(10,2) NOT NULL,
    registration_date DATE,
    status            ENUM('Зарегистрирован','На рассмотрении','Приостановлен','Снят с учёта')
                      NOT NULL DEFAULT 'На рассмотрении',
    FOREIGN KEY (type_id)    REFERENCES property_types(id),
    FOREIGN KEY (address_id) REFERENCES addresses(id),
    CONSTRAINT chk_area CHECK (area > 0)
);

CREATE TABLE clients (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(150) NOT NULL,
    passport_number VARCHAR(20) UNIQUE,
    phone           VARCHAR(20),
    user_id         INT UNIQUE,
    CONSTRAINT fk_client_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT chk_passport     CHECK (passport_number REGEXP '^[0-9]{10}$'),
    CONSTRAINT chk_client_phone CHECK (phone REGEXP '^[+][0-9]{11}$')
);

CREATE TABLE ownership (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    client_id      INT NOT NULL,
    property_id    INT NOT NULL,
    share_percent  DECIMAL(5,2) NOT NULL,
    ownership_date DATE NOT NULL,
    FOREIGN KEY (client_id)   REFERENCES clients(id),
    FOREIGN KEY (property_id) REFERENCES properties(id),
    CONSTRAINT chk_share CHECK (share_percent > 0 AND share_percent <= 100),
    CONSTRAINT uq_client_property UNIQUE (client_id, property_id)
);

CREATE TABLE application_types (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE applications (
    id                    INT AUTO_INCREMENT PRIMARY KEY,
    application_type_id   INT NOT NULL,
    client_id             INT NOT NULL,        
    property_id           INT,                   
    employee_id           INT NOT NULL,          
    submission_date       DATE NOT NULL,
    status                ENUM('Новая','В работе','Выполнена','Отклонена')
                          NOT NULL DEFAULT 'Новая',
    wish_property_type_id INT,
    wish_city             VARCHAR(100),
    budget_min            DECIMAL(14,2),
    budget_max            DECIMAL(14,2),
    area_min              DECIMAL(10,2),
    area_max              DECIMAL(10,2),
    client_comment        VARCHAR(500),         
    FOREIGN KEY (application_type_id)   REFERENCES application_types(id),
    FOREIGN KEY (client_id)             REFERENCES clients(id),
    FOREIGN KEY (property_id)           REFERENCES properties(id),
    FOREIGN KEY (employee_id)           REFERENCES employees(id),
    FOREIGN KEY (wish_property_type_id) REFERENCES property_types(id),
    CONSTRAINT chk_budget_min  CHECK (budget_min IS NULL OR budget_min >= 0),
    CONSTRAINT chk_budget_rng  CHECK (budget_min IS NULL OR budget_max IS NULL OR budget_max >= budget_min),
    CONSTRAINT chk_area_rng    CHECK (area_min IS NULL OR area_max IS NULL OR area_max >= area_min)
);


CREATE TABLE listings (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    property_id  INT NOT NULL,
    seller_id    INT NOT NULL,                  
    employee_id  INT NOT NULL,                  
    price        DECIMAL(14,2) NOT NULL,
    listing_date DATE NOT NULL,
    status       ENUM('Активно','Забронировано','Продано','Снято')
                 NOT NULL DEFAULT 'Активно',
    FOREIGN KEY (property_id) REFERENCES properties(id),
    FOREIGN KEY (seller_id)   REFERENCES clients(id),
    FOREIGN KEY (employee_id) REFERENCES employees(id),
    CONSTRAINT chk_price CHECK (price > 0)
);

CREATE TABLE deals (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    listing_id  INT NOT NULL,
    buyer_id    INT NOT NULL,                  
    employee_id INT NOT NULL,
    final_price DECIMAL(14,2) NOT NULL,
    deal_date   DATE NOT NULL,
    status      ENUM('Оформляется','Завершена','Расторгнута')
                NOT NULL DEFAULT 'Оформляется',
    FOREIGN KEY (listing_id)  REFERENCES listings(id),
    FOREIGN KEY (buyer_id)    REFERENCES clients(id),
    FOREIGN KEY (employee_id) REFERENCES employees(id),
    CONSTRAINT chk_final_price CHECK (final_price > 0)
);


-- 2. ДАННЫЕ


INSERT INTO users (login, password_hash, role) VALUES
('admin',    SHA2('admin123', 256), 'admin'),
('ivanov',   SHA2('pass1234', 256), 'employee'),
('alekseev', SHA2('pass1111', 256), 'client'),
('borisova', SHA2('pass2222', 256), 'client');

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

INSERT INTO employees (full_name, position, phone, email, user_id) VALUES
('Иванов Иван Иванович',       'Регистратор',         '+79991112233', 'ivanov@mail.ru',    2),
('Петров Петр Сергеевич',      'Юрист',               '+79992223344', 'petrov@mail.ru',    NULL),
('Сидоров Алексей Николаевич', 'Кадастровый инженер', '+79993334455', 'sidorov@mail.ru',   NULL),
('Смирнова Анна Викторовна',   'Менеджер',            '+79994445566', 'smirnova@mail.ru',  NULL),
('Кузнецов Дмитрий Олегович',  'Начальник отдела',    '+79995556677', 'kuznetsov@mail.ru', NULL),
('Васильева Мария Андреевна',  'Регистратор',         '+79996667788', 'vasileva@mail.ru',  NULL);

INSERT INTO properties
(cadastral_number, type_id, address_id, apartment_number, area, registration_date, status)
VALUES
('77:01:0001001:101', 1, 1, '45', 65.50,  '2026-01-15', 'Зарегистрирован'),
('78:02:0002002:102', 2, 2, NULL, 120.00, '2026-02-20', 'Зарегистрирован'),
('16:03:0003003:103', 3, 3, NULL, 850.00, '2026-03-10', 'На рассмотрении'),
('66:04:0004004:104', 4, 4, NULL, 200.75, '2026-04-05', 'Зарегистрирован'),
('23:05:0005005:105', 5, 5, NULL, 90.00,  '2026-05-12', 'Приостановлен'),
('54:06:0006006:106', 6, 6, NULL, 25.00,  '2026-06-18', 'Зарегистрирован');

INSERT INTO clients (full_name, passport_number, phone, user_id) VALUES
('Алексеев Максим Олегович',    '4500112233', '+79991110001', 3),
('Борисова Екатерина Игоревна', '4500223344', '+79992220002', 4),
('Волков Андрей Петрович',      '4500334455', '+79993330003', NULL),
('Григорьева Ольга Сергеевна',  '4500445566', '+79994440004', NULL),
('Дмитриев Сергей Викторович',  '4500556677', '+79995550005', NULL),
('Егорова Наталья Андреевна',   '4500667788', '+79996660006', NULL),
('Жуков Игорь Валерьевич',      '4500778899', '+79997770007', NULL),
('Зайцева Алина Романовна',     '4500889900', '+79998880008', NULL);

INSERT INTO ownership (client_id, property_id, share_percent, ownership_date) VALUES
(1, 1, 100.00, '2026-01-20'),
(8, 2, 100.00, '2026-10-18'),
(3, 3, 50.00,  '2026-03-15'),
(4, 3, 50.00,  '2026-03-15'),
(5, 4, 100.00, '2026-04-10'),
(6, 5, 100.00, '2026-05-20'),
(1, 6, 100.00, '2026-06-25');

INSERT INTO application_types (type_name) VALUES
('Регистрация права'),
('Переход права'),
('Выписка из реестра'),
('Прекращение права'),
('Изменение сведений об объекте'),
('Купить'),
('Продать');

INSERT INTO applications
(application_type_id, client_id, property_id, employee_id, submission_date, status,
 wish_property_type_id, wish_city, budget_min, budget_max, area_min, area_max, client_comment)
VALUES
(1, 1, 1,    1, '2026-03-10', 'Выполнена', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(3, 2, 1,    2, '2026-09-01', 'В работе',  NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(2, 3, 4,    3, '2026-09-05', 'Новая',     NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(5, 1, 2,    1, '2026-09-12', 'Выполнена', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(4, 2, 1,    2, '2026-09-20', 'Отклонена', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(7, 2, 2,    1, '2026-09-18', 'Выполнена', NULL, NULL, NULL, NULL, NULL, NULL, 'Готова обсуждать цену'),
(7, 5, 4,    4, '2026-10-08', 'Выполнена', NULL, NULL, NULL, NULL, NULL, NULL, 'Хочу продать быстро'),
(7, 1, 1,    1, '2026-10-30', 'Выполнена', NULL, NULL, NULL, NULL, NULL, NULL, 'Продаю в связи с переездом'),
(7, 1, 6,    6, '2026-11-02', 'Выполнена', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(6, 8, NULL, 1, '2026-09-10', 'Выполнена', 2, 'Санкт-Петербург', 12000000, 16000000, 100, 150, 'Нужен дом с участком, желательно рядом с метро'),
(6, 7, NULL, 6, '2026-11-10', 'В работе',  6, 'Новосибирск',     700000,   1000000,  20,  30,  'Нужен кирпичный гараж с электричеством'),
(6, 3, NULL, 4, '2026-11-25', 'Новая',     4, 'Екатеринбург',    20000000, 26000000, 150, 250, 'Под офис, желательно первый этаж'),
(6, 4, NULL, 1, '2026-11-28', 'Новая',     1, 'Москва',          10000000, 14000000, 50,  80,  'Рассматриваю вторичное жильё, не выше 10 этажа');

INSERT INTO listings (property_id, seller_id, employee_id, price, listing_date, status) VALUES
(2, 2, 1, 15500000.00, '2026-09-20', 'Продано'),
(4, 5, 4, 24000000.00, '2026-10-10', 'Активно'),
(1, 1, 1, 12800000.00, '2026-11-01', 'Активно'),
(6, 1, 6, 900000.00,   '2026-11-05', 'Забронировано');

INSERT INTO deals (listing_id, buyer_id, employee_id, final_price, deal_date, status) VALUES
(1, 8, 1, 15200000.00, '2026-10-18', 'Завершена'),
(4, 7, 6, 880000.00,   '2026-11-20', 'Оформляется');

-- 3. ПРЕДСТАВЛЕНИЯ

CREATE OR REPLACE VIEW v_applications AS
SELECT a.id, t.type_name, c.full_name AS applicant,
       p.cadastral_number, e.full_name AS employee,
       a.submission_date, a.status, a.client_comment
FROM applications a
JOIN application_types t ON t.id = a.application_type_id
JOIN clients c           ON c.id = a.client_id
LEFT JOIN properties p   ON p.id = a.property_id
JOIN employees e         ON e.id = a.employee_id;

CREATE OR REPLACE VIEW v_listings AS
SELECT l.id, p.cadastral_number, pt.type_name,
       ad.city, ad.street, ad.house, p.area,
       l.price, ROUND(l.price / p.area, 0) AS price_per_m2,
       c.full_name AS seller, e.full_name AS agent,
       l.listing_date, l.status
FROM listings l
JOIN properties p       ON p.id = l.property_id
JOIN property_types pt  ON pt.id = p.type_id
JOIN addresses ad       ON ad.id = p.address_id
JOIN clients c          ON c.id = l.seller_id
JOIN employees e        ON e.id = l.employee_id;

-- 4. ТРИГГЕРЫ И ПРОЦЕДУРЫ

DELIMITER $$

-- Права собственности: сумма долей не больше 100%
-- и право не может возникнуть раньше регистрации объекта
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

-- Взять заявку в работу
CREATE PROCEDURE take_application(IN app_id INT, IN emp_id INT)
BEGIN
    UPDATE applications
    SET employee_id = emp_id, status = 'В работе'
    WHERE id = app_id;
END$$

-- Завершить сделку: сделка завершена, объявление продано,
-- у объекта единственным владельцем (100%) становится покупатель.
-- Предполагается, что продаётся объект целиком.
CREATE PROCEDURE complete_deal(IN p_deal_id INT)
BEGIN
    DECLARE v_listing  INT;
    DECLARE v_property INT;
    DECLARE v_buyer    INT;
    DECLARE v_date     DATE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT d.listing_id, l.property_id, d.buyer_id, d.deal_date
    INTO v_listing, v_property, v_buyer, v_date
    FROM deals d
    JOIN listings l ON l.id = d.listing_id
    WHERE d.id = p_deal_id;

    START TRANSACTION;
    UPDATE deals    SET status = 'Завершена' WHERE id = p_deal_id;
    UPDATE listings SET status = 'Продано'   WHERE id = v_listing;
    DELETE FROM ownership WHERE property_id = v_property;
    INSERT INTO ownership (client_id, property_id, share_percent, ownership_date)
    VALUES (v_buyer, v_property, 100.00, v_date);
    COMMIT;
END$$

DELIMITER ;

-- =====================================================
-- 5. РОЛИ И ПОЛЬЗОВАТЕЛИ MySQL
-- На каждом ПК своя копия базы, поэтому все пользователи @localhost
-- =====================================================

DROP USER IF EXISTS 'admin_user'@'localhost', 'employee_user'@'localhost',
                    'viewer_user'@'localhost', 'owner_user'@'localhost',
                    'client_user'@'localhost', 'app_login'@'localhost';
DROP ROLE IF EXISTS 'admin', 'employee', 'viewer', 'owner_site', 'client_site';

CREATE ROLE 'admin', 'employee', 'viewer', 'client_site';

-- Администратор: всё
GRANT ALL PRIVILEGES ON kan.* TO 'admin';

-- Работник и наблюдатель: читают всё, кроме users
GRANT SELECT ON kan.properties        TO 'employee', 'viewer';
GRANT SELECT ON kan.property_types    TO 'employee', 'viewer';
GRANT SELECT ON kan.addresses         TO 'employee', 'viewer';
GRANT SELECT ON kan.employees         TO 'employee', 'viewer';
GRANT SELECT ON kan.clients           TO 'employee', 'viewer';
GRANT SELECT ON kan.ownership         TO 'employee', 'viewer';
GRANT SELECT ON kan.applications      TO 'employee', 'viewer';
GRANT SELECT ON kan.application_types TO 'employee', 'viewer';
GRANT SELECT ON kan.listings          TO 'employee', 'viewer';
GRANT SELECT ON kan.deals             TO 'employee', 'viewer';
GRANT SELECT ON kan.v_applications    TO 'employee', 'viewer';
GRANT SELECT ON kan.v_listings        TO 'employee', 'viewer';

-- Работник дополнительно добавляет и меняет рабочие данные
GRANT INSERT, UPDATE ON kan.applications TO 'employee';
GRANT INSERT, UPDATE ON kan.properties   TO 'employee';
GRANT INSERT, UPDATE ON kan.clients      TO 'employee';
GRANT INSERT, UPDATE ON kan.ownership    TO 'employee';
GRANT INSERT, UPDATE ON kan.listings     TO 'employee';
GRANT INSERT, UPDATE ON kan.deals        TO 'employee';
GRANT EXECUTE ON PROCEDURE kan.take_application TO 'employee';
GRANT EXECUTE ON PROCEDURE kan.complete_deal    TO 'employee';

-- Клиент: только просмотр. Выбор «только свои данные» делает программа,
-- а контакты и паспорта других людей закрыты на уровне столбцов.
GRANT SELECT ON kan.properties        TO 'client_site';
GRANT SELECT ON kan.property_types    TO 'client_site';
GRANT SELECT ON kan.addresses         TO 'client_site';
GRANT SELECT ON kan.ownership         TO 'client_site';
GRANT SELECT ON kan.applications      TO 'client_site';
GRANT SELECT ON kan.application_types TO 'client_site';
GRANT SELECT ON kan.listings          TO 'client_site';
GRANT SELECT ON kan.deals             TO 'client_site';
GRANT SELECT (id, full_name)           ON kan.clients   TO 'client_site';
GRANT SELECT (id, full_name, position) ON kan.employees TO 'client_site';

CREATE USER 'admin_user'@'localhost'    IDENTIFIED BY 'Admin_123!';
CREATE USER 'employee_user'@'localhost' IDENTIFIED BY 'Employee_123!';
CREATE USER 'viewer_user'@'localhost'   IDENTIFIED BY 'Viewer_123!';
CREATE USER 'client_user'@'localhost'   IDENTIFIED BY 'Client_123!';

GRANT 'admin'       TO 'admin_user'@'localhost';
GRANT 'employee'    TO 'employee_user'@'localhost';
GRANT 'viewer'      TO 'viewer_user'@'localhost';
GRANT 'client_site' TO 'client_user'@'localhost';

SET DEFAULT ROLE 'admin'       TO 'admin_user'@'localhost';
SET DEFAULT ROLE 'employee'    TO 'employee_user'@'localhost';
SET DEFAULT ROLE 'viewer'      TO 'viewer_user'@'localhost';
SET DEFAULT ROLE 'client_site' TO 'client_user'@'localhost';

-- Служебная запись только для входа: проверка логина и хэша пароля
CREATE USER 'app_login'@'localhost' IDENTIFIED BY 'Login_123!';
GRANT SELECT ON kan.users TO 'app_login'@'localhost';
GRANT SELECT (id, full_name, user_id) ON kan.employees TO 'app_login'@'localhost';
GRANT SELECT (id, full_name, user_id) ON kan.clients   TO 'app_login'@'localhost';

-- =====================================================
-- 6. ЗАПРОСЫ (выполнять по одному)
-- =====================================================

-- 1.1 Объекты площадью больше 100 м²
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

-- 1.4 Поиск клиентов по части ФИО
SELECT full_name, phone
FROM clients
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

-- 2.1 Объекты с типом и адресом
SELECT p.cadastral_number, t.type_name, a.city, a.street, a.house, p.area
FROM properties p
JOIN property_types t ON t.id = p.type_id
JOIN addresses a      ON a.id = p.address_id;

-- 2.2 Кто чем владеет
SELECT c.full_name AS owner, p.cadastral_number, t.type_name, w.share_percent
FROM ownership w
JOIN clients c        ON c.id = w.client_id
JOIN properties p     ON p.id = w.property_id
JOIN property_types t ON t.id = p.type_id
ORDER BY c.full_name;

-- 2.3 Все заявки: тип, заявитель, принявший сотрудник
SELECT a.id, t.type_name, c.full_name AS applicant,
       e.full_name AS employee, a.status
FROM applications a
JOIN application_types t ON t.id = a.application_type_id
JOIN clients c           ON c.id = a.client_id
JOIN employees e         ON e.id = a.employee_id;

-- 2.4 Клиенты, у которых нет объектов в собственности
SELECT c.full_name
FROM clients c
LEFT JOIN ownership w ON w.client_id = c.id
WHERE w.id IS NULL;

-- 2.5 Учётные записи и кому они принадлежат
SELECT u.login, u.role, COALESCE(e.full_name, c.full_name) AS person
FROM users u
LEFT JOIN employees e ON e.user_id = u.id
LEFT JOIN clients c   ON c.user_id = u.id;

-- 2.6 Клиенты и сотрудники без доступа в программу
SELECT full_name, 'Клиент' AS who FROM clients    WHERE user_id IS NULL
UNION
SELECT full_name, 'Сотрудник'     FROM employees  WHERE user_id IS NULL;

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

-- 3.3 Сколько объектов у каждого клиента
SELECT c.full_name, COUNT(w.id) AS objects_count
FROM clients c
LEFT JOIN ownership w ON w.client_id = c.id
GROUP BY c.id, c.full_name
ORDER BY objects_count DESC;

-- 3.4 HAVING: клиенты с двумя и более объектами
SELECT c.full_name, COUNT(w.id) AS objects_count
FROM clients c
JOIN ownership w ON w.client_id = c.id
GROUP BY c.id, c.full_name
HAVING COUNT(w.id) >= 2;

-- 3.5 Сколько заявок в каждом статусе
SELECT status, COUNT(*) AS cnt
FROM applications
GROUP BY status;

-- 3.6 Загрузка сотрудников: сколько заявок принял каждый
SELECT e.full_name, COUNT(a.id) AS accepted
FROM employees e
LEFT JOIN applications a ON a.employee_id = e.id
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
-- (у желаний «Купить» property_id пустой, поэтому отсекаем NULL)
SELECT cadastral_number
FROM properties
WHERE id IN (SELECT property_id FROM applications WHERE property_id IS NOT NULL);

-- 4.3 NOT EXISTS: объекты, по которым заявок нет
-- (NOT IN здесь нельзя: из-за NULL в property_id он вернёт пустой результат)
SELECT p.cadastral_number
FROM properties p
WHERE NOT EXISTS (SELECT 1 FROM applications a WHERE a.property_id = p.id);

-- 4.4 EXISTS: клиенты, подававшие заявки
SELECT c.full_name
FROM clients c
WHERE EXISTS (SELECT 1 FROM applications a WHERE a.client_id = c.id);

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

-- 6.2 Сколько дней прошло с регистрации
SELECT cadastral_number, registration_date,
       DATEDIFF(CURRENT_DATE, registration_date) AS days_ago
FROM properties;

-- 6.3 Объекты, зарегистрированные в определённом месяце
SELECT cadastral_number, registration_date
FROM properties
WHERE MONTH(registration_date) = 3 AND YEAR(registration_date) = 2026;

-- 6.4 Полный адрес одной строкой
SELECT CONCAT(city, ', ул. ', street, ', д. ', house) AS full_address
FROM addresses;

-- 7.1 Активные объявления через представление
SELECT * FROM v_listings WHERE status = 'Активно' ORDER BY price;

-- 7.2 Цены по типам объектов
SELECT pt.type_name, COUNT(*) AS cnt,
       ROUND(AVG(l.price), 0) AS avg_price,
       MIN(l.price) AS min_price, MAX(l.price) AS max_price
FROM listings l
JOIN properties p      ON p.id = l.property_id
JOIN property_types pt ON pt.id = p.type_id
GROUP BY pt.id, pt.type_name;

-- 7.3 Активные объявления дешевле средней цены всех объявлений
SELECT id, cadastral_number, price
FROM v_listings
WHERE status = 'Активно'
  AND price < (SELECT AVG(price) FROM listings);

-- 7.4 Желания клиентов «Купить» с бюджетом и комментарием
SELECT c.full_name, pt.type_name AS wanted_type, a.wish_city,
       a.budget_min, a.budget_max, a.area_min, a.area_max,
       a.status, a.client_comment
FROM applications a
JOIN application_types t ON t.id = a.application_type_id AND t.type_name = 'Купить'
JOIN clients c           ON c.id = a.client_id
LEFT JOIN property_types pt ON pt.id = a.wish_property_type_id;

-- 7.5 ПОДБОР: активные объявления, подходящие под желания клиентов.
-- Пустое пожелание считается «любое». Ожидаемый результат:
-- Волкову подойдёт офис в Екатеринбурге, Григорьевой квартира в Москве.
-- Жукову гараж не покажется: его объявление «Забронировано».
SELECT a.id AS wish_id, c.full_name AS client,
       l.id AS listing_id, p.cadastral_number, pt.type_name,
       ad.city, p.area, l.price
FROM applications a
JOIN application_types t ON t.id = a.application_type_id AND t.type_name = 'Купить'
JOIN clients c           ON c.id = a.client_id
JOIN listings l          ON l.status = 'Активно'
JOIN properties p        ON p.id = l.property_id
JOIN property_types pt   ON pt.id = p.type_id
JOIN addresses ad        ON ad.id = p.address_id
WHERE a.status IN ('Новая', 'В работе')
  AND (a.wish_property_type_id IS NULL OR a.wish_property_type_id = p.type_id)
  AND (a.wish_city  IS NULL OR a.wish_city = ad.city)
  AND (a.budget_min IS NULL OR l.price >= a.budget_min)
  AND (a.budget_max IS NULL OR l.price <= a.budget_max)
  AND (a.area_min   IS NULL OR p.area  >= a.area_min)
  AND (a.area_max   IS NULL OR p.area  <= a.area_max);

-- 7.6 Сделки: кто кому продал
SELECT d.id, p.cadastral_number,
       s.full_name AS seller, b.full_name AS buyer,
       l.price AS asking_price, d.final_price,
       l.price - d.final_price AS discount, d.status
FROM deals d
JOIN listings l   ON l.id = d.listing_id
JOIN properties p ON p.id = l.property_id
JOIN clients s    ON s.id = l.seller_id
JOIN clients b    ON b.id = d.buyer_id;

-- 7.7 Итоги по сотрудникам: завершённые сделки и сумма
SELECT e.full_name, COUNT(d.id) AS deals_done,
       IFNULL(SUM(d.final_price), 0) AS total_sum
FROM employees e
LEFT JOIN deals d ON d.employee_id = e.id AND d.status = 'Завершена'
GROUP BY e.id, e.full_name
ORDER BY total_sum DESC;



