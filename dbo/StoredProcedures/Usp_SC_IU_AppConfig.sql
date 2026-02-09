
CREATE PROCEDURE[Usp_SC_IU_AppConfig]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 05/11/2022
	-- Description	: Insert or update appconfig for application setting based on client or master
	-- Parameters	: Exec [Usp_SC_IU_AppConfig] 0,N'Setting.App','TalentArbor',110,1
	-- =============================================
@KeyID INT=0
,@KeyText VARCHAR(50)=NULL
,@KeyValue VARCHAR(500)=NULL
,@Description VARCHAR(250)=NULL
,@ClientID INT =NULL
,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		DECLARE @ID INT=0

		IF(@CompanyID=0)
			BEGIN
				SET @CompanyID=1
			END
		IF (@KeyText <> '' AND @KeyText IS NOT NULL)
			BEGIN
				IF(@ClientID IS NOT NULL AND @ClientID>0)
					BEGIN
						IF NOT EXISTS ( SELECT 1 FROM AppConfig WITH (NOLOCK) WHERE KeyText= @KeyText AND ClientID=@ClientID)
							BEGIN
								INSERT INTO [dbo].AppConfig(KeyText,KeyValue,ClientID,CompanyID,Description)
								VALUES (@KeyText,@KeyValue,@ClientID,@CompanyID,@Description)
								SET @ID = IDENT_CURRENT('AppConfig')
							END
						ELSE
							BEGIN
								UPDATE [dbo].AppConfig
									SET KeyValue = @KeyValue
									,Description=@Description
								WHERE KeyID=@KeyID
								SET @ID = @KeyID
							END
					END
				ELSE
					BEGIN
						IF NOT EXISTS ( SELECT 1 FROM AppConfig WITH (NOLOCK) WHERE KeyText= @KeyText AND ClientID IS NULL AND CompanyID=@CompanyID)
							BEGIN
								INSERT INTO [dbo].AppConfig(KeyText,KeyValue,ClientID,CompanyID,Description)
								VALUES (@KeyText,@KeyValue,NULL,@CompanyID,@Description)
								SET @ID = IDENT_CURRENT('AppConfig')
							END
						ELSE
							BEGIN
								UPDATE [dbo].AppConfig
									SET KeyValue = @KeyValue
									,Description=@Description
								WHERE KeyID=@KeyID
								SET @ID = @KeyID
							END
					END
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

