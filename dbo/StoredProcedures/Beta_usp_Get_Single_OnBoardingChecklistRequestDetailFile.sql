CREATE PROCEDURE [Beta_usp_Get_Single_OnBoardingChecklistRequestDetailFile]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	06/28/2021
-- Description:	Get request detail files on offer accepted edit
-- =============================================
@CompanyID TINYINT=0
,@OnBoradingChecklistRequestDetailFileID INT = 0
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
             WHERE FL.OnBoradingChecklistRequestDetailFileID= @OnBoradingChecklistRequestDetailFileID
			 AND FL.CompanyID=@CompanyID
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

