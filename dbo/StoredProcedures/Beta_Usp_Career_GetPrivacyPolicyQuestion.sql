CREATE PROCEDURE [Beta_Usp_Career_GetPrivacyPolicyQuestion]
-- =============================================
-- Author:		Apeksha Patel
-- Create date:	10-June-2019
-- Description:	Get Privacy Policy Question for contact us page
-- EXEC Beta_Usp_Career_GetPrivacyPolicyQuestion 
-- =============================================
-- Add the parameters for the stored procedure here	
 @ID          INT           = 0 --Default Param required for service for App team

AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
        
         -- Insert statements for procedure here
         BEGIN TRY
             SELECT PPQM.PrivacyPolicyQuestionMasterID,
                    PPQM.QustionDescription,
                    COUNT(0) OVER() AS TotalCount
             FROM [PrivacyPolicyQuestionMaster] PPQM WITH (NOLOCK)
			 WHERE PPQM.IsActive = 1;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

