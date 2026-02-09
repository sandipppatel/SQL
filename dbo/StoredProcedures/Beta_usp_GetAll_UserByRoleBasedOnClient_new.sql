



CREATE PROCEDURE [Beta_usp_GetAll_UserByRoleBasedOnClient_new]
/*
Author		: Neal T - Modified
Updated NO  : 4/22/2022
Description : Retrive the exec [Beta_usp_GetAll_UserByRoleBasedOnClient_new] 248, 1, 2, 1
*/
	@ClientID INT=NULL
	,@CompanyID TINYINT=NULL
	,@RoleID INT=NULL
	,@ClientAccountTypeID INT=NULL
	,@IsPrimary BIT=NULL
	
AS
BEGIN
	BEGIN TRY

	IF @RoleID=0
		BEGIN
			SET @RoleID=NULL
		END
	
	
	IF @ClientAccountTypeID=0
		BEGIN
			SET @ClientAccountTypeID=NULL
		END
	
	Select ClientHoldingTxnID
					,cht.ClientID
					,cht.UserID
					,cht.RoleID
					,cht.IsPrimary
					,UMM.DisplayUserName
			from ClientHoldingTxn cht WITH (NOLOCK) 
			INNER JOIN UserMaster UMM WITH (NOLOCK) ON UMM.UserID = cht.UserID
			WHERE cht.ClientID = @ClientID
			AND cht.RoleID = @RoleID
			AND cht.IsActive = 1
			AND(@IsPrimary IS NULL OR ISNULL(cht.IsPrimary, 0) = @IsPrimary)

			--This is another way of implementation
			   --@IsPrimary IS NULL
			   --   OR (@IsPrimary = 1 AND cht.IsPrimary = 1)
			   --   OR ( @IsPrimary = 0 AND (cht.IsPrimary IS NULL OR cht.IsPrimary = 0))

			AND cht.CompanyID = @CompanyID 
			ORDER BY UMM.DisplayUserName ASC	
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

