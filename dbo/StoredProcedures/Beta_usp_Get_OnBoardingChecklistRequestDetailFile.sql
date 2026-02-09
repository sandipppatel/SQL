
CREATE PROCEDURE [Beta_usp_Get_OnBoardingChecklistRequestDetailFile]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	06/24/2021
-- Description:	Get request detail files on offer accepted edit
-- =============================================
@CompanyID TINYINT=0
,@OnboardingChecklistRequestDetailID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT OnBoradingChecklistRequestDetailFileID
				,OnboardingChecklistRequestDetailID
				,[File]
				,[FileName]
				,UploadDate
				,UploadedBy
				,CompanyID
             FROM OnBoradingChecklistRequestDetailFile FL WITH(NOLOCK)
             WHERE FL.OnboardingChecklistRequestDetailID= @OnboardingChecklistRequestDetailID
			 AND FL.CompanyID=@CompanyID
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

