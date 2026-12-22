-- Task 2b: complex view that hides sensitive data (run as DATA_ANALYST)
SET LINESIZE 200 PAGESIZE 50
COLUMN project_name FORMAT A28
COLUMN sector FORMAT A11
COLUMN status FORMAT A10
COLUMN client_code FORMAT A11
COLUMN budget_band FORMAT A11
COLUMN performance_rating FORMAT A16
COLUMN months_reported HEADING 'MONTHS'
COLUMN total_hours HEADING 'HOURS'
COLUMN avg_satisfaction HEADING 'AVG_SAT'
COLUMN defects_per_100_tasks HEADING 'DEF/100'
COLUMN rank_in_sector HEADING 'RANK'

CREATE OR REPLACE VIEW v_da_project_performance AS
SELECT p.project_id,
       p.project_name,
       p.sector,
       p.status,
       SUBSTR(p.client_name,1,3) || '***' AS client_code,
       CASE WHEN p.budget_omr < 100000 THEN 'SMALL'
            WHEN p.budget_omr < 250000 THEN 'MEDIUM'
            ELSE 'LARGE' END AS budget_band,
       COUNT(m.metric_id) AS months_reported,
       NVL(SUM(m.hours_logged), 0) AS total_hours,
       ROUND(AVG(m.satisfaction_score), 2) AS avg_satisfaction,
       ROUND(SUM(m.defects_found)*100/NULLIF(SUM(m.tasks_completed),0), 1) AS defects_per_100_tasks,
       CASE WHEN COUNT(m.metric_id) = 0 THEN 'NO DATA'
            WHEN AVG(m.satisfaction_score) >= 4.5 THEN 'EXCELLENT'
            WHEN AVG(m.satisfaction_score) >= 4.0 THEN 'GOOD'
            WHEN AVG(m.satisfaction_score) >= 3.5 THEN 'FAIR'
            ELSE 'NEEDS ATTENTION' END AS performance_rating,
       RANK() OVER (PARTITION BY p.sector
                    ORDER BY AVG(m.satisfaction_score) DESC NULLS LAST) AS rank_in_sector
FROM da_projects p
LEFT JOIN da_metrics m ON m.project_id = p.project_id
GROUP BY p.project_id, p.project_name, p.sector, p.status, p.client_name, p.budget_omr
WITH READ ONLY;

SELECT * FROM v_da_project_performance ORDER BY project_id;
