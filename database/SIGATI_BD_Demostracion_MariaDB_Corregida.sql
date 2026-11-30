-- SIGATI | Importacion para MariaDB 11.8 en alwaysdata
-- Exportado desde MySQL 8.4.3; tablas reordenadas por dependencias.
-- Seleccionar en phpMyAdmin la base sigati-demo_sigati_db ANTES de importar.
-- No incluye CREATE DATABASE ni USE; no ejecutarlo sobre otra base.
-- Solo contiene datos del laboratorio academico; mantener el archivo privado.
SET NAMES utf8mb4;
SET SESSION FOREIGN_KEY_CHECKS = 0;
SET SESSION SQL_MODE = 'NO_AUTO_VALUE_ON_ZERO';


-- ===== CREACION DE TABLAS (dependencias antes de referencias) =====

-- Volcando estructura para tabla sigati_db.roles
CREATE TABLE IF NOT EXISTS `roles` (
  `id_rol` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_rol`),
  UNIQUE KEY `nombre` (`nombre`),
  CONSTRAINT `chk_roles_nombre` CHECK ((char_length(trim(`nombre`)) > 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.servicios
CREATE TABLE IF NOT EXISTS `servicios` (
  `id_servicio` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `criticidad` tinyint NOT NULL DEFAULT '1',
  `descripcion` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_servicio`),
  UNIQUE KEY `nombre` (`nombre`),
  CONSTRAINT `chk_servicios_criticidad` CHECK ((`criticidad` between 1 and 3))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.categorias
CREATE TABLE IF NOT EXISTS `categorias` (
  `id_categoria` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_categoria`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.prioridades
CREATE TABLE IF NOT EXISTS `prioridades` (
  `id_prioridad` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `puntaje` tinyint NOT NULL,
  `descripcion` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_prioridad`),
  UNIQUE KEY `nombre` (`nombre`),
  UNIQUE KEY `puntaje` (`puntaje`),
  CONSTRAINT `chk_prioridades_puntaje` CHECK ((`puntaje` between 1 and 3))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.estados
CREATE TABLE IF NOT EXISTS `estados` (
  `id_estado` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_estado`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.usuarios
CREATE TABLE IF NOT EXISTS `usuarios` (
  `id_usuario` int NOT NULL AUTO_INCREMENT,
  `id_rol` int NOT NULL,
  `id_servicio` int DEFAULT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `clave_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `correo` (`correo`),
  KEY `fk_usuarios_roles` (`id_rol`),
  KEY `fk_usuarios_servicios` (`id_servicio`),
  CONSTRAINT `fk_usuarios_roles` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id_rol`),
  CONSTRAINT `fk_usuarios_servicios` FOREIGN KEY (`id_servicio`) REFERENCES `servicios` (`id_servicio`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.activos
CREATE TABLE IF NOT EXISTS `activos` (
  `id_activo` int NOT NULL AUTO_INCREMENT,
  `id_servicio` int NOT NULL,
  `codigo` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `marca` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `modelo` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ubicacion` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Operativo',
  `fecha_registro` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_activo`),
  UNIQUE KEY `codigo` (`codigo`),
  KEY `fk_activos_servicios` (`id_servicio`),
  CONSTRAINT `fk_activos_servicios` FOREIGN KEY (`id_servicio`) REFERENCES `servicios` (`id_servicio`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.tickets
CREATE TABLE IF NOT EXISTS `tickets` (
  `id_ticket` int NOT NULL AUTO_INCREMENT,
  `id_usuario` int NOT NULL,
  `id_servicio` int NOT NULL,
  `id_categoria` int NOT NULL,
  `id_prioridad` int NOT NULL,
  `id_estado` int NOT NULL,
  `id_activo` int DEFAULT NULL,
  `asunto` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `gravedad` tinyint NOT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `solucion` text COLLATE utf8mb4_unicode_ci,
  `fecha_cierre` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id_ticket`),
  KEY `fk_tickets_usuarios` (`id_usuario`),
  KEY `fk_tickets_servicios` (`id_servicio`),
  KEY `fk_tickets_categorias` (`id_categoria`),
  KEY `fk_tickets_prioridades` (`id_prioridad`),
  KEY `fk_tickets_estados` (`id_estado`),
  KEY `fk_tickets_activos` (`id_activo`),
  CONSTRAINT `fk_tickets_activos` FOREIGN KEY (`id_activo`) REFERENCES `activos` (`id_activo`),
  CONSTRAINT `fk_tickets_categorias` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id_categoria`),
  CONSTRAINT `fk_tickets_estados` FOREIGN KEY (`id_estado`) REFERENCES `estados` (`id_estado`),
  CONSTRAINT `fk_tickets_prioridades` FOREIGN KEY (`id_prioridad`) REFERENCES `prioridades` (`id_prioridad`),
  CONSTRAINT `fk_tickets_servicios` FOREIGN KEY (`id_servicio`) REFERENCES `servicios` (`id_servicio`),
  CONSTRAINT `fk_tickets_usuarios` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`),
  CONSTRAINT `chk_tickets_gravedad` CHECK ((`gravedad` between 1 and 3))
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.asignaciones
CREATE TABLE IF NOT EXISTS `asignaciones` (
  `id_asignacion` int NOT NULL AUTO_INCREMENT,
  `id_ticket` int NOT NULL,
  `id_tecnico` int NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `vigente` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id_asignacion`),
  KEY `fk_asignaciones_tickets` (`id_ticket`),
  KEY `fk_asignaciones_tecnicos` (`id_tecnico`),
  CONSTRAINT `fk_asignaciones_tecnicos` FOREIGN KEY (`id_tecnico`) REFERENCES `usuarios` (`id_usuario`),
  CONSTRAINT `fk_asignaciones_tickets` FOREIGN KEY (`id_ticket`) REFERENCES `tickets` (`id_ticket`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.comentarios
CREATE TABLE IF NOT EXISTS `comentarios` (
  `id_comentario` int NOT NULL AUTO_INCREMENT,
  `id_ticket` int NOT NULL,
  `id_usuario` int NOT NULL,
  `texto` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_comentario`),
  KEY `fk_comentarios_tickets` (`id_ticket`),
  KEY `fk_comentarios_usuarios` (`id_usuario`),
  CONSTRAINT `fk_comentarios_tickets` FOREIGN KEY (`id_ticket`) REFERENCES `tickets` (`id_ticket`),
  CONSTRAINT `fk_comentarios_usuarios` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando estructura para tabla sigati_db.movimientos_ticket
