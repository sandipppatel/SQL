
CREATE PROCEDURE [Beta_usp_GetAll_SMSCandidateList]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 4-3-2019
-- Description	: Get All SMS Candidate List
-- =============================================
 @CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	Select Distinct CM.CandidateID,ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName from SMSMaster SMS WITH(NOLOCK)
			Inner Join CandidateMaster CM With(NOLOCK) ON SMS.CandidateID = CM.CandidateID
			WHERE CM.CompanyID=@CompanyID
			Order by CandidateName ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

