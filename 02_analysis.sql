-- ============================================================
-- 📁 第二檔：02_analysis.sql (核心商業數據分析集錦)
-- 職責：收錄實質薪資計算、世代斷層比值與視窗函數排名
-- ============================================================

-- 2-1 縣市實質購買力：2024 年縣市名目與實質薪資對比
SELECT a.西元年,
       TRIM(a.縣市) AS 縣市名稱,
       a."中位數(總計)" AS 名目薪資_萬元,
       b.CPI,
       ROUND((a."中位數(總計)" / b.CPI) * 100, 2) AS 實質薪資_萬元
FROM clean_city AS a
INNER JOIN clean_cpi AS b 
        ON a.西元年 = b.西元年
WHERE a.西元年 = 2024
ORDER BY 實質薪資_萬元 DESC;

-- 2-2 世代薪資斷層：2024 年縣市青年 (未滿30歲) vs 壯年 (40-49歲) 比值
SELECT a.西元年,
       TRIM(a.縣市) AS 縣市名稱,
       a."未滿30歲中位數" AS 青年薪資中位數,
       b."40-49歲中位數" AS 壯年薪資中位數,
       ROUND((a."未滿30歲中位數" / b."40-49歲中位數"), 2) AS 青年對壯年薪資比值
FROM clean_city AS a
LEFT JOIN clean_city AS b 
       ON a.西元年 = b.西元年 AND a.縣市 = b.縣市
WHERE a.西元年 = 2024
ORDER BY 青年對壯年薪資比值 ASC;

-- 2-3 巨星視窗函數：2019-2024 歷年 17 大行業實質薪資分區排行榜
SELECT RANK() OVER (PARTITION BY a.西元年 ORDER BY ROUND((a."中位數(萬元)" / b.CPI) * 100, 2) DESC) AS 年份內實質名次,
       a.西元年,
       TRIM(REPLACE(a."行業名稱(對應01)", '　', '')) AS 行業別,
       a."中位數(萬元)" AS 名目薪資_萬元,
       ROUND((a."中位數(萬元)" / b.CPI) * 100, 2) AS 實質薪資_萬元
FROM clean_median_ind AS a
INNER JOIN clean_cpi AS b 
        ON a.西元年 = b.西元年
WHERE a."行業名稱(對應01)" IS NOT NULL AND a."行業名稱(對應01)" != ''
ORDER BY a.西元年 ASC, 年份內實質名次 ASC;
