CREATE PROCEDURE [USP_ML_GetAll_JAIJobTraining]
/*
=========================================================
Author		:	Sandip Patel.
Created ON.	:	18/Mar/2021
Description :	Get All JAI Job training table data 
Parameter	:	EXEC [dbo].[USP_ML_GetAll_JAIJobTraining]
=========================================================
--  Change History
=========================================================
Sr.		Date		UpdatedBy		Desc

*/
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			Select RequirementJobDescription, 
                        JobTitleText, 
                        CityName,
                        StateName, ISNULL(ManualJAIScore,0) ManualJAIScore , ISNULL(SAScore,0)  SAScore, ISNULL(JobSkills,'')   JobSkills
						from JAIJobTraining WITH(NOLOCK) WHERE (ISNULL(ManualJAIScore,0) > 0 OR ISNULL(SAScore,0) > 0) and JobTitleText IS NOT NULL
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

