
CREATE PROCEDURE [Beta_usp_Delete_Hired_Candidate_Documents]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 01/31/2019
-- Description	: Delete ClientHiringDocument for individual 
-- Parameters	: Exec [Beta_usp_Delete_Hired_Candidate_Documents] @ClientHiringDocumentID=0,1,1
-- =============================================
@ClientHiringDocumentID INT = 0
,@EmploymentOATXNID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DELETE FROM ClientHiringDocument
		WHERE ClientHiringDocumentID = @ClientHiringDocumentID
			AND CompanyID=@CompanyID

		
		EXEC Beta_usp_GetAll_Hired_Candidate_Documents @EmploymentOATXNID,@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

