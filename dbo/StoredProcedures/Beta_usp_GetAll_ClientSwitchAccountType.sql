CREATE PROCEDURE [Beta_usp_GetAll_ClientSwitchAccountType]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 08-06-2017
	-- Description	: Get All UserWise Record of dbo.ClientAccountType
	--Parameters	: Exec [Usp_GetAll_ClientSwitchAccountType] 
	-- =============================================
	@UserID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;


		SELECT CA.ClientAccountTypeID
			,Perfix
			,ClientAccountName
			,uct.CompanyID
			,COUNT(0) OVER () AS TotalCount
		FROM ClientAccountType CA WITH (NOLOCK) 
		Inner Join UserCompanyTxn UCT ON UCT.ClientAccountTypeID = CA.ClientAccountTypeID
		Inner Join UserMaster UM ON UM.UserID = UCT.UserID
		WHERE UM.UserID = @UserID 
				AND UCT.IsActive = 1
		
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

