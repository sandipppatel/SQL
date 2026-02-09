CREATE PROCEDURE [Usp_Ai_InsertCountInToSkillSource]
--==================================================
-- Author		: Sunil Jadhav
-- Create date	: 12 May 2022
-- Description	: Insert Count Into SkillSource table
-- Parameters	: EXEC [Usp_Ai_InsertCountInToSkillSource]  1, 1 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- =============================================
--DECLARE
@SkillSourceID INT =0,
@Count         INT =0 
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			        UPDATE [SkillSource]
			       	SET [Count]=@Count 	
			       	WHERE SkillSourceID=@SkillSourceID						 
			       		        
			 SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

