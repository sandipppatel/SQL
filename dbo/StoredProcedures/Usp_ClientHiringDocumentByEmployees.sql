


CREATE PROCEDURE [Usp_ClientHiringDocumentByEmployees] 
/*
Author		:	Haresh 
Updated ON.	:	20/08/2015
Description :	Candidate hiring document Details
Parameter	:	Exec [Usp_ClientHiringDocumentByEmployees]  @EmploymentID  = 15
*/
@EmploymentOATXNID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		SELECT ClientHiringDocumentID
			,ClientDocumentOnContractID
			,HiringDocumentName
			,HiringDocumentLabel
			,IsDocumentVerified
			,ClientID
			,ContractTypeID
		FROM ClientHiringDocument chm WITH(NOLOCK)			
		WHERE chm.EmploymentOATXNID= @EmploymentOATXNID
		 
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

