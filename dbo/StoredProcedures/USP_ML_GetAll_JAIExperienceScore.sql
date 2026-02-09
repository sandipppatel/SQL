
CREATE PROCEDURE [USP_ML_GetAll_JAIExperienceScore]
/*
=========================================================
Author		:	Sandip Patel.
Created ON.	:	03Feb 2022
Description :	Get All JAIExperienceScore table data 
Parameter	:	EXEC [dbo].[USP_ML_GetAll_JAIExperienceScore]
=========================================================
--  Change History
=========================================================
Sr.		Date		UpdatedBy		Desc

*/
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			SELECT    JAIExperienceScoreID, ExperienceGreaterThan, ExperienceLessThan, Score 
						FROM            JAIExperienceScore WITH(NOLOCK)


         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

