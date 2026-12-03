-- StockLine | Esquema y datos iniciales para MySQL 8.0
-- Generado a partir del prototipo HTML/JavaScript compartido.
-- IMPORTANTE: el prototipo original guarda datos en localStorage; este script
-- reconstruye esa estructura en MySQL y carga los registros de demostración.
-- En MySQL Workbench: abrir este archivo y ejecutar el script completo.

CREATE DATABASE IF NOT EXISTS stockline
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE stockline;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS evidence_files;
DROP TABLE IF EXISTS movements;
DROP TABLE IF EXISTS stock;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS warehouses;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS role_permissions;
DROP TABLE IF EXISTS permissions;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE roles (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE permissions (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(60) NOT NULL UNIQUE,
  label VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE role_permissions (
  role_id BIGINT UNSIGNED NOT NULL,
  permission_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_rp_role FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
  CONSTRAINT fk_rp_permission FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role_id BIGINT UNSIGNED NOT NULL,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(id)
) ENGINE=InnoDB;

CREATE TABLE categories (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE warehouses (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE products (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(50) NOT NULL UNIQUE,
  name VARCHAR(180) NOT NULL,
  category_id BIGINT UNSIGNED NOT NULL,
  price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT chk_products_price CHECK (price >= 0),
  CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id)
) ENGINE=InnoDB;

CREATE TABLE stock (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT UNSIGNED NOT NULL,
  warehouse_id BIGINT UNSIGNED NOT NULL,
  qty DECIMAL(14,3) NOT NULL DEFAULT 0,
  CONSTRAINT chk_stock_qty CHECK (qty >= 0),
  CONSTRAINT uq_stock_product_warehouse UNIQUE (product_id, warehouse_id),
  CONSTRAINT fk_stock_product FOREIGN KEY (product_id) REFERENCES products(id),
  CONSTRAINT fk_stock_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(id)
) ENGINE=InnoDB;

CREATE TABLE movements (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  movement_date DATETIME NOT NULL,
  movement_type ENUM('in','out','transfer') NOT NULL,
  product_id BIGINT UNSIGNED NOT NULL,
  source_warehouse_id BIGINT UNSIGNED NULL,
  destination_warehouse_id BIGINT UNSIGNED NULL,
  qty DECIMAL(14,3) NOT NULL,
  user_id BIGINT UNSIGNED NULL,
  user_name_snapshot VARCHAR(120) NOT NULL,
  notes VARCHAR(500) NULL,
  CONSTRAINT chk_movement_qty CHECK (qty > 0),
  CONSTRAINT chk_movement_warehouses CHECK (
    (movement_type='in' AND source_warehouse_id IS NULL AND destination_warehouse_id IS NOT NULL) OR
    (movement_type='out' AND source_warehouse_id IS NOT NULL AND destination_warehouse_id IS NULL) OR
    (movement_type='transfer' AND source_warehouse_id IS NOT NULL AND destination_warehouse_id IS NOT NULL AND source_warehouse_id <> destination_warehouse_id)
  ),
  CONSTRAINT fk_mov_product FOREIGN KEY (product_id) REFERENCES products(id),
  CONSTRAINT fk_mov_source FOREIGN KEY (source_warehouse_id) REFERENCES warehouses(id),
  CONSTRAINT fk_mov_destination FOREIGN KEY (destination_warehouse_id) REFERENCES warehouses(id),
  CONSTRAINT fk_mov_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_movements_date (movement_date),
  INDEX idx_movements_product (product_id)
) ENGINE=InnoDB;

CREATE TABLE evidence_files (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  path VARCHAR(500) NOT NULL UNIQUE,
  item_type ENUM('dir','file') NOT NULL,
  content LONGTEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

START TRANSACTION;

-- Roles
INSERT INTO roles (id,name) VALUES
  (1,'Admin'),(2,'Operador'),(3,'Auditor'),(4,'Almacenista');

-- Permisos
INSERT INTO permissions (id,code,label) VALUES
  (1,'products','Productos'),(2,'categories','Categorías'),
  (3,'warehouses','Almacenes'),(4,'movements','Movimientos'),
  (5,'users','Usuarios'),(6,'roles','Roles'),
  (7,'files','Archivos'),(8,'reports','Informes');

-- Asignación de permisos equivalente al arreglo PERMS del prototipo
INSERT INTO role_permissions (role_id,permission_id) VALUES
  (1,1),
  (1,2),
  (1,3),
  (1,4),
  (1,5),
  (1,6),
  (1,7),
  (1,8),
  (2,1),
  (2,2),
  (2,3),
  (2,4),
  (2,7),
  (2,8),
  (3,4),
  (3,7),
  (3,8),
  (4,1),
  (4,4),
  (4,7);

-- Usuarios de demostración.
-- El hash corresponde al algoritmo simple del prototipo, NO es apto para producción.
INSERT INTO users (id,name,email,password_hash,role_id) VALUES
  (1,'Admin','admin@demo.com','1a4lh3u',1),
  (2,'Olga Operadora','op@demo.com','30czii',2),
  (3,'Marco Auditor','audit@demo.com','8c4uns',3),
  (4,'Carlos Almacén','almacen@demo.com','lpror9',4);

-- Credenciales demo: admin@demo.com/admin123 | op@demo.com/op123
-- audit@demo.com/audit123 | almacen@demo.com/alm123

-- Categorías
INSERT INTO categories (id,name) VALUES
  (1,'Electrónica'),
  (2,'Herramientas'),
  (3,'Ferretería'),
  (4,'Oficina'),
  (5,'Iluminación'),
  (6,'Seguridad'),
  (7,'Redes y Conectividad'),
  (8,'Empaque');

-- Almacenes
INSERT INTO warehouses (id,name) VALUES
  (1,'Principal'),
  (2,'Norte'),
  (3,'Sur'),
  (4,'Tienda Centro'),
  (5,'CEDIS Bajío');

-- Productos
INSERT INTO products (id,sku,name,category_id,price) VALUES
  (1,'EL-100','Cable USB-C 2m',1,6.5),
  (2,'EL-101','Cargador 65W GaN',1,24),
  (3,'EL-102','Audífonos Bluetooth',1,32.9),
  (4,'EL-103','Batería externa 20000mAh',1,29),
  (5,'EL-104','Multímetro digital',1,27.5),
  (6,'TL-200','Taladro inalámbrico 18V',2,89),
  (7,'TL-201','Juego de destornilladores (12 pzas)',2,15.5),
  (8,'TL-202','Sierra circular 7-1/4"',2,119),
  (9,'TL-203','Flexómetro 5m',2,4.8),
  (10,'TL-204','Llave estilson 14"',2,18.2),
  (11,'FE-300','Tornillos 1" (caja 100)',3,3.2),
  (12,'FE-301','Tuercas M8 (caja 100)',3,2.9),
  (13,'FE-302','Cinta teflón',3,0.9),
  (14,'FE-303','Candado de acero 50mm',3,7.4),
  (15,'FE-304','Taquete expansivo 3/8" (caja 50)',3,5.4),
  (16,'OF-400','Resma papel carta (500 hojas)',4,5.9),
  (17,'OF-401','Marcadores permanentes (pack 12)',4,8.3),
  (18,'OF-402','Engrapadora metálica',4,6.1),
  (19,'OF-403','Archivero metálico 3 gavetas',4,74),
  (20,'OF-404','Cinta canela 48mm x 150m',4,2.4),
  (21,'IL-500','Foco LED 9W luz fría',5,1.8),
  (22,'IL-501','Lámpara de escritorio LED',5,19.9),
  (23,'IL-502','Reflector LED 50W exterior',5,22),
  (24,'IL-503','Tira LED 5m RGB',5,12.5),
  (25,'SE-600','Cámara IP interior 1080p',6,38),
  (26,'SE-601','Casco de seguridad dieléctrico',6,9.5),
  (27,'SE-602','Guantes de trabajo nitrilo',6,3.4),
  (28,'SE-603','Extintor PQS 2kg',6,31),
  (29,'RD-700','Cable UTP Cat6 gris (rollo 305m)',7,94),
  (30,'RD-701','Switch de escritorio 8 puertos Gigabit',7,26.5),
  (31,'RD-702','Conector RJ45 Cat6 (bolsa 100)',7,11.2),
  (32,'EM-800','Caja de cartón reforzada 40x30x25cm',8,1.6),
  (33,'EM-801','Rollo película stretch 18"',8,9.8);

-- Existencias iniciales: misma regla de generación que el prototipo.
INSERT INTO stock (id,product_id,warehouse_id,qty) VALUES
  (1,1,1,102),
  (2,1,2,20),
  (3,1,3,73),
  (4,1,5,44),
  (5,2,1,139),
  (6,2,2,57),
  (7,2,4,28),
  (8,2,5,81),
  (9,3,1,41),
  (10,3,3,12),
  (11,3,4,65),
  (12,3,5,118),
  (13,4,2,131),
  (14,4,3,49),
  (15,4,4,102),
  (16,4,5,20),
  (17,5,1,115),
  (18,5,2,33),
  (19,5,3,86),
  (20,5,4,139),
  (21,6,1,17),
  (22,6,2,70),
  (23,6,3,123),
  (24,6,5,94),
  (25,7,1,2),
  (26,7,2,2),
  (27,7,4,2),
  (28,7,5,2),
  (29,8,1,91),
  (30,8,3,62),
  (31,8,4,115),
  (32,8,5,33),
  (33,9,2,46),
  (34,9,3,99),
  (35,9,4,17),
  (36,9,5,70),
  (37,10,1,30),
  (38,10,2,83),
  (39,10,3,136),
  (40,10,4,54),
  (41,11,1,67),
  (42,11,2,120),
  (43,11,3,38),
  (44,11,5,144),
  (45,12,1,104),
  (46,12,2,22),
  (47,12,4,128),
  (48,12,5,46),
  (49,13,1,141),
  (50,13,3,112),
  (51,13,4,30),
  (52,13,5,83),
  (53,14,2,2),
  (54,14,3,2),
  (55,14,4,2),
  (56,14,5,2),
  (57,15,1,80),
  (58,15,2,133),
  (59,15,3,51),
  (60,15,4,104),
  (61,16,1,117),
  (62,16,2,35),
  (63,16,3,88),
  (64,16,5,59),
  (65,17,1,19),
  (66,17,2,72),
  (67,17,4,43),
  (68,17,5,96),
  (69,18,1,56),
  (70,18,3,27),
  (71,18,4,80),
  (72,18,5,133),
  (73,19,2,146),
  (74,19,3,64),
  (75,19,4,117),
  (76,19,5,35),
  (77,20,1,130),
  (78,20,2,48),
  (79,20,3,101),
  (80,20,4,19),
  (81,21,1,2),
  (82,21,2,2),
  (83,21,3,2),
  (84,21,5,2),
  (85,22,1,69),
  (86,22,2,122),
  (87,22,4,93),
  (88,22,5,146),
  (89,23,1,106),
  (90,23,3,77),
  (91,23,4,130),
  (92,23,5,48),
  (93,24,2,61),
  (94,24,3,114),
  (95,24,4,32),
  (96,24,5,85),
  (97,25,1,45),
  (98,25,2,98),
  (99,25,3,16),
  (100,25,4,69),
  (101,26,1,82),
  (102,26,2,135),
  (103,26,3,53),
  (104,26,5,24),
  (105,27,1,119),
  (106,27,2,37),
  (107,27,4,143),
  (108,27,5,61),
  (109,28,1,2),
  (110,28,3,2),
  (111,28,4,2),
  (112,28,5,2),
  (113,29,2,111),
  (114,29,3,29),
  (115,29,4,82),
  (116,29,5,135),
  (117,30,1,95),
  (118,30,2,13),
  (119,30,3,66),
  (120,30,4,119),
  (121,31,1,132),
  (122,31,2,50),
  (123,31,3,103),
  (124,31,5,74),
  (125,32,1,34),
  (126,32,2,87),
  (127,32,4,58),
  (128,32,5,111),
  (129,33,1,71),
  (130,33,3,42),
  (131,33,4,95),
  (132,33,5,13);

-- Movimientos de demostración: 36 registros con fechas relativas a la ejecución.
INSERT INTO movements (movement_date,movement_type,product_id,source_warehouse_id,destination_warehouse_id,qty,user_id,user_name_snapshot) VALUES
  (DATE_SUB(NOW(), INTERVAL 36*2 HOUR),'in',1,NULL,2,2,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 35*2 HOUR),'out',6,2,NULL,3,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 34*2 HOUR),'transfer',11,3,4,4,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 33*2 HOUR),'in',16,NULL,5,5,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 32*2 HOUR),'out',21,5,NULL,6,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 31*2 HOUR),'transfer',26,1,2,7,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 30*2 HOUR),'in',31,NULL,3,8,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 29*2 HOUR),'out',3,3,NULL,9,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 28*2 HOUR),'transfer',8,4,5,2,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 27*2 HOUR),'in',13,NULL,1,3,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 26*2 HOUR),'out',18,1,NULL,4,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 25*2 HOUR),'transfer',23,2,3,5,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 24*2 HOUR),'in',28,NULL,4,6,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 23*2 HOUR),'out',33,4,NULL,7,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 22*2 HOUR),'transfer',5,5,1,8,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 21*2 HOUR),'in',10,NULL,2,9,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 20*2 HOUR),'out',15,2,NULL,2,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 19*2 HOUR),'transfer',20,3,4,3,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 18*2 HOUR),'in',25,NULL,5,4,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 17*2 HOUR),'out',30,5,NULL,5,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 16*2 HOUR),'transfer',2,1,2,6,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 15*2 HOUR),'in',7,NULL,3,7,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 14*2 HOUR),'out',12,3,NULL,8,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 13*2 HOUR),'transfer',17,4,5,9,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 12*2 HOUR),'in',22,NULL,1,2,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 11*2 HOUR),'out',27,1,NULL,3,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 10*2 HOUR),'transfer',32,2,3,4,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 9*2 HOUR),'in',4,NULL,4,5,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 8*2 HOUR),'out',9,4,NULL,6,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 7*2 HOUR),'transfer',14,5,1,7,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 6*2 HOUR),'in',19,NULL,2,8,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 5*2 HOUR),'out',24,2,NULL,9,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 4*2 HOUR),'transfer',29,3,4,2,4,'Carlos Almacén'),
  (DATE_SUB(NOW(), INTERVAL 3*2 HOUR),'in',1,NULL,5,3,1,'Admin'),
  (DATE_SUB(NOW(), INTERVAL 2*2 HOUR),'out',6,5,NULL,4,2,'Olga Operadora'),
  (DATE_SUB(NOW(), INTERVAL 1*2 HOUR),'transfer',11,1,2,5,4,'Carlos Almacén');

