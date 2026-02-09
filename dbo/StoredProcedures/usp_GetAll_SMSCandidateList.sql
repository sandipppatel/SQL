



CREATE PROCEDURE [usp_GetAll_SMSCandidateList]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 12-01-2018
-- Description	: Get All SMS Candidate List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	Select Distinct CM.CandidateID,ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName from SMSMaster SMS With(NOLOCK)
			Inner Join CandidateMaster CM With(NOLOCK) ON SMS.CandidateID = CM.CandidateID
			Order by CandidateName ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

