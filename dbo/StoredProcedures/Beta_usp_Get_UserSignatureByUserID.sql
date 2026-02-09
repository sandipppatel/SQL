

CREATE PROCEDURE [Beta_usp_Get_UserSignatureByUserID]
	-- =============================================
	-- Created By	: Sweta Rana
	-- Create date	: 2-3-2020
	-- Description	: UserMaster for individual UserID
	-- Parameters	: Exec [Beta_usp_Get_UserSignatureByUserID] 1081,1
	
	-- =============================================
	@UserID INT = 0,
	@CompanyID TINYINT=1,
	@ClientAccountTypeID INT=1
    
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT 
			 Extension as Extension,	
			 FM.FromEmailID as FromEmailID,
			FM.Email as CurrentUserEmail,
			UM.DisplayUserName as CurrentUserName ,
			um.UserEmail as LoginUserEmail,
			um.CellPhone as UserCellNo,
			um.WorkPhone as UserWorkPhone
		FROM UserMaster UM WITH(NOLOCK)
		INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
			ON uct.UserID=um.UserID 
		INNER JOIN FromEmailMaster FM WITH(NOLOCK)
			ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1				
		WHERE UM.UserID=@UserID
			AND uct.ClientAccountTypeID=@ClientAccountTypeID
			AND UCT.CompanyID=@CompanyID


END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

