
CREATE PROCEDURE [Usp_SC_Get_EmailToCandidateByReqID]
-- =============================================
-- Author:		Aravindhan
-- Create date: 02-Dec-2022
-- Description:get GetEmailToCandidate by Req ID
-- 	Parameters	:	Exec [Usp_SC_GetEmailToCandidateByReqID] 3666
-- =============================================
@RequirementID INT=0 

AS
BEGIN
	BEGIN TRY

	SET NOCOUNT ON;
	
	SELECT [EmailToCandidateID]
      ,[FromEmailID]
      ,[EmailTo]
      ,[EmailSubject]
      ,[EmailBody]
      ,[EmailSentDate]
      ,[EmailSentTypeID]
      ,[RequirementID]
      ,[UserID]
      ,[CompanyID]
      ,[UserTypeID]
      ,[IsSecureEmail]
  FROM [dbo].[EmailToCandidate] WHERE RequirementID = @RequirementID

	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

