create database Netflix
use Netflix

/*
    - SQL Data Cleaning: Title Normalization & Standardization
    تنظيف وتوحيد أسماء الأعمال (Data Cleaning)

الشرح في النوتس (إيه اللي عملناه وليه؟):
إيه اللي عملناه؟ (What):
كتبنا استعلام SQL بيفحص عمود الأسماء (Title) في ملف مشاهدات نتفليكس،
وبيستخدم أدوات قطع النصوص (زي SUBSTRING و CHARINDEX) عشان يدور على أي زوائد مكتوبة بعد اسم العمل
(مثل أرقام المواسم Season 1 أو الرموز المزدوجة // والأسماء بلغات تانية) ويمسحها، عشان يتبقى 
اسم المسلسل أو الفيلم صافي ونظيف لوحده.

عملناه ليه؟ (Why):
عشان أسماء الأعمال في ملف نتفليكس كانت "مكركبة" ومليانة تفاصيل المواسم، لكن في ملف "درافت 2" الأساسي (المرجع بتاعنا)
مكتوبة بالاسم الأساسي بس. لو حاولنا نربط الملفين ببعض والأسماء مش شبه بعض بالمللي، الـ
SQL مش هيعرف يقرأهم ولا يدمجهم ببعض. 
فالخطوة دي هي "الكوبري" 
اللي بيخلي الأسماء تطابق بعضها عشان نعرف نطلع تقارير صحيحة بعدين.
*/
-- بنشوف الداتا شكلها ازى فقط 

SELECT 
    Title AS Original_Title,
    CASE 
        WHEN Title LIKE '%: Season%' THEN LTRIM(RTRIM(SUBSTRING(Title, 1, CHARINDEX(': Season', Title) - 1)))
        WHEN Title LIKE '% // %' THEN LTRIM(RTRIM(SUBSTRING(Title, 1, CHARINDEX(' // ', Title) - 1)))
        ELSE Title 
    END AS Clean_Title,
    [Hours Viewed]
FROM What_We_Watched_A_Netflix_Engag$


/* TV SHOWS
Data Aggregation & Creating TV Shows Engagement Table
تجميع ساعات مشاهدة المسلسلات وإنشاء الجدول النهائي

إيه اللي عملناه؟ (What):
استخدمنا نفس كود التنظيف اللي فات، بس ضفنا عليه ٣ حاجات جديدة:
أمر INNER JOIN: عشان نقارن الأسماء النظيفة دي بجدول ['TV Show$'] (درافت 2) ونختار منها المسلسلات فقط.
أمر SUM مع GROUP BY: عشان نجمع (Total) ساعات المشاهدة لكل صفوف المسلسل الواحد (يعني لو ليه 4 مواسم، يجمع ساعاتهم ويحطهم في صف واحد باسم المسلسل).
أمر INTO: عشان ناخد النتيجة النهائية دي كلها ونحفظها في جدول جديد خالص وسميناه TV_Show_Engagement.

عملناه ليه؟ (Why):
لأن الهدف الأساسي هو فصل الداتا. ملف نتفليكس كان سايح على بعضه والأرقام متفرقة على المواسم. بالخطوة دي إحنا فلترنا المسلسلات بس بناءً على تصنيف "درافت 2"، وطلعنا لكل مسلسل رقم إجمالي يمثل مشاهداته كلها، وبقى عندنا جدول جاهز للتحليل.
*/
-- بالمخ تصر

SELECT 
    CleanedData.Clean_Title AS Title,
    SUM(CleanedData.[Hours Viewed]) AS Total_Hours_Viewed
INTO 
    TV_Show_Engagement
FROM 
    (
        SELECT 
            CASE 
                WHEN Title LIKE '%: Season%' THEN LTRIM(RTRIM(SUBSTRING(Title, 1, CHARINDEX(': Season', Title) - 1)))
                WHEN Title LIKE '% // %' THEN LTRIM(RTRIM(SUBSTRING(Title, 1, CHARINDEX(' // ', Title) - 1)))
                ELSE Title 
            END AS Clean_Title,
            [Hours Viewed]
        FROM [What_We_Watched_A_Netflix_Engag$]
    ) AS CleanedData
INNER JOIN 
    ['TV Show$'] ON CleanedData.Clean_Title = ['TV Show$'].title
GROUP BY 
    CleanedData.Clean_Title;

    /* MOVIES
 -     Data Aggregation & Creating Movies Engagement Table
 تجميع مشاهدات الأفلام وإنشاء الجدول النهائي  
 إيه اللي عملناه؟ (What):
استخدمنا نفس منطق الكود السابق لإنشاء جدول جديد للأفلام باسم Movie_Engagement، مع عمل تعديلين بُساط:
مسحنا السطر الخاص بقطع كلمة "Season" (لأن الأفلام ليس لها مواسم)، واكتفينا بالسطر الذي يمسح اللغات الإضافية بعد علامة //.
قمنا بتغيير الجدول المربوط في الـ INNER JOIN ليصبح جدول ['Movie$'] بدلاً من المسلسلات.

عملناه ليه؟ (Why):
عشان نفصل بيانات الأفلام عن المسلسلات الموجودة في ملف نتفليكس الخام. عن طريق مطابقة الأسماء مع جدول الأفلام الأصلي (درافت 2)،
قدرنا نتجاهل أي مسلسل أو عمل غير مسجل عندنا، وطلعنا بجدول نهائي نظيف يحتوي على أسماء 
الأفلام فقط وإجمالي ساعات مشاهدتها، وبكده الداتا بقت جاهزة تماماً للتحليل أو لعمل الداشبورد.
    */

