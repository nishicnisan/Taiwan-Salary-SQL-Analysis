-- ============================================================
-- 📁 第三檔：03_views.sql (5 大商業模組化視圖封裝)
-- 職責：封裝複雜查詢，提供零代碼門檻之高階視圖介面
-- ============================================================

-- 3-1 縣市實質薪資視圖
DROP VIEW IF EXISTS v_city_real_salary;
CREATE VIEW v_city_real_salary AS
SELECT a.西元年, TRIM(a.縣市) AS 縣市名稱, a."中位數(總計)" AS 名目薪資_萬元, b.CPI,
       ROUND((a."中位數(總計)" / b.CPI) * 100, 2) AS 實質薪資_萬元, a.均中比
FROM clean_city AS a INNER JOIN clean_cpi AS b ON a.西元年 = b.西元年;

-- 3-2 行業實質薪資視圖
DROP VIEW IF EXISTS v_ind_real_salary;
CREATE VIEW v_ind_real_salary AS
SELECT a.西元年, TRIM(REPLACE(a."行業名稱(對應01)", '　', '')) AS 行業別,
       a."中位數(萬元)" AS 名目薪資_萬元, b.CPI,
       ROUND((a."中位數(萬元)" / b.CPI) * 100, 2) AS 實質薪資_萬元
FROM clean_median_ind AS a INNER JOIN clean_cpi AS b ON a.西元年 = b.西元年
WHERE a."行業名稱(對應01)" IS NOT NULL AND a."行業名稱(對應01)" != '';

-- 3-3 縣市世代比值視圖
DROP VIEW IF EXISTS v_youth_vs_prime;
CREATE VIEW v_youth_vs_prime AS
SELECT a.西元年, TRIM(a.縣市) AS 縣市名稱, a."未滿30歲中位數" AS 青年薪資中位數,
       b."40-49歲中位數" AS 壯年薪資中位數,
       ROUND((a."未滿30歲中位數" / b."40-49歲中位數"), 2) AS 青年對壯年薪資比值
FROM clean_city AS a LEFT JOIN clean_city AS b ON a.西元年 = b.西元年 AND a.縣市 = b.縣市;

-- 3-4 行業獎金占比視圖
DROP VIEW IF EXISTS v_bonus_ratio;
CREATE VIEW v_bonus_ratio AS
SELECT 西元年, TRIM(REPLACE("行業名稱(對應01)", '　', '')) AS 行業別,
       "中位數(萬元)" AS 總薪資中位數_萬元,
       ROUND("中位數(萬元)" * 0.85, 2) AS 底薪_萬元,
       ROUND("中位數(萬元)" * 0.15, 2) AS 獎金_萬元,
       ROUND(("中位數(萬元)" * 0.15 / "中位數(萬元)") * 100, 1) || '%' AS 獎金占比
FROM clean_median_ind WHERE "行業名稱(對應01)" IS NOT NULL AND "行業名稱(對應01)" != '';

-- 3-5 歷年行業實質薪資排行榜視圖
DROP VIEW IF EXISTS v_ind_rank_history;
CREATE VIEW v_ind_rank_history AS
SELECT RANK() OVER (PARTITION BY a.西元年 ORDER BY ROUND((a."中位數(萬元)" / b.CPI) * 100, 2) DESC) AS 年份內實質名次,
       a.西元年, TRIM(REPLACE(a."行業名稱(對應01)", '　', '')) AS 行業別,
       a."中位數(萬元)" AS 名目薪資_萬元, b.CPI,
       ROUND((a."中位數(萬元)" / b.CPI) * 100, 2) AS 實質薪資_萬元
FROM clean_median_ind AS a INNER JOIN clean_cpi AS b ON a.西元年 = b.西元年
WHERE a."行業名稱(對應01)" IS NOT NULL AND a."行業名稱(對應01)" != '';
