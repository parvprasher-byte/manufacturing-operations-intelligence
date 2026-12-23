-- MySQL dump 10.13  Distrib 8.0.34, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: manufacturing_ops
-- ------------------------------------------------------
-- Server version	8.0.35

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `clean_downtime_logs`
--

DROP TABLE IF EXISTS `clean_downtime_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clean_downtime_logs` (
  `event_id` varchar(20) NOT NULL,
  `run_id` varchar(20) DEFAULT NULL,
  `event_date` date DEFAULT NULL,
  `machine_id` varchar(20) DEFAULT NULL,
  `downtime_category` varchar(50) DEFAULT NULL,
  `downtime_reason` varchar(50) DEFAULT NULL,
  `duration_min` decimal(10,2) DEFAULT NULL,
  `is_planned` int DEFAULT NULL,
  PRIMARY KEY (`event_id`),
  KEY `run_id` (`run_id`),
  KEY `machine_id` (`machine_id`),
  CONSTRAINT `clean_downtime_logs_ibfk_1` FOREIGN KEY (`run_id`) REFERENCES `clean_production_runs` (`run_id`),
  CONSTRAINT `clean_downtime_logs_ibfk_2` FOREIGN KEY (`machine_id`) REFERENCES `dim_machines` (`machine_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `clean_production_runs`
--

DROP TABLE IF EXISTS `clean_production_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clean_production_runs` (
  `run_id` varchar(20) NOT NULL,
  `run_date` date DEFAULT NULL,
  `shift` varchar(20) DEFAULT NULL,
  `line_id` varchar(20) DEFAULT NULL,
  `machine_id` varchar(20) DEFAULT NULL,
  `product_id` varchar(20) DEFAULT NULL,
  `operator_id` varchar(20) DEFAULT NULL,
  `planned_time_min` decimal(10,2) DEFAULT NULL,
  `actual_runtime_min` decimal(10,2) DEFAULT NULL,
  `total_units` int DEFAULT NULL,
  `good_units` int DEFAULT NULL,
  `scrap_units` int DEFAULT NULL,
  `avg_cycle_time_sec` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`run_id`),
  KEY `product_id` (`product_id`),
  KEY `machine_id` (`machine_id`),
  CONSTRAINT `clean_production_runs_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `dim_products` (`product_id`),
  CONSTRAINT `clean_production_runs_ibfk_2` FOREIGN KEY (`machine_id`) REFERENCES `dim_machines` (`machine_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `clean_raw_inventory_movements`
--

DROP TABLE IF EXISTS `clean_raw_inventory_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clean_raw_inventory_movements` (
  `movement_id` varchar(20) NOT NULL,
  `movement_date` date DEFAULT NULL,
  `product_id` varchar(20) DEFAULT NULL,
  `opening_stock` int DEFAULT NULL,
  `produced_qty` int DEFAULT NULL,
  `shipped_qty` int DEFAULT NULL,
  `closing_stock` int DEFAULT NULL,
  `reorder_point` int DEFAULT NULL,
  `lead_time_days` int DEFAULT NULL,
  `stockout_flag` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`movement_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `clean_raw_inventory_movements_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `dim_products` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `clean_raw_quality_inspection`
--

DROP TABLE IF EXISTS `clean_raw_quality_inspection`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clean_raw_quality_inspection` (
  `inspection_id` varchar(20) NOT NULL,
  `run_id` varchar(20) DEFAULT NULL,
  `inspection_date` date DEFAULT NULL,
  `product_id` varchar(20) DEFAULT NULL,
  `defect_type` varchar(50) DEFAULT NULL,
  `severity` varchar(20) DEFAULT NULL,
  `defect_qty` int DEFAULT NULL,
  `rework_qty` int DEFAULT NULL,
  `scrap_cost_usd` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`inspection_id`),
  KEY `run_id` (`run_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `clean_raw_quality_inspection_ibfk_1` FOREIGN KEY (`run_id`) REFERENCES `clean_production_runs` (`run_id`),
  CONSTRAINT `clean_raw_quality_inspection_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `dim_products` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `dim_machines`
--

DROP TABLE IF EXISTS `dim_machines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_machines` (
  `machine_id` varchar(20) NOT NULL,
  `machine_name` varchar(50) DEFAULT NULL,
  `line_id` varchar(20) DEFAULT NULL,
  `machine_type` varchar(50) DEFAULT NULL,
  `install_year` int DEFAULT NULL,
  `ideal_cycle_time_sec` decimal(10,2) DEFAULT NULL,
  `rated_hourly_capacity` int DEFAULT NULL,
  `maintenance_interval_hrs` int DEFAULT NULL,
  PRIMARY KEY (`machine_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `dim_products`
--

DROP TABLE IF EXISTS `dim_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_products` (
  `product_id` varchar(20) NOT NULL,
  `product_name` varchar(100) DEFAULT NULL,
  `category` varchar(50) DEFAULT NULL,
  `unit_price_usd` decimal(10,2) DEFAULT NULL,
  `unit_cost_usd` decimal(10,2) DEFAULT NULL,
  `target_daily_units` int DEFAULT NULL,
  PRIMARY KEY (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `vw_defect_cost`
--

DROP TABLE IF EXISTS `vw_defect_cost`;
/*!50001 DROP VIEW IF EXISTS `vw_defect_cost`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_defect_cost` AS SELECT 
 1 AS `product_name`,
 1 AS `defect_type`,
 1 AS `total_defect_quality`,
 1 AS `total_rework_qty`,
 1 AS `total_scrap_cost_usd`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_downtime_pareto`
--

DROP TABLE IF EXISTS `vw_downtime_pareto`;
/*!50001 DROP VIEW IF EXISTS `vw_downtime_pareto`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_downtime_pareto` AS SELECT 
 1 AS `downtime_reason`,
 1 AS `event_count`,
 1 AS `downtime_min`,
 1 AS `running_total`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_inventory_risk`
--

DROP TABLE IF EXISTS `vw_inventory_risk`;
/*!50001 DROP VIEW IF EXISTS `vw_inventory_risk`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_inventory_risk` AS SELECT 
 1 AS `product_id`,
 1 AS `product_name`,
 1 AS `avg_closing_stock`,
 1 AS `avg_shipped_qty`,
 1 AS `stock_out_days`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_machine_reliability`
--

DROP TABLE IF EXISTS `vw_machine_reliability`;
/*!50001 DROP VIEW IF EXISTS `vw_machine_reliability`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_machine_reliability` AS SELECT 
 1 AS `machine_id`,
 1 AS `total_operating_time`,
 1 AS `no_of_unplanned_breakdowns`,
 1 AS `total_unplanned_repair_time`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_oee_summary`
--

DROP TABLE IF EXISTS `vw_oee_summary`;
/*!50001 DROP VIEW IF EXISTS `vw_oee_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_oee_summary` AS SELECT 
 1 AS `avg_availability`,
 1 AS `avg_performance`,
 1 AS `avg_quality`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `vw_defect_cost`
--

/*!50001 DROP VIEW IF EXISTS `vw_defect_cost`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_defect_cost` AS select `dim_products`.`product_name` AS `product_name`,`clean_raw_quality_inspection`.`defect_type` AS `defect_type`,sum(`clean_raw_quality_inspection`.`defect_qty`) AS `total_defect_quality`,sum(`clean_raw_quality_inspection`.`rework_qty`) AS `total_rework_qty`,sum(`clean_raw_quality_inspection`.`scrap_cost_usd`) AS `total_scrap_cost_usd` from (`clean_raw_quality_inspection` left join `dim_products` on((`clean_raw_quality_inspection`.`product_id` = `dim_products`.`product_id`))) group by `dim_products`.`product_name`,`clean_raw_quality_inspection`.`defect_type` order by sum(`clean_raw_quality_inspection`.`scrap_cost_usd`) desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_downtime_pareto`
--

/*!50001 DROP VIEW IF EXISTS `vw_downtime_pareto`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_downtime_pareto` AS select `clean_downtime_logs`.`downtime_reason` AS `downtime_reason`,count(`clean_downtime_logs`.`event_id`) AS `event_count`,sum(`clean_downtime_logs`.`duration_min`) AS `downtime_min`,sum(sum(`clean_downtime_logs`.`duration_min`)) OVER (ORDER BY sum(`clean_downtime_logs`.`duration_min`) desc )  AS `running_total` from `clean_downtime_logs` where (`clean_downtime_logs`.`is_planned` = 0) group by `clean_downtime_logs`.`downtime_reason` order by `downtime_min` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_inventory_risk`
--

/*!50001 DROP VIEW IF EXISTS `vw_inventory_risk`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_inventory_risk` AS select `dim_products`.`product_id` AS `product_id`,`dim_products`.`product_name` AS `product_name`,avg(`clean_raw_inventory_movements`.`closing_stock`) AS `avg_closing_stock`,avg(`clean_raw_inventory_movements`.`shipped_qty`) AS `avg_shipped_qty`,sum((`clean_raw_inventory_movements`.`stockout_flag` = 'Yes')) AS `stock_out_days` from (`clean_raw_inventory_movements` left join `dim_products` on((`clean_raw_inventory_movements`.`product_id` = `dim_products`.`product_id`))) group by `dim_products`.`product_id` order by `dim_products`.`product_id` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_machine_reliability`
--

/*!50001 DROP VIEW IF EXISTS `vw_machine_reliability`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_machine_reliability` AS select `clean_production_runs`.`machine_id` AS `machine_id`,sum(`clean_production_runs`.`actual_runtime_min`) AS `total_operating_time`,count(`clean_downtime_logs`.`event_id`) AS `no_of_unplanned_breakdowns`,sum(`clean_downtime_logs`.`duration_min`) AS `total_unplanned_repair_time` from (`clean_production_runs` left join `clean_downtime_logs` on(((`clean_production_runs`.`run_id` = `clean_downtime_logs`.`run_id`) and (`clean_downtime_logs`.`is_planned` = 0)))) group by `clean_production_runs`.`machine_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_oee_summary`
--

/*!50001 DROP VIEW IF EXISTS `vw_oee_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_oee_summary` AS select avg((`clean_production_runs`.`actual_runtime_min` / `clean_production_runs`.`planned_time_min`)) AS `avg_availability`,avg(((`clean_production_runs`.`total_units` * `dim_machines`.`ideal_cycle_time_sec`) / (60 * `clean_production_runs`.`actual_runtime_min`))) AS `avg_performance`,avg((`clean_production_runs`.`good_units` / `clean_production_runs`.`total_units`)) AS `avg_quality` from (`clean_production_runs` left join `dim_machines` on((`clean_production_runs`.`machine_id` = `dim_machines`.`machine_id`))) group by `clean_production_runs`.`shift`,`clean_production_runs`.`line_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-24  0:26:52
