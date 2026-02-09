
CREATE PROCEDURE [dbo].[Beta_usp_IU_UserCompanyTxn]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Updated date: 04/30/2025 by Drashti to Select @UserCompanyTxnID 
	-- Description	: Insert or update UserCompanyTxn for individual 
	/*Parameters	: Exec [Usp_IU_UserCompanyTxn] 0,4,0,0,0,0,0
*/
	-- =============================================
	@UserCompanyTxnID INT = 0
	,@UserID INT = 0
	,@ClientAccountTypeID INT = 0
	,@FromEmailID INT = 0
	,@IsActive BIT = 0
	,@IsDefaultLogin BIT = 0
	,@FromDecative BIT=0
	,@CreatedOrModifiedBy INT=0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SELECT @CompanyID=um.CompanyID From UserMaster Um WITH (NOLOCK) WHERE UserID=@UserID
			END
		DECLARE @ID INT=NULL

		IF(@UserCompanyTxnID = 0)
		BEGIN
			SELECT @UserCompanyTxnID = UserCompanyTxnID FROM UserCompanyTxn WITH (NOLOCK)
			WHERE ClientAccountTypeID = @ClientAccountTypeID AND FromEmailID = @FromEmailID AND UserID = @UserID
		END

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
						,CompanyID
						)
					VALUES (
						@UserID
						,@ClientAccountTypeID
						,@FromEmailID
						,@IsActive
						,@IsDefaultLogin
						,@CompanyID
						)

					SET @ID = IDENT_CURRENT('UserCompanyTxn')
										
					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
					SELECT 'UserCompanyTxn','INSERT',@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
				END
			ELSE
				BEGIN
					UPDATE [dbo].UserCompanyTxn
					SET UserID = @UserID
						,ClientAccountTypeID = @ClientAccountTypeID
						,FromEmailID = @FromEmailID
						,IsActive = @IsActive
						,IsDefaultLogin = @IsDefaultLogin
						,CompanyID=@CompanyID
					WHERE UserCompanyTxnID = @UserCompanyTxnID

					SET @ID = @UserCompanyTxnID

					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
					SELECT 'UserCompanyTxn','UPDATE',@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
				END
			
			IF(@FromDecative=1)
				BEGIN
					UPDATE FromEmailMaster SET IsActive=0 WHERE FromEmailID=@FromEmailID
						AND UserID=@UserID

					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
					SELECT 'FromEmailMaster','UPDATE',@FromEmailID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
				END
			SELECT @ID
		END

		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

