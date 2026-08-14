CREATE TABLE IF NOT EXISTS `character_diseases` (
 `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, `character_id` INT NOT NULL,
 `disease_id` VARCHAR(64) NOT NULL, `infected_at` BIGINT NOT NULL,
 `incubation_ends_at` BIGINT NOT NULL, `current_stage` TINYINT UNSIGNED NOT NULL DEFAULT 0,
 `stage_started_at` BIGINT NOT NULL, `diagnosed` TINYINT(1) NOT NULL DEFAULT 0,
 `terminal` TINYINT(1) NOT NULL DEFAULT 0, `death_deadline` BIGINT NULL,
 `treatment_progress` DECIMAL(8,4) NOT NULL DEFAULT 0, `recovered` TINYINT(1) NOT NULL DEFAULT 0,
 `medically_dead` TINYINT(1) NOT NULL DEFAULT 0, `death_pending` TINYINT(1) NOT NULL DEFAULT 0,
 `contagious` TINYINT(1) NOT NULL DEFAULT 0, `last_processed_at` BIGINT NOT NULL,
 `metadata` LONGTEXT NULL, `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 PRIMARY KEY (`id`), UNIQUE KEY `uq_character_disease` (`character_id`,`disease_id`),
 KEY `idx_active` (`character_id`,`recovered`,`medically_dead`), KEY `idx_deadline` (`death_deadline`,`medically_dead`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS `character_disease_exposure` (
 `character_id` INT NOT NULL, `disease_id` VARCHAR(64) NOT NULL, `exposure` DECIMAL(10,6) NOT NULL DEFAULT 0,
 `last_exposed_at` BIGINT NOT NULL, `last_roll_at` BIGINT NOT NULL DEFAULT 0,
 PRIMARY KEY (`character_id`,`disease_id`), KEY `idx_decay` (`last_exposed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS `character_disease_resistance` (
 `character_id` INT NOT NULL, `disease_id` VARCHAR(64) NOT NULL, `multiplier` DECIMAL(6,4) NOT NULL DEFAULT 1,
 `expires_at` BIGINT NULL, PRIMARY KEY (`character_id`,`disease_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS `character_disease_logs` (
 `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, `character_id` INT NULL, `actor_character_id` INT NULL,
 `action` VARCHAR(64) NOT NULL, `disease_id` VARCHAR(64) NULL, `details` LONGTEXT NULL,
 `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY (`id`), KEY `idx_character` (`character_id`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
