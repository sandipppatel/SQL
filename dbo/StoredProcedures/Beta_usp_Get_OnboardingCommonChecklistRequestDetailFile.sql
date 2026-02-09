CREATE PROCEDURE [Beta_usp_Get_OnboardingCommonChecklistRequestDetailFile]
-- =============================================
-- Author:		Sweta Rana
-- Create date:	2022-09-29
-- Description:	Get request detail files on offer accepted edit for common checklist
-- =============================================
@CompanyID TINYINT=0
,@OnboardingCommonChecklistRequestDetailFileID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT OnboardingCommonChecklistRequestDetailFileID
				,OnboardingCommonChecklistRequestDetailID
				,[File]
				,[FileName]
				,UploadDate
				,UploadedBy
				,CompanyID
             FROM OnboardingCommonChecklistRequestDetailFile FL WITH(NOLOCK)
             WHERE FL.OnboardingCommonChecklistRequestDetailID= @OnboardingCommonChecklistRequestDetailFileID
			 AND FL.CompanyID=@CompanyID
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

