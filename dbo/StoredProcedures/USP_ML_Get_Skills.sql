CREATE PROCEDURE [USP_ML_Get_Skills] 

/*
Author		 : Mehul
Updated On	 : 29/03/2019
Description	 : Fecth records for Requirement
Parameters	 : EXEC [USP_ML_Get_RequirementRecords]  116

Input:
Job Description
Output: TSC Layout
JD
Title
Skills
Company
Location (City, state, zip code)
Experience
Must have Skills
Responsibilities
Education / Qualification
Certification
SELECT * FROM RequirementMaster where RequirementID = 65707
SELECT * FROM RequirementSearchString where RequirementID = 62529
SELECT * FROM RequirementLocation where RequirementID = 65707
SELECT * FROM RequirementOtherLocation where RequirementID = 65707
SELECT top 50 * FROM Errorhandling where RequirementID = 62529

DECLARE 
*/
@RequirementJobDescription VARCHAR(MAX) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   --SET @RequirementJobDescription = REPLACE(@RequirementJobDescription, char(39),'')
             SELECT SkillName =
             (
                 SELECT STUFF(
                             (
                                 SELECT DISTINCT
                                        ','+SkillName
                                 FROM ML_SkillMaster SM WITH (NOLOCK)
                                 WHERE CHARINDEX(' '+RTRIM(LTRIM(sm.Skillname))+',', @RequirementJobDescription) > 1
                                       OR CHARINDEX(' '+RTRIM(LTRIM(sm.Skillname))+' ', @RequirementJobDescription) > 1
                                       AND SkillName NOT IN('OR', '1')
                                 FOR XML PATH('')
                             ), 1, 1, '')
             );
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

