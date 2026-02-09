

CREATE PROCEDURE [Beta_usp_Delete_ClientJobTitleTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 04/01/2021
	-- Description	: Delete ClientJobTitleTxn for individual 
	--Parameters	: Exec [Beta_usp_Delete_ClientJobTitleTxn] 
	-- =============================================
	@CompanyID tinyint=1
	,@ClientJobTitleTxnID INT= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1
			DELETE FROM ClientJobTitleTxn
				WHERE ClientJobTitleTxnID=@ClientJobTitleTxnID AND CompanyID=@CompanyID
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

