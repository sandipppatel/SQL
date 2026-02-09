
CREATE PROCEDURE [Beta_usp_Get_Hired_Candidate_Documents]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 01/31/2019
-- Description	: get ClientHiringDocument for individual 
-- Parameters	: Exec [Beta_usp_Get_Hired_Candidate_Documents] @ClientHiringDocumentID=1,@CompanyID=1
-- =============================================
@ClientHiringDocumentID INT = 0	
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT ClientHiringDocumentID
			,ClientID
			,ContractTypeID
			,IsDocumentVerified
			,HiringDocumentName
			,HiringDocument
			,HiringDocumentLabel
			,DocumentExtension
			,DocumentType
			,ClientDocumentOnContractID
			,EmploymentOATXNID
			,CreatedBy
			,ModifiedBy FROM ClientHiringDocument WITH(NOLOCK)
		WHERE ClientHiringDocumentID = @ClientHiringDocumentID
			AND CompanyID=@CompanyID			
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

