CREATE PROCEDURE [Usp_IU_CompanyServerMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 19-01-2016
-- Description	: Insert or update CompanyServerMaster for individual 
/*
	Parameters	: Exec [Usp_IU_CompanyServerMaster] 
*/
-- =============================================
	@CompanyServerID INT = 0
	,@ServerName VARCHAR(255) = NULL
	,@Port INT = 0
	,@IsSMTPOrPOP3 BIT = 0
	,@IsSSLRequired BIT = 0
	,@IsActive BIT = 0
	,@CompanyID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@ServerName <> ''
				AND @ServerName IS NOT NULL
				AND @Port <> 0
				AND @Port IS NOT NULL
				AND @CompanyID <> 0
				AND @CompanyID IS NOT NULL
				)
		BEGIN
			IF (@CompanyServerID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM CompanyServerMaster WITH (NOLOCK)
						WHERE CompanyServerID = @CompanyServerID
						)
					)
			BEGIN
				INSERT INTO [dbo].CompanyServerMaster (
					ServerName
					,Port
					,IsSMTPOrPOP3
					,IsSSLRequired
					,IsActive
					,CompanyID
					)
				VALUES (
					 RTRIM(LTRIM(@ServerName))
					,@Port
					,@IsSMTPOrPOP3
					,@IsSSLRequired
					,@IsActive
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('CompanyServerMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CompanyServerMaster
				SET ServerName = RTRIM(LTRIM(@ServerName))
					,Port = @Port
					,IsSMTPOrPOP3 = @IsSMTPOrPOP3
					,IsSSLRequired = @IsSSLRequired
					,IsActive = @IsActive
					,CompanyID = @CompanyID
				WHERE CompanyServerID = @CompanyServerID

				SET @ID = @CompanyServerID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

