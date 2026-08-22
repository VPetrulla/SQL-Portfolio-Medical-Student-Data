/*File author: Victoria Petrulla
File Date: 8/22/2026
The purpose of this file is to demonstrate my ability to manipulate data using Oracle SQL code
I am using open source mental health data collected from medical students
I am also using two randomized datasets including demographic data, GPA, MCAT scores, clinical experience, research experience, publications,
STEP 1, 2, and 3 scores that were created by me to reflect the population percentages of medical school students (demographic data) 
and the range of scores(GPA, MCAT)/percent of students passing (Step 1)/percentiles(Step 2 and 3)
*/

/*I will:
1. Join the medical student data with the exam score data 
2. Recode the character variables to numeric/binary variables (e.g., Yes/No to 1/0, Pass/Fail to 1/0)
3. Create new columns by recoding the step_1_score and step_2_score columns to pass/fail (1/0)
4. Counts of each column by gender and ethnicity (research experience, clincial experience, step 1 pass/fail, step 2 pass/fail, step 3 pass/fail) 
5. Explore the following questions:
    a. Do students who had prior clinical experience have higher MCAT scores? What were the average MCAT scores of students who has prior clinical experience vs. those who did not?
    b. Do students with research experience have a higher GPA? What was the average GPA of students who had research experience vs. those who did not?
    c. Does gender impact the number of publications? What was the average number of publications in this sample by gender?
7. Export the dataset to complete further analyses in R 
    a. Can GPA, MCAT score, clinical experience, research experience, and number of publications predict Step 1, 2, and 3 scores?
    b. Does mental health moderate these relations?
*/

--First, I want to create a new table that joins all data from medical_students_data and med_students_exam score by id

CREATE TABLE merged_data_scores AS
SELECT 
    COALESCE(med_students_data.id, med_students_exam_score.id) AS id_column,
    med_students_data.gender,
    med_students_data.ethnicity,
    med_students_data.gpa,
    med_students_data.mcat,
    med_students_data.clin_exper,
    med_students_data.research_exper,
    med_students_data.pub_count,
    med_students_exam_score.step_1_score,
    med_students_exam_score.step_2_score,
    med_students_exam_score.step_3_score
FROM med_students_data
FULL OUTER JOIN med_students_exam_score ON med_students_data.id = med_students_exam_score.id;

--Next I want to recode clin_exper variable (Yes = 1, No = 0), research_exper (Yes = 1, No = 0), step_1_score (Pass = 1, Fail = 0)

UPDATE merged_data_scores
SET clin_exper = CASE clin_exper WHEN 'Yes' THEN '1' WHEN 'No' THEN '0' END,
    research_exper = CASE research_exper WHEN 'Yes' THEN '1' WHEN 'No' THEN '0' END,
    step_1_score = CASE step_1_score WHEN 'Pass' THEN '1' WHEN 'Fail' THEN '0' END
WHERE clin_exper IN ('Yes', 'No')
OR research_exper IN ('Yes', 'No')
OR step_1_score IN ('Pass', 'Fail');
COMMIT;

--I also want to create two new columns: step_2_pass_fail and step_3_pass_fail where I recode the step_2_score and step_3_score columns based on the cutoff scores (step 2 cutoff is 218; step 3 cutoff is 200)
--First is the step_2_pass_fail column, where a score greater than or equal to 218 indicates passing (1) and a score less than 218 is failing (0)
ALTER TABLE merged_data_scores 
ADD step_2_pass_fail NUMBER(1,0);
UPDATE merged_data_scores
SET step_2_pass_fail = CASE 
    WHEN step_2_score >= 218 THEN 1
    WHEN step_2_score < 218 THEN 0
END;

--Next is the step_3_pass_fail column, where a score greater than or equal to 200 is passing (1) and a score < 200 is failing (0)
ALTER TABLE merged_data_scores 
ADD step_3_pass_fail NUMBER(1,0);
UPDATE merged_data_scores
SET step_3_pass_fail = CASE 
    WHEN step_3_score >= 200 THEN 1
    WHEN step_3_score < 200 THEN 0
END;

--Next we want counts of the clinical experience, research experience, and mcat, step 1, step 2, step 3 pass/fail by gender and ethnicity

SELECT 
    gender,
    ethnicity,
    COUNT(*) AS total_count,
    SUM(CASE WHEN clin_exper = 1 THEN 1 ELSE 0 END) AS clin_exper_count,
    SUM(CASE WHEN research_exper = 1 THEN 1 ELSE 0 END) AS research_exper_count,
    SUM(CASE WHEN step_1_score = 1 THEN 1 ELSE 0 END) AS step_1_count,
    SUM(CASE WHEN step_2_pass_fail = 1 THEN 1 ELSE 0 END) AS step_2_count,
    SUM(CASE WHEN step_3_pass_fail = 1 THEN 1 ELSE 0 END) AS step_3_count
FROM 
    merged_data_scores
GROUP BY 
    gender,
    ethnicity;


--a. Do students who had prior clinical experience have higher MCAT scores?
--Calculate average MCAT scores for those who has previous clinical experience (clin_exper = 1) vs those who did not (clin_exper = 0)
SELECT clin_exper, AVG(mcat) AS avg_mcat
FROM MERGED_DATA_SCORES
GROUP BY clin_exper;
--*Result, those with clinical experience had an average MCAT score of 514.53, while those with no clinical experience had an average score of 512.75, so likely no statistically significant difference, although this must be tested

--b. Do students with research experience have a higher GPA? 
---Calculate average GPA by research experience
SELECT research_exper, AVG(gpa) AS avg_gpa
FROM MERGED_DATA_SCORES
GROUP BY research_exper;
--*Result, those with and without research experience had a GPA of 3.69, so there was no difference between the groups


 ---c. Does gender impact the number of publications?
 --Calculate average publications by gender
 SELECT gender, AVG(PUB_COUNT) AS avg_pubs
FROM MERGED_DATA_SCORES
GROUP BY gender;
--*Result, there was no difference across genders in the average amount of publications

