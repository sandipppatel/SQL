


CREATE PROCEDURE [Beta_usp_Get_ClientContactTXN_by_ClientID]
	-- =============================================
	-- Author: Nipul Parikh
	-- Create date	: 06/18/2022
	-- Description	: Get Client Program Office User List
	-- Parameters	: Exec [Usp_Get_ClientHoldingTXN] @ClientID=1
	-- =============================================
	@CompanyID TINYINT=0
	,@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT  ClientContactTxnID
			,CCT.ClientContactName
			,CCT.IsPrimary
		FROM ClientContactTxn CCT WITH (NOLOCK)
		INNER JOIN ClientMaster CM WITH (NOLOCK)
			ON CM.ClientID=CCT.ClientID
		 WHERE CCT.CompanyID= @CompanyID 
		 AND CCT.ClientID = @ClientID
		 AND CCT.IsActive = 1
		 AND CCT.IsPrimary = 1

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

