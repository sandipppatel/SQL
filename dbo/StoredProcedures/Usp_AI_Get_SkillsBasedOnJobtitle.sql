CREATE PROCEDURE [Usp_AI_Get_SkillsBasedOnJobtitle]
-- =============================================
-- Author: Sandip Patel.
-- Create date: 17/Jan/2024
-- Description: Get Skills from SkillsourceTable based on Jobtitle
-- Parameters: Exec [Usp_AI_Get_SkillsBasedOnJobtitle] @JobTitle = '"system admin"'
-- =============================================
--DECLARE
@JobTitle VARCHAR(150) = NULL
AS
BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
          
			;WITH SKL as(
				SELECT ss.SkillSourceID,  
					ss.ProcessedSkill, 
					SS.[Count], 
					ROW_NUMBER() OVER(Partition by SS.Skills ORder by RM.RequirementID desc) SNo 
				FROM RequirementMaster RM WITH(NOLOCK) 
				INNER JOIN JobTitleMaster JTM  WITH(NOLOCK)  ON RM.JobTitleID = JTM.JobTitleID
				INNER JOIN SkillParsedTXN SP  WITH(NOLOCK)  ON RM.RequirementID = SP.RequirementID
				INNER JOIN SkillSource SS  WITH(NOLOCK)  ON ss.SkillSourceID = SP.SkillSourceID
				Where Contains( JTM.JobTitleText ,@JobTitle ) 
			)
			Select SkillSourceID, ProcessedSkill
				from SKL Where SNo = 1 Order by [Count] desc
        SET NOCOUNT OFF;
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

