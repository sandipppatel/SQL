CREATE PROCEDURE [Usp_AI_Get_ProcessedSkills]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/9/2023
-- Description: Get Requirement Details based on Requirement ID
-- Parameters: Exec [Usp_AI_Get_ProcessedSkills] @SkillID
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- =============================================
--DECLARE
@SkillID VARCHAR(Max) = NULL
AS
BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
            IF @SkillID IS NOT NULL OR @SkillID<>'' 
              BEGIN
                   DECLARE @SkillSourceID VARCHAR(Max) = NULL
                   SET @SkillSourceID =(SELECT SUBSTRING(@SkillID,CHARINDEX('(',@SkillID)+1, CHARINDEX(')',@SkillID)-2))

                   SELECT [ProcessedSkill] FROM [SkillSource]
                   WHERE [SkillSourceID] IN (SELECT Value FROM dbo.String_Split(@SkillSourceID,','))  
              END            SET NOCOUNT OFF;
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