SELECT 
    CleanedData.Clean_Title AS Title,
    SUM(CleanedData.[Hours Viewed]) AS Total_Hours_Viewed
INTO 
    Movie_Engagement
FROM 
    (
        SELECT 
            CASE 
                WHEN Title LIKE '% // %' THEN LTRIM(RTRIM(SUBSTRING(Title, 1, CHARINDEX(' // ', Title) - 1)))
                ELSE Title 
            END AS Clean_Title,
            [Hours Viewed]
        FROM [What_We_Watched_A_Netflix_Engag$]
    ) AS CleanedData
INNER JOIN 
    [Movie$] ON CleanedData.Clean_Title = [Movie$].title
GROUP BY 
    CleanedData.Clean_Title;

    -- NOW:عملت دورة كاملة (ETL Process: Extract, Transform, Load). سحبتي داتا مكركبة، نظفتيها بالـ SQL، وجمعتيها وفصلتيها في جداول نهائية جاهزة على الشغل.



SELECT TOP 10 * FROM TV_Show_Engagement ORDER BY Total_Hours_Viewed DESC;
-- عشان تشوفي أعلى 10 مسلسلات مشاهدة وتتأكدي من شكل الداتا

SELECT TOP 10 * FROM Movie_Engagement ORDER BY Total_Hours_Viewed DESC;
-- عشان تشوفي أعلى 10 أفلام مشاهدة

USE Netflix;

/* ============================================================================
   1. REMOVE HASHTAGS FROM CATALOG TABLES (Movie$ & 'TV Show$')
   مسح الهاشتاجات (#) من أسماء الأفلام والمسلسلات في جداول الكتالوج الأساسية
============================================================================ */
UPDATE [Movie$] SET title = LTRIM(RTRIM(REPLACE(title, '#', '')));
UPDATE ['TV Show$'] SET title = LTRIM(RTRIM(REPLACE(title, '#', '')));


/* ============================================================================
   2. TV SHOWS ENGAGEMENT (FINAL)
   تجميع مشاهدات المسلسلات وربطها بالـ show_id مع الإبقاء على Available Globally?

   إيه اللي عملناه؟ (What):
   1. مسحنا علامات الهاشتاج (#) وأرقام المواسم (Season) واللغات الإضافية (//) من العناوين.
   2. ربطنا الداتا بجدول ['TV Show$'] عن طريق INNER JOIN عشان نسحب عمود [show_id] ونمسح تلقائياً أي عمل ملوش ID عندنا.
   3. حافظنا على عمود [Available Globally?] وجمعنا إجمالي ساعات المشاهدة لكل مسلسل في صف واحد لكل show_id.
============================================================================ */
DROP TABLE IF EXISTS TV_Show_Engagement_Final;

SELECT 
    TV.show_id,
    CleanedData.Clean_Title AS Title,
    MAX(CleanedData.[Available Globally?]) AS [Available Globally?],
    SUM(CleanedData.[Hours Viewed]) AS Total_Hours_Viewed
INTO 
    TV_Show_Engagement_Final
FROM 
    (
        SELECT 
            LTRIM(RTRIM(REPLACE(
                CASE 
                    WHEN Title LIKE '%: Season%' THEN SUBSTRING(Title, 1, CHARINDEX(': Season', Title) - 1)
                    WHEN Title LIKE '% // %' THEN SUBSTRING(Title, 1, CHARINDEX(' // ', Title) - 1)
                    ELSE Title 
                END, 
            '#', ''))) AS Clean_Title,
            [Available Globally?],
            [Hours Viewed]
        FROM [What_We_Watched_A_Netflix_Engag$]
    ) AS CleanedData
INNER JOIN 
    ['TV Show$'] AS TV ON CleanedData.Clean_Title = TV.title
GROUP BY 
    TV.show_id,
    CleanedData.Clean_Title;


/* ============================================================================
   3. MOVIES ENGAGEMENT (FINAL)
   تجميع مشاهدات الأفلام وربطها بالـ show_id مع الإبقاء على Available Globally?
============================================================================ */
DROP TABLE IF EXISTS Movie_Engagement_Final;

SELECT 
    M.show_id,
    CleanedData.Clean_Title AS Title,
    MAX(CleanedData.[Available Globally?]) AS [Available Globally?],
    SUM(CleanedData.[Hours Viewed]) AS Total_Hours_Viewed
INTO 
    Movie_Engagement_Final
FROM 
    (
        SELECT 
            LTRIM(RTRIM(REPLACE(
                CASE 
                    WHEN Title LIKE '% // %' THEN SUBSTRING(Title, 1, CHARINDEX(' // ', Title) - 1)
                    ELSE Title 
                END, 
            '#', ''))) AS Clean_Title,
            [Available Globally?],
            [Hours Viewed]
        FROM [What_We_Watched_A_Netflix_Engag$]
    )ِ AS CleanedData
INNER JOIN 
    [Movie$] AS M ON CleanedData.Clean_Title = M.title
GROUP BY 
    M.show_id,
    CleanedData.Clean_Title;


-- ============================================================================
-- التأكد من شكل الداتا النهائية (Sanity Check)
-- ============================================================================
SELECT TOP 10 * FROM TV_Show_Engagement_Final ORDER BY Total_Hours_Viewed DESC;
SELECT TOP 10 * FROM Movie_Engagement_Final ORDER BY Total_Hours_Viewed DESC;