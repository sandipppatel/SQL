CREATE PROCEDURE [Beta_usp_Get_ClientHoldingTXN]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 23/09/2019
	-- Description	: ClientHoldingTXN
	-- Parameters	: Exec [Usp_Get_ClientHoldingTXN] @ClientID=1
	-- =============================================
	@CompanyID TINYINT=0
	,@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		Select CHT.UserID
		,UM.DisplayUserName AS UserName
		,CASE WHEN CHT.RoleID IN(2,32,33) THEN 2 
		 WHEN CHT.RoleID IN(14,13) THEN 14 
		 WHEN CHT.RoleID IN(11,12,27,29) THEN 11 ELSE 0 END AS RoleID
		 FROM ClientHoldingTxn CHT WITH(NOLOCK)
		 INNER JOIN UserMaster UM WITH(NOLOCK) ON CHT.UserID = UM.UserID 
		 WHERE CHT.CompanyID=@CompanyID 
		 AND ClientID = @ClientID
		 AND CHT.IsActive = 1

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

