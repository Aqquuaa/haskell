CREATE DATABASE IF NOT EXISTS faculty_software;

USE faculty_software;

DROP TABLE IF EXISTS usage_logs;
DROP TABLE IF EXISTS installations;
DROP TABLE IF EXISTS distributions;
DROP TABLE IF EXISTS software;
DROP TABLE IF EXISTS licenses;
DROP TABLE IF EXISTS computers;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(50)  NOT NULL,
  surname     VARCHAR(50)  NOT NULL,
  department  ENUM('Dep1', 'Dep2', 'Dep3', 'Dep4') NOT NULL,
  role        ENUM('Student', 'Professor', 'Staff') NOT NULL
);

CREATE TABLE computers (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  code        VARCHAR(20)  NOT NULL UNIQUE,      -- e.g. 'PC-1234-56'
  department  ENUM('Dep1', 'Dep2', 'Dep3', 'Dep4') NOT NULL,
  room        VARCHAR(10)  NOT NULL
);

-- умови використання
CREATE TABLE licenses (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,             -- e.g. 'MIT'
  conditions  TEXT         NOT NULL
);

CREATE TABLE software (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  author      VARCHAR(100) NOT NULL,
  license_id  INT          NOT NULL,
  annotation  TEXT,
  type        VARCHAR(50) NOT NULL,
  version     VARCHAR(20)  NOT NULL,
  FOREIGN KEY (license_id) REFERENCES licenses(id)
);

CREATE TABLE distributions (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  software_id INT          NOT NULL,
  location    VARCHAR(255) NOT NULL,             -- path or URL
  size_mb     INT          NOT NULL,
  FOREIGN KEY (software_id) REFERENCES software(id)
);

-- expires_on = NULL - no end date.
CREATE TABLE installations (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  software_id  INT  NOT NULL,
  computer_id  INT  NOT NULL,
  installed_on DATE NOT NULL,
  expires_on   DATE NULL,
  FOREIGN KEY (software_id) REFERENCES software(id),
  FOREIGN KEY (computer_id) REFERENCES computers(id)
);


CREATE TABLE usage_logs (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  user_id         INT      NOT NULL,
  installation_id INT      NOT NULL,
  used_at         DATETIME NOT NULL,
  FOREIGN KEY (user_id)         REFERENCES users(id),
  FOREIGN KEY (installation_id) REFERENCES installations(id)
);

-- example data



INSERT INTO users (name, surname, department, role) VALUES
  ('Ivan',    'Petrenko',   'Dep1', 'Student'),     -- 1
  ('Olena',   'Kovalenko',  'Dep1', 'Student'),     -- 2
  ('Andriy',  'Shevchenko', 'Dep2', 'Student'),     -- 3
  ('Maria',   'Bondar',     'Dep3', 'Student'),     -- 4
  ('Petro',   'Melnyk',     'Dep1', 'Professor'),   -- 5
  ('Natalia', 'Tkachenko',  'Dep2', 'Professor'),   -- 6
  ('Oleh',    'Kravets',    'Dep4', 'Staff');       -- 7

INSERT INTO computers (code, department, room) VALUES
  ('PC-0301-01', 'Dep1', '301'),   -- 1
  ('PC-0301-02', 'Dep1', '301'),   -- 2
  ('PC-0302-01', 'Dep1', '302'),   -- 3
  ('PC-0210-01', 'Dep2', '210'),   -- 4
  ('PC-0115-01', 'Dep3', '115'),   -- 5
  ('PC-0404-01', 'Dep4', '404');   -- 6

INSERT INTO licenses (name, conditions) VALUES
  ('GPL v3',         'Free to use, change and share. Changed versions must also be GPL.'),   -- 1
  ('MIT',            'Free to use for any purpose. Keep the copyright notice.'),              -- 2
  ('Campus license', 'Only on faculty computers. For teaching and research only.'),           -- 3
  ('Educational',    'Free for students and professors. No commercial use.'),                 -- 4
  ('Freeware',       'Free to use. Changing or reselling is not allowed.');                   -- 5