CREATE TABLE IF NOT EXISTS `movimientos_ticket` (
  `id_movimiento` int NOT NULL AUTO_INCREMENT,
  `id_ticket` int NOT NULL,
  `id_usuario` int NOT NULL,
  `tipo_cambio` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `detalle` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_movimiento`),
  KEY `fk_movimientos_tickets` (`id_ticket`),
  KEY `fk_movimientos_usuarios` (`id_usuario`),
  CONSTRAINT `fk_movimientos_tickets` FOREIGN KEY (`id_ticket`) REFERENCES `tickets` (`id_ticket`),
  CONSTRAINT `fk_movimientos_usuarios` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=98 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== INSERCION DE DATOS FICTICIOS =====

-- Volcando datos para la tabla sigati_db.roles: ~3 rows (aproximadamente)
INSERT INTO `roles` (`id_rol`, `nombre`, `descripcion`) VALUES
	(1, 'Solicitante', 'Funcionario que registra tickets'),
	(2, 'Tecnico TI', 'Personal encargado de soporte'),
	(3, 'Administrador TI', 'Gestiona el sistema');

-- Volcando datos para la tabla sigati_db.servicios: ~6 rows (aproximadamente)
INSERT INTO `servicios` (`id_servicio`, `nombre`, `criticidad`, `descripcion`, `activo`) VALUES
	(1, 'Urgencia', 3, 'Unidad hospitalaria simulada', 1),
	(2, 'Maternidad', 2, 'Unidad hospitalaria simulada', 1),
	(3, 'Pediatria', 3, 'Unidad hospitalaria simulada', 1),
	(4, 'Hospitalizados', 3, 'Unidad hospitalaria simulada', 1),
	(5, 'Administracion', 1, 'Area administrativa simulada', 1),
	(6, 'UTD', 2, 'Unidad de tratamiento simulada', 1);

-- Volcando datos para la tabla sigati_db.categorias: ~6 rows (aproximadamente)
INSERT INTO `categorias` (`id_categoria`, `nombre`, `descripcion`, `activo`) VALUES
	(1, 'Computador', 'Problemas con equipos informaticos', 1),
	(2, 'Impresora', 'Problemas de impresion', 1),
	(3, 'Conectividad', 'Problemas de red', 1),
	(4, 'Software', 'Problemas con aplicaciones', 1),
	(5, 'Correo', 'Problemas con correo electronico', 1),
	(6, 'Otro', 'Otros problemas informaticos', 1);

-- Volcando datos para la tabla sigati_db.prioridades: ~3 rows (aproximadamente)
INSERT INTO `prioridades` (`id_prioridad`, `nombre`, `puntaje`, `descripcion`) VALUES
	(1, 'Normal', 1, 'Incidencia de prioridad normal'),
	(2, 'Alta', 2, 'Incidencia de prioridad alta'),
	(3, 'Critica', 3, 'Incidencia de prioridad critica');

-- Volcando datos para la tabla sigati_db.estados: ~3 rows (aproximadamente)
INSERT INTO `estados` (`id_estado`, `nombre`, `descripcion`) VALUES
	(1, 'Abierto', 'Solicitud registrada'),
	(2, 'En atencion', 'Solicitud en proceso'),
	(3, 'Cerrado', 'Solicitud solucionada');

-- Volcando datos para la tabla sigati_db.usuarios: ~18 rows (aproximadamente)
INSERT INTO `usuarios` (`id_usuario`, `id_rol`, `id_servicio`, `nombre`, `correo`, `clave_hash`, `activo`, `fecha_creacion`) VALUES
	(1, 1, 1, 'Funcionario Demo', 'funcionario@demo.local', 'scrypt:32768:8:1$8P8AJk5QHqqci6ZI$71a8c87b044e0aba6507837f543ad546f7ad1cf1b3b9f1459e50dea06c55de3a46e8d703081a7ab6ca81d16e23731f3ee9b242e3b80fbf77b6c4fcdb79233174', 1, '2026-11-11 04:39:48'),
	(2, 2, NULL, 'Técnico Demo', 'tecnico@demo.local', 'scrypt:32768:8:1$qineEapghLjgMLmI$fff0b6ac4dce147bac4dc2167a09aa3b5d93f4bc086e8ee5df06fe4b68eba90d7c68c135b85ba219b6d9095f7f7cd93a59d00ba78ce069e9a7afacc45c9bea2c', 1, '2026-11-11 04:39:48'),
	(3, 3, NULL, 'Administrador Demo', 'admin@demo.local', 'scrypt:32768:8:1$eLWKyDGjM1AAWZ9L$9a6251e3f581683d97c0dd44b734bc1b93a558bc61402001b2e2b2d63004040f3a2c09309b3bd598d29a9872a508a3199151a469d0a9022cacdc87b5a070d953', 1, '2026-11-11 04:39:48'),
	(4, 1, 1, 'Funcionario Simulado 01', 'funcionario01@sigati.test', 'scrypt:32768:8:1$RqMzhoWE70hyUvq0$2a16e37159e31de7e43d3811fb99d1281e05cd462966a03d9332ecf84785266e14914c86bb4b961690fa719a43d23795a7e6e7769497d47247e57d36ce55e590', 1, '2026-11-19 03:37:14'),
	(5, 1, 2, 'Funcionario Simulado 02', 'funcionario02@sigati.test', 'scrypt:32768:8:1$MEDqgTW2IfUbwqQc$e9f78537cdd4db7c4712eb4f7f3813b99b0d8e9fd575b63ef34a61b1ab56f0388bf896263b3104b72bceea3d391a2c4405bd2102de854bd3ebd4c9ad038770e8', 1, '2026-11-19 03:37:14'),
	(6, 1, 3, 'Funcionario Simulado 03', 'funcionario03@sigati.test', 'scrypt:32768:8:1$CGfCAQ5q9npkySaK$977701ae4c231c6827dfc3729e37e739130f8e016b21d834d31f252353b4d5e1223ede327f9bdc62495b524d56b217ab72671358dfb241ac0872c11c0a474f1e', 1, '2026-11-19 03:37:14'),
	(7, 1, 4, 'Funcionario Simulado 04', 'funcionario04@sigati.test', 'scrypt:32768:8:1$mdAROjhWomeop4Od$d5c5a20c22c1f9bd0a933eb00b9290d8b4380485bbc583dd18092a0f18b8a29bf2ec37bb0b2d01bfec78df3dae4a211a80f005c32bf948df1926e8d44c8cff7d', 1, '2026-11-19 03:37:14'),
	(8, 1, 5, 'Funcionario Simulado 05', 'funcionario05@sigati.test', 'scrypt:32768:8:1$07Flq1F5iPZphc0M$cbc397120c5d76720459db58508224d6b1e93fe74dc02a30e1be55e1c396212230fbfd590a34c29103f0b1952899cda73fd45fa59ae04748f28d0818110bf53b', 1, '2026-11-19 03:37:14'),
	(9, 1, 6, 'Funcionario Simulado 06', 'funcionario06@sigati.test', 'scrypt:32768:8:1$IfTQeSLbPtxeuwD6$8accab68318d045963a335f4041375e3546fbedcc1d0e6f767ad01cc4f143f61b07d2a16859c0ed8a307fd8bddb93d349ace3231ae2717cc59a7aca1b59c62d3', 1, '2026-11-19 03:37:14'),
	(10, 1, 1, 'Funcionario Simulado 07', 'funcionario07@sigati.test', 'scrypt:32768:8:1$lTYKEcbLbpXjjDMY$5f9b25813310bf5f130e9550d52101615d793ed00a509a978d305f9a2631c1c76c838a8e0986abe4ad73a6188499abdd44e96458e024dd59312d6ff25039f667', 1, '2026-11-19 03:37:14'),
	(11, 1, 2, 'Funcionario Simulado 08', 'funcionario08@sigati.test', 'scrypt:32768:8:1$wCEuKIxTb816CBGS$3f62b38db5896d06a476dce4deca479a86e5b7a6e174c31f4cf9f060f58fffa951321e3401102ad028972db10d55969a33c4e5b98d54db658e0eba183e53125f', 1, '2026-11-19 03:37:15'),
	(12, 1, 3, 'Funcionario Simulado 09', 'funcionario09@sigati.test', 'scrypt:32768:8:1$KIXIa9ZBTlhZ1HXM$80f3172697876d77b26489494ea447be84d3797336ce080c563130fd5851ca6ff074de936f94ae731fddd1d71e7d51a5a110dcc31c08aa44f35009142ad87e22', 1, '2026-11-19 03:37:15'),
	(13, 1, 4, 'Funcionario Simulado 10', 'funcionario10@sigati.test', 'scrypt:32768:8:1$9eRi7mxyS7eFArhD$1c9322341148cf91f48c625b69c5a695e45c244feba3e4b35145cb05c9f1892e0f7a36bf91296876742b10ab1fd6130564d95601a95cae740e32e505e5f6e64c', 1, '2026-11-19 03:37:15'),
	(14, 2, NULL, 'Técnico Simulado 01', 'tecnico01@sigati.test', 'scrypt:32768:8:1$HIpM5QHzvwJIN3rO$4af4519806e49a38c4f82eda75c9ab61ef4aca93e97f2536803354827c9132b7200459cca3bf404929972675d0ab76ac5f12933ea25959487f3fbdf027a44c23', 1, '2026-11-19 03:37:15'),
	(15, 2, NULL, 'Técnico Simulado 02', 'tecnico02@sigati.test', 'scrypt:32768:8:1$ERS41RAdGFcnFKiY$6df56db96597570c477a511cfecfff078424f546c5c4fd654d7fe4b5550ec88af624e2df93b40f87ce4b98a3ab73624829d952baea2ef5011067119a837d6b98', 1, '2026-11-19 03:37:15'),
	(16, 2, NULL, 'Técnico Simulado 03', 'tecnico03@sigati.test', 'scrypt:32768:8:1$Ln6YzNDH2myLdsGH$b7d51ac6654ed5349f3d7524a2ddf3880f7fc54c2685c4ade81035c40d6e90cfaee8eecaa1fdfd41b600a6d0337107a7f553b73e1bc9c4feed4d0fc3a1a61773', 1, '2026-11-19 03:37:15'),
	(17, 2, NULL, 'Técnico Simulado 04', 'tecnico04@sigati.test', 'scrypt:32768:8:1$l3FKwZoJ0ETjMH3X$dd8091c690d2d47d1f1113add86476f6aaf40f2269f6d2cb594937908de99e7e5fd161b1a5641994f8cf342472182fe0950f7519b0ce22d36708bb4f87646f13', 1, '2026-11-19 03:37:15'),
	(18, 2, NULL, 'Técnico Simulado 05', 'tecnico05@sigati.test', 'scrypt:32768:8:1$6wS94xdUgnpG9XiY$e6fe56df6f555a15b7f3f910fadfc78bd8c26506d4fcd9a43f19c596a3ac28526d6890ff84c9e42eb04bea272f39f4f9b3de8b6da1c0da6f9e5a0b960ceb3557', 1, '2026-11-19 03:37:15');

-- Volcando datos para la tabla sigati_db.activos: ~21 rows (aproximadamente)
INSERT INTO `activos` (`id_activo`, `id_servicio`, `codigo`, `tipo`, `marca`, `modelo`, `ubicacion`, `estado`, `fecha_registro`) VALUES
	(1, 1, 'PC-DEMO-01', 'Computador', 'Demo', 'Equipo ficticio', 'Unidad simulada', 'Operativo', '2026-11-11 04:39:48'),
	(2, 1, 'LAB-SIG-001', 'Computador', 'Marca simulada', 'Modelo laboratorio 01', 'Urgencia / Puesto 01', 'Operativo', '2026-11-19 03:37:15'),
	(3, 2, 'LAB-SIG-002', 'Computador', 'Marca simulada', 'Modelo laboratorio 02', 'Maternidad / Puesto 02', 'Operativo', '2026-11-19 03:37:15'),
	(4, 3, 'LAB-SIG-003', 'Impresora', 'Marca simulada', 'Modelo laboratorio 03', 'Pediatria / Puesto 03', 'Operativo', '2026-11-19 03:37:15'),
	(5, 4, 'LAB-SIG-004', 'Computador', 'Marca simulada', 'Modelo laboratorio 04', 'Hospitalizados / Puesto 04', 'Operativo', '2026-11-19 03:37:15'),
	(6, 5, 'LAB-SIG-005', 'Computador', 'Marca simulada', 'Modelo laboratorio 05', 'Administracion / Puesto 05', 'Operativo', '2026-11-19 03:37:15'),
	(7, 6, 'LAB-SIG-006', 'Impresora', 'Marca simulada', 'Modelo laboratorio 06', 'UTD / Puesto 06', 'Operativo', '2026-11-19 03:37:15'),
	(8, 1, 'LAB-SIG-007', 'Computador', 'Marca simulada', 'Modelo laboratorio 07', 'Urgencia / Puesto 07', 'Operativo', '2026-11-19 03:37:15'),
	(9, 2, 'LAB-SIG-008', 'Computador', 'Marca simulada', 'Modelo laboratorio 08', 'Maternidad / Puesto 08', 'Operativo', '2026-11-19 03:37:15'),
	(10, 3, 'LAB-SIG-009', 'Impresora', 'Marca simulada', 'Modelo laboratorio 09', 'Pediatria / Puesto 09', 'Operativo', '2026-11-19 03:37:15'),
	(11, 4, 'LAB-SIG-010', 'Computador', 'Marca simulada', 'Modelo laboratorio 10', 'Hospitalizados / Puesto 10', 'Operativo', '2026-11-19 03:37:15'),
	(12, 5, 'LAB-SIG-011', 'Computador', 'Marca simulada', 'Modelo laboratorio 11', 'Administracion / Puesto 11', 'Operativo', '2026-11-19 03:37:15'),
	(13, 6, 'LAB-SIG-012', 'Impresora', 'Marca simulada', 'Modelo laboratorio 12', 'UTD / Puesto 12', 'Operativo', '2026-11-19 03:37:15'),
	(14, 1, 'LAB-SIG-013', 'Computador', 'Marca simulada', 'Modelo laboratorio 13', 'Urgencia / Puesto 13', 'Operativo', '2026-11-19 03:37:15'),
	(15, 2, 'LAB-SIG-014', 'Computador', 'Marca simulada', 'Modelo laboratorio 14', 'Maternidad / Puesto 14', 'Operativo', '2026-11-19 03:37:15'),
	(16, 3, 'LAB-SIG-015', 'Impresora', 'Marca simulada', 'Modelo laboratorio 15', 'Pediatria / Puesto 15', 'Operativo', '2026-11-19 03:37:15'),
	(17, 4, 'LAB-SIG-016', 'Computador', 'Marca simulada', 'Modelo laboratorio 16', 'Hospitalizados / Puesto 16', 'Operativo', '2026-11-19 03:37:15'),
	(18, 5, 'LAB-SIG-017', 'Computador', 'Marca simulada', 'Modelo laboratorio 17', 'Administracion / Puesto 17', 'Operativo', '2026-11-19 03:37:15'),
	(19, 6, 'LAB-SIG-018', 'Impresora', 'Marca simulada', 'Modelo laboratorio 18', 'UTD / Puesto 18', 'Operativo', '2026-11-19 03:37:15'),
	(20, 1, 'LAB-SIG-019', 'Computador', 'Marca simulada', 'Modelo laboratorio 19', 'Urgencia / Puesto 19', 'Operativo', '2026-11-19 03:37:15'),
	(21, 2, 'LAB-SIG-020', 'Computador', 'Marca simulada', 'Modelo laboratorio 20', 'Maternidad / Puesto 20', 'Operativo', '2026-11-19 03:37:15');

-- Volcando datos para la tabla sigati_db.tickets: ~38 rows (aproximadamente)
INSERT INTO `tickets` (`id_ticket`, `id_usuario`, `id_servicio`, `id_categoria`, `id_prioridad`, `id_estado`, `id_activo`, `asunto`, `descripcion`, `gravedad`, `fecha_creacion`, `solucion`, `fecha_cierre`) VALUES
	(1, 1, 1, 3, 1, 3, 1, 'Problema de conectividad', 'el internet se va a cada rato', 3, '2026-11-11 04:50:00', 'cable de red en mal estado', '2026-11-16 04:57:30'),
	(2, 1, 1, 5, 2, 3, 1, 'Problema con correo', 'No puedo enviar o recibir correos electrónicos normalmente.', 2, '2026-11-11 04:53:51', 'se modifica a puerto 587', '2026-11-16 04:59:17'),
	(3, 1, 1, 4, 2, 3, NULL, 'Problema de software', 'Una aplicación presenta un error o no funciona correctamente.', 2, '2026-11-17 02:31:27', 'eliminar las cookies', '2026-11-17 02:52:36'),
	(4, 1, 1, 2, 1, 3, NULL, 'Problema con impresora', 'La impresora presenta un problema y no permite imprimir correctamente.', 1, '2026-11-17 04:47:28', 'toner bajo, se cambia por uno nuevo', '2026-11-17 05:12:00'),
	(5, 1, 1, 3, 3, 2, NULL, 'Problema de conectividad', 'No puedo conectarme a la red o utilizar un recurso de la red.', 1, '2026-11-17 05:13:59', NULL, NULL),
	(6, 4, 1, 1, 2, 1, 2, 'LAB-SIGATI-26-001 | Computador de prueba', 'Caso ficticio de laboratorio 001. Se reporta una incidencia en Urgencia para validar el circuito de soporte SIGATI.', 2, '2026-11-05 02:37:15', NULL, NULL),
	(7, 5, 2, 2, 2, 1, 3, 'LAB-SIGATI-26-002 | Impresora de prueba', 'Caso ficticio de laboratorio 002. Se reporta una incidencia en Maternidad para validar el circuito de soporte SIGATI.', 3, '2026-11-05 01:37:15', NULL, NULL),
	(8, 6, 3, 3, 1, 1, 4, 'LAB-SIGATI-26-003 | Conectividad de prueba', 'Caso ficticio de laboratorio 003. Se reporta una incidencia en Pediatria para validar el circuito de soporte SIGATI.', 1, '2026-11-06 00:37:15', NULL, NULL),
	(9, 7, 4, 4, 2, 1, 5, 'LAB-SIGATI-26-004 | Software de prueba', 'Caso ficticio de laboratorio 004. Se reporta una incidencia en Hospitalizados para validar el circuito de soporte SIGATI.', 2, '2026-11-05 23:37:15', NULL, NULL),
	(10, 8, 5, 5, 1, 1, 6, 'LAB-SIGATI-26-005 | Correo de prueba', 'Caso ficticio de laboratorio 005. Se reporta una incidencia en Administracion para validar el circuito de soporte SIGATI.', 3, '2026-11-06 22:37:15', NULL, NULL),
	(11, 9, 6, 6, 1, 1, 7, 'LAB-SIGATI-26-006 | Otro de prueba', 'Caso ficticio de laboratorio 006. Se reporta una incidencia en UTD para validar el circuito de soporte SIGATI.', 1, '2026-11-06 21:37:15', NULL, NULL),
	(12, 10, 1, 1, 2, 1, 2, 'LAB-SIGATI-26-007 | Computador de prueba', 'Caso ficticio de laboratorio 007. Se reporta una incidencia en Urgencia para validar el circuito de soporte SIGATI.', 2, '2026-11-07 20:37:15', NULL, NULL),
	(13, 11, 2, 2, 2, 1, 3, 'LAB-SIGATI-26-008 | Impresora de prueba', 'Caso ficticio de laboratorio 008. Se reporta una incidencia en Maternidad para validar el circuito de soporte SIGATI.', 3, '2026-11-07 19:37:15', NULL, NULL),
	(14, 12, 3, 3, 1, 1, 4, 'LAB-SIGATI-26-009 | Conectividad de prueba', 'Caso ficticio de laboratorio 009. Se reporta una incidencia en Pediatria para validar el circuito de soporte SIGATI.', 1, '2026-11-09 03:37:15', NULL, NULL),
	(15, 13, 4, 4, 2, 1, 5, 'LAB-SIGATI-26-010 | Software de prueba', 'Caso ficticio de laboratorio 010. Se reporta una incidencia en Hospitalizados para validar el circuito de soporte SIGATI.', 2, '2026-11-09 02:37:15', NULL, NULL),
	(16, 4, 1, 1, 3, 2, 2, 'LAB-SIGATI-26-011 | Computador de prueba', 'Caso ficticio de laboratorio 011. Se reporta una incidencia en Urgencia para validar el circuito de soporte SIGATI.', 3, '2026-11-10 01:37:15', NULL, NULL),
	(17, 5, 2, 6, 1, 2, 3, 'LAB-SIGATI-26-012 | Otro de prueba', 'Caso ficticio de laboratorio 012. Se reporta una incidencia en Maternidad para validar el circuito de soporte SIGATI.', 1, '2026-11-10 00:37:15', NULL, NULL),
	(18, 6, 3, 1, 2, 2, 4, 'LAB-SIGATI-26-013 | Computador de prueba', 'Caso ficticio de laboratorio 013. Se reporta una incidencia en Pediatria para validar el circuito de soporte SIGATI.', 2, '2026-11-10 23:37:15', NULL, NULL),
	(19, 7, 4, 2, 3, 2, 5, 'LAB-SIGATI-26-014 | Impresora de prueba', 'Caso ficticio de laboratorio 014. Se reporta una incidencia en Hospitalizados para validar el circuito de soporte SIGATI.', 3, '2026-11-10 22:37:15', NULL, NULL),
	(20, 8, 5, 3, 1, 2, 6, 'LAB-SIGATI-26-015 | Conectividad de prueba', 'Caso ficticio de laboratorio 015. Se reporta una incidencia en Administracion para validar el circuito de soporte SIGATI.', 1, '2026-11-11 21:37:15', NULL, NULL),
	(21, 9, 6, 4, 2, 2, 7, 'LAB-SIGATI-26-016 | Software de prueba', 'Caso ficticio de laboratorio 016. Se reporta una incidencia en UTD para validar el circuito de soporte SIGATI.', 2, '2026-11-11 20:37:15', NULL, NULL),
	(22, 10, 1, 5, 3, 2, 2, 'LAB-SIGATI-26-017 | Correo de prueba', 'Caso ficticio de laboratorio 017. Se reporta una incidencia en Urgencia para validar el circuito de soporte SIGATI.', 3, '2026-11-12 19:37:15', NULL, NULL),
	(23, 11, 2, 6, 1, 2, 3, 'LAB-SIGATI-26-018 | Otro de prueba', 'Caso ficticio de laboratorio 018. Se reporta una incidencia en Maternidad para validar el circuito de soporte SIGATI.', 1, '2026-11-13 03:37:15', NULL, NULL),
	(24, 12, 3, 1, 2, 2, 4, 'LAB-SIGATI-26-019 | Computador de prueba', 'Caso ficticio de laboratorio 019. Se reporta una incidencia en Pediatria para validar el circuito de soporte SIGATI.', 2, '2026-11-14 02:37:15', NULL, NULL),
	(25, 13, 4, 2, 3, 2, 5, 'LAB-SIGATI-26-020 | Impresora de prueba', 'Caso ficticio de laboratorio 020. Se reporta una incidencia en Hospitalizados para validar el circuito de soporte SIGATI.', 3, '2026-11-14 01:37:15', NULL, NULL),
	(26, 4, 1, 1, 1, 3, 2, 'LAB-SIGATI-26-021 | Computador de prueba', 'Caso ficticio de laboratorio 021. Se reporta una incidencia en Urgencia para validar el circuito de soporte SIGATI.', 1, '2026-11-15 00:37:15', 'Solución simulada para caso 021; validación de laboratorio.', '2026-11-15 06:37:15'),
	(27, 5, 2, 4, 2, 3, 3, 'LAB-SIGATI-26-022 | Software de prueba', 'Caso ficticio de laboratorio 022. Se reporta una incidencia en Maternidad para validar el circuito de soporte SIGATI.', 2, '2026-11-14 23:37:15', 'Solución simulada para caso 022; validación de laboratorio.', '2026-11-15 06:37:15'),
	(28, 6, 3, 5, 3, 3, 4, 'LAB-SIGATI-26-023 | Correo de prueba', 'Caso ficticio de laboratorio 023. Se reporta una incidencia en Pediatria para validar el circuito de soporte SIGATI.', 3, '2026-11-15 22:37:15', 'Solución simulada para caso 023; validación de laboratorio.', '2026-11-16 06:37:15'),
	(29, 7, 4, 6, 1, 3, 5, 'LAB-SIGATI-26-024 | Otro de prueba', 'Caso ficticio de laboratorio 024. Se reporta una incidencia en Hospitalizados para validar el circuito de soporte SIGATI.', 1, '2026-11-15 21:37:15', 'Solución simulada para caso 024; validación de laboratorio.', '2026-11-16 00:37:15'),
	(30, 8, 5, 1, 1, 3, 6, 'LAB-SIGATI-26-025 | Computador de prueba', 'Caso ficticio de laboratorio 025. Se reporta una incidencia en Administracion para validar el circuito de soporte SIGATI.', 2, '2026-11-16 20:37:15', 'Solución simulada para caso 025; validación de laboratorio.', '2026-11-17 00:37:15'),
	(31, 9, 6, 2, 2, 3, 7, 'LAB-SIGATI-26-026 | Impresora de prueba', 'Caso ficticio de laboratorio 026. Se reporta una incidencia en UTD para validar el circuito de soporte SIGATI.', 3, '2026-11-16 19:37:15', 'Solución simulada para caso 026; validación de laboratorio.', '2026-11-17 00:37:15'),
	(32, 10, 1, 3, 1, 3, 2, 'LAB-SIGATI-26-027 | Conectividad de prueba', 'Caso ficticio de laboratorio 027. Se reporta una incidencia en Urgencia para validar el circuito de soporte SIGATI.', 1, '2026-11-18 03:37:16', 'Solución simulada para caso 027; validación de laboratorio.', '2026-11-18 09:37:16'),
	(33, 11, 2, 4, 2, 3, 3, 'LAB-SIGATI-26-028 | Software de prueba', 'Caso ficticio de laboratorio 028. Se reporta una incidencia en Maternidad para validar el circuito de soporte SIGATI.', 2, '2026-11-18 02:37:16', 'Solución simulada para caso 028; validación de laboratorio.', '2026-11-18 09:37:16'),
	(34, 12, 3, 5, 3, 3, 4, 'LAB-SIGATI-26-029 | Correo de prueba', 'Caso ficticio de laboratorio 029. Se reporta una incidencia en Pediatria para validar el circuito de soporte SIGATI.', 3, '2026-11-19 01:37:16', 'Solución simulada para caso 029; validación de laboratorio.', '2026-11-19 09:37:16'),
	(35, 13, 4, 6, 1, 3, 5, 'LAB-SIGATI-26-030 | Otro de prueba', 'Caso ficticio de laboratorio 030. Se reporta una incidencia en Hospitalizados para validar el circuito de soporte SIGATI.', 1, '2026-11-19 00:37:16', 'Solución simulada para caso 030; validación de laboratorio.', '2026-11-19 03:37:16'),
	(36, 5, 2, 3, 2, 1, 3, 'Problema de conectividad', 'No puedo conectarme a la red o utilizar un recurso de la red.', 2, '2026-11-21 20:22:12', NULL, NULL),
	(37, 5, 2, 3, 2, 1, 3, 'Problema de conectividad', 'No puedo conectarme a la red o utilizar un recurso de la red.', 2, '2026-11-21 20:22:27', NULL, NULL),
	(38, 5, 2, 3, 2, 1, 3, 'Problema de conectividad', 'No puedo conectarme a la red o utilizar un recurso de la red.', 2, '2026-11-21 20:22:40', NULL, NULL);

-- Volcando datos para la tabla sigati_db.asignaciones: ~28 rows (aproximadamente)
INSERT INTO `asignaciones` (`id_asignacion`, `id_ticket`, `id_tecnico`, `fecha`, `vigente`) VALUES
	(1, 1, 2, '2026-11-16 04:51:27', 1),
	(2, 2, 2, '2026-11-16 04:52:23', 1),
	(3, 3, 2, '2026-11-17 02:44:29', 0),
	(4, 3, 2, '2026-11-17 02:45:01', 1),
	(5, 4, 2, '2026-11-17 04:49:41', 1),
	(6, 5, 2, '2026-11-17 05:37:40', 1),
	(7, 16, 14, '2026-11-10 01:52:15', 1),
	(8, 17, 15, '2026-11-10 00:52:15', 1),
	(9, 18, 16, '2026-11-10 23:52:15', 1),
	(10, 19, 17, '2026-11-10 22:52:15', 0),
	(11, 20, 18, '2026-11-11 21:52:15', 1),
	(12, 21, 14, '2026-11-11 20:52:15', 1),
	(13, 22, 15, '2026-11-12 19:52:15', 1),
	(14, 23, 16, '2026-11-13 03:52:15', 1),
	(15, 24, 17, '2026-11-14 02:52:15', 1),
	(16, 25, 18, '2026-11-14 01:52:15', 1),
	(17, 26, 14, '2026-11-15 00:52:15', 1),
	(18, 27, 15, '2026-11-14 23:52:15', 1),
	(19, 28, 16, '2026-11-15 22:52:15', 1),
	(20, 29, 17, '2026-11-15 21:52:15', 1),
	(21, 30, 18, '2026-11-16 20:52:15', 1),
	(22, 31, 14, '2026-11-16 19:52:15', 1),
	(23, 32, 15, '2026-11-18 03:52:16', 1),
	(24, 33, 16, '2026-11-18 02:52:16', 1),
	(25, 34, 17, '2026-11-19 01:52:16', 1),
	(26, 35, 18, '2026-11-19 00:52:16', 1),
	(27, 19, 16, '2026-11-21 20:13:21', 0),
	(28, 19, 17, '2026-11-21 20:13:50', 1);

-- Volcando datos para la tabla sigati_db.comentarios: ~5 rows (aproximadamente)
INSERT INTO `comentarios` (`id_comentario`, `id_ticket`, `id_usuario`, `texto`, `fecha`) VALUES
	(1, 4, 1, 'el técnico demoró muy poco en solucionar. 10 de 10', '2026-11-17 05:13:06'),
	(2, 20, 18, 'Comentario técnico ficticio del caso 015.', '2026-11-11 22:37:15'),
	(3, 25, 18, 'Comentario técnico ficticio del caso 020.', '2026-11-14 02:37:15'),
	(4, 30, 18, 'Comentario técnico ficticio del caso 025.', '2026-11-16 21:37:15'),
	(5, 35, 18, 'Comentario técnico ficticio del caso 030.', '2026-11-19 01:37:16');

-- Volcando datos para la tabla sigati_db.movimientos_ticket: ~97 rows (aproximadamente)
INSERT INTO `movimientos_ticket` (`id_movimiento`, `id_ticket`, `id_usuario`, `tipo_cambio`, `detalle`, `fecha`) VALUES
	(1, 1, 1, 'creacion', 'Ticket creado. Criticidad 3 x gravedad 3 = 9 (Crítica)', '2026-11-11 04:50:00'),
	(2, 2, 1, 'creacion', 'Ticket creado. Criticidad 3 x gravedad 2 = 6 (Alta)', '2026-11-11 04:53:51'),
	(3, 1, 3, 'asignacion', 'Ticket asignado a Técnico Demo', '2026-11-16 04:51:27'),
	(4, 2, 3, 'asignacion', 'Ticket asignado a Técnico Demo', '2026-11-16 04:52:23'),
	(5, 1, 2, 'prioridad', 'Critica -> Alta. Motivo: es mas terrible de lo que pensaba', '2026-11-16 04:55:13'),
	(6, 1, 2, 'estado', 'Abierto -> En atencion; solución: no aplica', '2026-11-16 04:55:19'),
	(7, 1, 2, 'prioridad', 'Alta -> Normal. Motivo: no era para tanto', '2026-11-16 04:55:48'),
	(8, 1, 2, 'estado', 'En atencion -> Cerrado; solución: cable de red en mal estado', '2026-11-16 04:57:30'),
	(9, 2, 2, 'estado', 'Abierto -> Cerrado; solución: se modifica a puerto 587', '2026-11-16 04:59:17'),
	(10, 3, 1, 'creacion', 'Ticket creado. Criticidad 3 x gravedad 2 = 6 (Alta)', '2026-11-17 02:31:27'),
	(11, 3, 3, 'asignacion', 'Ticket asignado a Técnico Demo', '2026-11-17 02:44:29'),
	(12, 3, 3, 'asignacion', 'Ticket asignado a Técnico Demo', '2026-11-17 02:45:01'),
	(13, 3, 2, 'estado', 'Abierto -> Cerrado; solución: eliminar las cookies', '2026-11-17 02:52:36'),
	(14, 4, 1, 'creacion', 'Ticket creado. Criticidad 3 x gravedad 1 = 3 (Normal)', '2026-11-17 04:47:28'),
	(15, 4, 3, 'asignacion', 'Ticket asignado a Técnico Demo', '2026-11-17 04:49:41'),
	(16, 4, 3, 'prioridad', 'Normal -> Normal. Motivo: no era para tanto', '2026-11-17 04:57:41'),
	(17, 4, 2, 'estado', 'Abierto -> En atencion; solución: no aplica', '2026-11-17 05:11:23'),
	(18, 4, 2, 'estado', 'En atencion -> Cerrado; solución: toner bajo, se cambia por uno nuevo', '2026-11-17 05:12:00'),
	(19, 5, 1, 'creacion', 'Ticket creado. Criticidad 3 x gravedad 1 = 3 (Normal)', '2026-11-17 05:13:59'),
	(20, 5, 3, 'prioridad', 'Normal -> Critica. Motivo: el paciente se encuentra en box', '2026-11-17 05:16:12'),
	(21, 5, 3, 'asignacion', 'Ticket asignado a Técnico Demo', '2026-11-17 05:37:40'),
	(22, 5, 3, 'estado', 'Abierto -> En atencion; solución: no aplica', '2026-11-17 05:37:49'),
	(23, 6, 4, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 2 = 6 (Alta).', '2026-11-05 02:37:15'),
	(24, 7, 5, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 3 = 6 (Alta).', '2026-11-05 01:37:15'),
	(25, 8, 6, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 1 = 3 (Normal).', '2026-11-06 00:37:15'),
	(26, 9, 7, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 2 = 6 (Alta).', '2026-11-05 23:37:15'),
	(27, 10, 8, 'creacion', 'Carga ficticia; criticidad 1 x gravedad 3 = 3 (Normal).', '2026-11-06 22:37:15'),
	(28, 11, 9, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 1 = 2 (Normal).', '2026-11-06 21:37:15'),
	(29, 12, 10, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 2 = 6 (Alta).', '2026-11-07 20:37:15'),
	(30, 13, 11, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 3 = 6 (Alta).', '2026-11-07 19:37:15'),
	(31, 14, 12, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 1 = 3 (Normal).', '2026-11-09 03:37:15'),
	(32, 15, 13, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 2 = 6 (Alta).', '2026-11-09 02:37:15'),
	(33, 16, 4, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 3 = 9 (Crítica).', '2026-11-10 01:37:15'),
	(34, 16, 14, 'asignacion', 'Asignado a Técnico Simulado 01 (simulación)', '2026-11-10 01:52:15'),
	(35, 16, 14, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-10 03:37:15'),
	(36, 17, 5, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 1 = 2 (Normal).', '2026-11-10 00:37:15'),
	(37, 17, 15, 'asignacion', 'Asignado a Técnico Simulado 02 (simulación)', '2026-11-10 00:52:15'),
	(38, 17, 15, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-10 02:37:15'),
	(39, 18, 6, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 2 = 6 (Alta).', '2026-11-10 23:37:15'),
	(40, 18, 16, 'asignacion', 'Asignado a Técnico Simulado 03 (simulación)', '2026-11-10 23:52:15'),
	(41, 18, 16, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-11 01:37:15'),
	(42, 19, 7, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 3 = 9 (Crítica).', '2026-11-10 22:37:15'),
	(43, 19, 17, 'asignacion', 'Asignado a Técnico Simulado 04 (simulación)', '2026-11-10 22:52:15'),
	(44, 19, 17, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-11 00:37:15'),
	(45, 20, 8, 'creacion', 'Carga ficticia; criticidad 1 x gravedad 1 = 1 (Normal).', '2026-11-11 21:37:15'),
	(46, 20, 18, 'asignacion', 'Asignado a Técnico Simulado 05 (simulación)', '2026-11-11 21:52:15'),
	(47, 20, 18, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-11 23:37:15'),
	(48, 21, 9, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 2 = 4 (Alta).', '2026-11-11 20:37:15'),
	(49, 21, 14, 'asignacion', 'Asignado a Técnico Simulado 01 (simulación)', '2026-11-11 20:52:15'),
	(50, 21, 14, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-11 22:37:15'),
	(51, 22, 10, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 3 = 9 (Crítica).', '2026-11-12 19:37:15'),
	(52, 22, 15, 'asignacion', 'Asignado a Técnico Simulado 02 (simulación)', '2026-11-12 19:52:15'),
	(53, 22, 15, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-12 21:37:15'),
	(54, 23, 11, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 1 = 2 (Normal).', '2026-11-13 03:37:15'),
	(55, 23, 16, 'asignacion', 'Asignado a Técnico Simulado 03 (simulación)', '2026-11-13 03:52:15'),
	(56, 23, 16, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-13 05:37:15'),
	(57, 24, 12, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 2 = 6 (Alta).', '2026-11-14 02:37:15'),
	(58, 24, 17, 'asignacion', 'Asignado a Técnico Simulado 04 (simulación)', '2026-11-14 02:52:15'),
	(59, 24, 17, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-14 04:37:15'),
	(60, 25, 13, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 3 = 9 (Crítica).', '2026-11-14 01:37:15'),
	(61, 25, 18, 'asignacion', 'Asignado a Técnico Simulado 05 (simulación)', '2026-11-14 01:52:15'),
	(62, 25, 18, 'estado', 'Abierto -> En atencion (simulación)', '2026-11-14 03:37:15'),
	(63, 26, 4, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 1 = 3 (Normal).', '2026-11-15 00:37:15'),
	(64, 26, 14, 'asignacion', 'Asignado a Técnico Simulado 01 (simulación)', '2026-11-15 00:52:15'),
	(65, 26, 14, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-15 02:37:15'),
	(66, 27, 5, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 2 = 4 (Alta).', '2026-11-14 23:37:15'),
	(67, 27, 15, 'asignacion', 'Asignado a Técnico Simulado 02 (simulación)', '2026-11-14 23:52:15'),
	(68, 27, 15, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-15 01:37:15'),
	(69, 28, 6, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 3 = 9 (Crítica).', '2026-11-15 22:37:15'),
	(70, 28, 16, 'asignacion', 'Asignado a Técnico Simulado 03 (simulación)', '2026-11-15 22:52:15'),
	(71, 28, 16, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-16 00:37:15'),
	(72, 29, 7, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 1 = 3 (Normal).', '2026-11-15 21:37:15'),
	(73, 29, 17, 'asignacion', 'Asignado a Técnico Simulado 04 (simulación)', '2026-11-15 21:52:15'),
	(74, 29, 17, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-15 23:37:15'),
	(75, 30, 8, 'creacion', 'Carga ficticia; criticidad 1 x gravedad 2 = 2 (Normal).', '2026-11-16 20:37:15'),
	(76, 30, 18, 'asignacion', 'Asignado a Técnico Simulado 05 (simulación)', '2026-11-16 20:52:15'),
	(77, 30, 18, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-16 22:37:15'),
	(78, 31, 9, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 3 = 6 (Alta).', '2026-11-16 19:37:15'),
	(79, 31, 14, 'asignacion', 'Asignado a Técnico Simulado 01 (simulación)', '2026-11-16 19:52:15'),
	(80, 31, 14, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-16 21:37:15'),
	(81, 32, 10, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 1 = 3 (Normal).', '2026-11-18 03:37:16'),
	(82, 32, 15, 'asignacion', 'Asignado a Técnico Simulado 02 (simulación)', '2026-11-18 03:52:16'),
	(83, 32, 15, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-18 05:37:16'),
	(84, 33, 11, 'creacion', 'Carga ficticia; criticidad 2 x gravedad 2 = 4 (Alta).', '2026-11-18 02:37:16'),
	(85, 33, 16, 'asignacion', 'Asignado a Técnico Simulado 03 (simulación)', '2026-11-18 02:52:16'),
	(86, 33, 16, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-18 04:37:16'),
	(87, 34, 12, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 3 = 9 (Crítica).', '2026-11-19 01:37:16'),
	(88, 34, 17, 'asignacion', 'Asignado a Técnico Simulado 04 (simulación)', '2026-11-19 01:52:16'),
	(89, 34, 17, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-19 03:37:16'),
	(90, 35, 13, 'creacion', 'Carga ficticia; criticidad 3 x gravedad 1 = 3 (Normal).', '2026-11-19 00:37:16'),
	(91, 35, 18, 'asignacion', 'Asignado a Técnico Simulado 05 (simulación)', '2026-11-19 00:52:16'),
	(92, 35, 18, 'estado', 'Abierto -> Cerrado (simulación)', '2026-11-19 02:37:16'),
	(93, 19, 3, 'asignacion', 'Ticket asignado a Técnico Simulado 03', '2026-11-21 20:13:21'),
	(94, 19, 3, 'asignacion', 'Ticket asignado a Técnico Simulado 04', '2026-11-21 20:13:50'),
	(95, 36, 5, 'creacion', 'Ticket creado. Criticidad 2 x gravedad 2 = 4 (Alta)', '2026-11-21 20:22:12'),
	(96, 37, 5, 'creacion', 'Ticket creado. Criticidad 2 x gravedad 2 = 4 (Alta)', '2026-11-21 20:22:27'),
	(97, 38, 5, 'creacion', 'Ticket creado. Criticidad 2 x gravedad 2 = 4 (Alta)', '2026-11-21 20:22:40');

SET SESSION FOREIGN_KEY_CHECKS = 1;
