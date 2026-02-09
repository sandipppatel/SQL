CREATE PROCEDURE [Usp_IU_FromEmailMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 27-01-2016
	-- Description	: Insert or update FromEmailMaster for individual 
	/*Parameters	: Exec [Usp_IU_FromEmailMaster] 
*/
	-- =============================================
	@FromEmailID INT = 0
	,@Email VARCHAR(255) = NULL
	,@UserName VARCHAR(250) = NULL
	,@Password VARCHAR(255) = NULL
	,@CompanyServerID INT = 0
	,@IsActive BIT = 0
	,@UserID INT = 0
	,@ClientAccountTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@Email <> ''
				AND @Email IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM CompanyServerMaster WITH (NOLOCK)
						WHERE CompanyServerID = @CompanyServerID
						)
				AND EXISTS (
						SELECT 1
						FROM ClientAccountType WITH (NOLOCK)
						WHERE ClientAccountTypeID = @ClientAccountTypeID
						)
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM FromEmailMaster WITH (NOLOCK)
						WHERE FromEmailID = @FromEmailID
						)
					)
			BEGIN
				INSERT INTO [dbo].FromEmailMaster (
					Email
					,UserName
					,Password
					,CompanyServerID
					,IsActive
					,UserID
					,ClientAccountTypeID
					)
				VALUES (
					 RTRIM(LTRIM(@Email))
					,RTRIM(LTRIM(@UserName))
					,RTRIM(LTRIM(@Password))
					,@CompanyServerID
					,@IsActive
					,@UserID
					,@ClientAccountTypeID
					)

				SET @ID = IDENT_CURRENT('FromEmailMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].FromEmailMaster
				SET Email = RTRIM(LTRIM(@Email))
					,UserName = RTRIM(LTRIM(@UserName))
					,Password = RTRIM(LTRIM(@Password))
					,CompanyServerID = @CompanyServerID
					,IsActive = @IsActive
					,UserID = @UserID
					,ClientAccountTypeID = @ClientAccountTypeID
				WHERE FromEmailID = @FromEmailID

				SET @ID = @FromEmailID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

