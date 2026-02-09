
CREATE PROCEDURE[Usp_SC_SupportProvider_Delete_ContractFile] 
-- =============================================
-- Author:		Ravisha joshi
-- Create date: 15 Aug 2023
-- Description:	delete contract files
-- =============================================
	-- Add the parameters for the stored procedure here
	@ClientReferralDocumentID INT = 0
AS
BEGIN
	BEGIN TRY
    SET NOCOUNT ON
		UPDATE ClientReferralDocumentTxn SET IsActive = 0
				WHERE ClientReferralDocumentID = @ClientReferralDocumentID
	SET NOCOUNT OFF
		SELECT 1
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 0
	END CATCH;
END

GO