INSERT INTO software (name, author, license_id, annotation, type, version) VALUES
  ('Visual Studio Code', 'Microsoft',               2, 'Lightweight code editor with extensions.',          'Code editor',          '1.95'),    -- 1
  ('IntelliJ IDEA',      'JetBrains',               4, 'IDE for Java and Kotlin.',                          'IDE',                  '2025.2'),  -- 2
  ('GHC',                'Haskell community',       1, 'Glasgow Haskell Compiler.',                         'Compiler',             '9.10.3'),  -- 3
  ('MySQL Workbench',    'Oracle',                  1, 'Visual tool for designing and querying databases.', 'Database tool',        '8.0'),     -- 4
  ('LibreOffice',        'The Document Foundation', 1, 'Office suite: documents, spreadsheets, slides.',    'Office suite',         '25.2'),    -- 5
  ('Firefox',            'Mozilla',                 5, 'Web browser.',                                      'Web browser',          '133'),     -- 6
  ('MATLAB',             'MathWorks',               3, 'Numerical computing environment.',                  'Numerical computing',  'R2025b'),  -- 7
  ('Git',                'Git community',           1, 'Version control system.',                           'Version control',      '2.47');    -- 8

INSERT INTO distributions (software_id, location, size_mb) VALUES
  (1, '\\\\fileserver\\soft\\vscode-1.95-setup.exe',            95),
  (2, '\\\\fileserver\\soft\\ideaIU-2025.2.exe',               980),
  (3, 'https://www.haskell.org/ghcup/',                          0),
  (4, '\\\\fileserver\\soft\\mysql-workbench-8.0.msi',          45),
  (5, '\\\\fileserver\\soft\\LibreOffice_25.2_Win_x86-64.msi', 350),
  (6, 'https://www.mozilla.org/firefox/',                        0),
  (7, '\\\\fileserver\\soft\\matlab_R2025b_win64.zip',        3200),
  (7, 'D:\\backup\\matlab_R2025b_win64.zip',                  3200),
  (8, '\\\\fileserver\\soft\\Git-2.47-64-bit.exe',              65);

INSERT INTO installations (software_id, computer_id, installed_on, expires_on) VALUES
  (1, 1, '2026-09-01', NULL),           -- 1  VS Code     on PC-0301-01
  (1, 2, '2026-09-01', NULL),           -- 2  VS Code     on PC-0301-02
  (2, 1, '2026-09-01', '2027-08-31'),   -- 3  IntelliJ    on PC-0301-01
  (3, 2, '2026-09-02', NULL),           -- 4  GHC         on PC-0301-02
  (3, 3, '2026-09-02', NULL),           -- 5  GHC         on PC-0302-01
  (4, 3, '2026-09-03', NULL),           -- 6  Workbench   on PC-0302-01
  (5, 4, '2026-09-01', NULL),           -- 7  LibreOffice on PC-0210-01
  (6, 4, '2026-09-01', NULL),           -- 8  Firefox     on PC-0210-01
  (7, 4, '2026-09-05', '2026-12-31'),   -- 9  MATLAB      on PC-0210-01
  (7, 5, '2026-09-05', '2026-12-31'),   -- 10 MATLAB      on PC-0115-01
  (6, 5, '2026-09-01', NULL),           -- 11 Firefox     on PC-0115-01
  (5, 6, '2026-09-01', NULL),           -- 12 LibreOffice on PC-0404-01
  (8, 1, '2026-09-01', NULL),           -- 13 Git         on PC-0301-01
  (7, 3, '2025-09-01', '2026-06-30');   -- 14 MATLAB      on PC-0302-01 (expired)

INSERT INTO usage_logs (user_id, installation_id, used_at) VALUES
  (1, 1,  '2026-10-05 09:00'),
  (1, 13, '2026-10-05 09:10'),
  (2, 2,  '2026-10-06 13:00'),
  (5, 3,  '2026-10-07 08:30'),
  (3, 9,  '2026-10-12 11:00'),
  (7, 12, '2026-10-14 10:00'),
  (1, 4,  '2026-11-02 10:40'),
  (2, 5,  '2026-11-05 09:00'),
  (5, 1,  '2026-11-06 14:00'),
  (1, 2,  '2026-11-09 09:00'),
  (3, 9,  '2026-11-10 11:00'),
  (6, 9,  '2026-11-11 10:00'),
  (4, 10, '2026-11-12 15:00'),
  (4, 11, '2026-11-12 16:35'),
  (7, 7,  '2026-11-13 09:00'),
  (7, 8,  '2026-11-13 11:05'),
  (2, 6,  '2026-11-16 10:00'),
  (5, 13, '2026-11-18 12:00'),
  (2, 1,  '2026-11-20 14:30'),
  (1, 4,  '2026-11-27 09:00');