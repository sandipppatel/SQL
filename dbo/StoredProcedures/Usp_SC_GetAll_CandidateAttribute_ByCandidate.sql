
CREATE PROCEDURE [Usp_SC_GetAll_CandidateAttribute_ByCandidate]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 2024-08-28
-- Description:	Update candidate attribute
-- ============================================= 
@CandidateID AS INT
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		SELECT
			CA.CandidateAttributeID
		   ,CA.CandidateID
		   ,CA.AttributeName
		   ,CA.AttributeValue
		   ,CA.IpAddress
		   ,CA.BrowserInfo
		   ,CA.CreatedDate
		   ,CA.CreatedBy
		   ,CA.UpdatedDate
		   ,CA.UpdatedBy
		FROM [dbo].[CandidateAttribute] CA WITH (NOLOCK)
		WHERE CA.CandidateID = @CandidateID;

	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

