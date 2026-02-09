CREATE PROCEDURE [Beta_usp_IU_CompanyServerMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/12/2017
-- Description	: Insert or update CompanyServerMaster for individual 
/*
	Parameters	: Exec [Usp_IU_CompanyServerMaster] 
*/
-- =============================================
	@CompanyServerID INT = 0
	,@ServerName VARCHAR(255) = NULL
	,@Port INT = 0
	,@MailProtocolID int= 0
	,@IsSSLRequired BIT = 0
	,@IsActive BIT = 0
	,@CompanyID TINYINT = 0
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
					,MailProtocolID
					,IsSMTPOrPOP3
					,IsSSLRequired
					,IsActive
					,CompanyID
					)
				VALUES (
					 RTRIM(LTRIM(@ServerName))
					,@Port
					,@MailProtocolID
					,CASE WHEN @MailProtocolID=1 then 1 else 0 end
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
					,MailProtocolID= @MailProtocolID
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