-- Carpetas y archivos de evidencia de ejemplo.
INSERT INTO evidence_files (id,path,item_type,content) VALUES
  (1,'/evidence','dir',NULL),
  (2,'/evidence/recepciones','dir',NULL),
  (3,'/evidence/auditorias','dir',NULL),
  (4,'/evidence/recepciones/acta_1042.txt','file','data:text/plain;base64,QWN0YSBkZSByZWNlcGNpw7NuICMxMDQyCkFsbWFjw6luOiBQcmluY2lwYWwKRXN0YXR1czogVmVyaWZpY2FkbyBzaW4gaW5jaWRlbmNpYXM='),
  (5,'/evidence/auditorias/conteo_mensual.csv','file','data:text/csv;base64,U0tVLENvbnRlbyxEaWZlcmVuY2lhCkVMLTEwMCw0NSwwClRMLTIwMCwxOCwtMQ==');

COMMIT;

-- Consultas de comprobación
SELECT COUNT(*) AS total_usuarios FROM users;
SELECT COUNT(*) AS total_productos FROM products;
SELECT COUNT(*) AS total_almacenes FROM warehouses;
SELECT COUNT(*) AS lineas_existencia, SUM(qty) AS unidades_totales FROM stock;
SELECT movement_type, COUNT(*) AS movimientos FROM movements GROUP BY movement_type;


-- RESPALDO FUTURO (ejecutar desde terminal, no dentro del editor SQL):
-- mysqldump -u TU_USUARIO -p --databases stockline > stockline_backup.sql
-- RESTAURACIÓN:
-- mysql -u TU_USUARIO -p < stockline_backup.sql
