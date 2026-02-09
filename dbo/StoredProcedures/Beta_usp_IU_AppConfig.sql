


CREATE PROCEDURE [Beta_usp_IU_AppConfig]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update AppConfig for individual 
/*
	Parameters	: Exec [Usp_IU_AppConfig] 1,N'Admin'
*/
-- =============================================
	@KeyID INT=0
	,@KeyText VARCHAR(50)= 0
	,@KeyValue VARCHAR(500) = NULL
	,@CompanyID TINYINT=NULL
	,@Description VARCHAR(250) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				NOT EXISTS (
					SELECT 1
					FROM AppConfig WITH (NOLOCK)
					WHERE KeyID = @KeyID
					)
				)
		BEGIN
			INSERT INTO [dbo].AppConfig (KeyText,KeyValue,CompanyID,Description)
			VALUES (@KeyText,@KeyValue,@CompanyID,@Description )

			SET @ID = IDENT_CURRENT('AppConfig')
		END
		ELSE
		BEGIN
			UPDATE [dbo].AppConfig
			SET KeyValue=@KeyValue ,
			Description =@Description
			WHERE KeyID= @KeyID

			SET @ID = @KeyID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

