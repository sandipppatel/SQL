

CREATE PROCEDURE [Beta_usp_Get_UserCompanyTxn]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 27-01-2016
	-- Description	: UserCompanyTxn for individual UserCompanyTxnID
	--Parameters	: Exec [Usp_Get_UserCompanyTxn] @UserCompanyTxnID=1
	-- =============================================
	@UserCompanyTxnID INT = 0
	,@UserID Int = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@UserCompanyTxnID<>0)
		BEGIN
			SELECT UserCompanyTxnID
				,UserID
				,ClientAccountTypeID
				,FromEmailID
				,IsActive
				,IsDefaultLogin
				,CompanyID
			FROM UserCompanyTxn WITH (NOLOCK)
			WHERE UserCompanyTxnID = @UserCompanyTxnID
		END
		IF(@UserID<>0)
		BEGIN
			SELECT UserCompanyTxnID
				,UserID
				,ClientAccountTypeID
				,FromEmailID
				,IsActive
				,IsDefaultLogin
				,CompanyID
			FROM UserCompanyTxn WITH (NOLOCK)
			WHERE UserID = @UserID
		END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

