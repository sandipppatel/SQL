

CREATE PROCEDURE [Beta_usp_Delete_ClientSkillTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 04/01/2021
	-- Description	: Delete ClientSkillTxn for individual 
	--Parameters	: Exec [Beta_usp_Delete_ClientSkillTxn] 
	-- =============================================
	@CompanyID tinyint=0
	,@ClientSkillTxnID INT= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=1
			DELETE FROM ClientSkillTxn
				WHERE ClientSkillTxnID=@ClientSkillTxnID AND CompanyID=@CompanyID
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

