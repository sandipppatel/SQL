CREATE PROCEDURE [Usp_IU_UserCompanyTxn]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 27-01-2016
	-- Description	: Insert or update UserCompanyTxn for individual 
	/*Parameters	: Exec [Usp_IU_UserCompanyTxn] 
*/
	-- =============================================
	@UserCompanyTxnID INT = 0
	,@UserID INT = 0
	,@ClientAccountTypeID INT = 0
	,@FromEmailID INT = 0
	,@IsActive BIT = 0
	,@IsDefaultLogin BIT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
					EXISTS (
						SELECT 1
						FROM UserMaster WITH (NOLOCK)
						WHERE UserID = @UserID
						)
				AND EXISTS (
						SELECT 1
						FROM ClientAccountType WITH (NOLOCK)
						WHERE ClientAccountTypeID = @ClientAccountTypeID
						)
				AND EXISTS (
						SELECT 1
						FROM FromEmailMaster WITH (NOLOCK)
						WHERE FromEmailID = @FromEmailID
						)
				)
			
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM UserCompanyTxn WITH (NOLOCK)
						WHERE UserCompanyTxnID = @UserCompanyTxnID
						)
					)
			BEGIN
				INSERT INTO [dbo].UserCompanyTxn (
					UserID
					,ClientAccountTypeID
					,FromEmailID
					,IsActive
					,IsDefaultLogin
					)
				VALUES (
					@UserID
					,@ClientAccountTypeID
					,@FromEmailID
					,@IsActive
					,@IsDefaultLogin
					)

				SET @ID = IDENT_CURRENT('UserCompanyTxn')
			END
			ELSE
			BEGIN
				UPDATE [dbo].UserCompanyTxn
				SET UserID = @UserID
					,ClientAccountTypeID = @ClientAccountTypeID
					,FromEmailID = @FromEmailID
					,IsActive = @IsActive
					,IsDefaultLogin = @IsDefaultLogin
				WHERE UserCompanyTxnID = @UserCompanyTxnID

				SET @ID = @UserCompanyTxnID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

