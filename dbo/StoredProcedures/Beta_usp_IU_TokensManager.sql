CREATE PROCEDURE [Beta_usp_IU_TokensManager]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- =============================================
@TokenID INT=0,
@TokenKey VARCHAR(100)= NULL,
@IssuedOn DATETIME =NULL,
@ExpiresOn DATETIME =NULL,
@CreatedOn DATETIME =NULL,
@CompanyID INT =0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF (NOT EXISTS (SELECT 1 FROM TokenManagerTxn WITH (NOLOCK) WHERE CompanyID = @CompanyID))
			BEGIN
				INSERT INTO [dbo].TokenManagerTxn(TokenKey,IssuedOn,ExpiresOn,CreatedOn,CompanyID)
				VALUES(@TokenKey,@IssuedOn,@ExpiresOn,@CreatedOn,@CompanyID)
				SET @ID = IDENT_CURRENT('TokenManagerTxn')
				SELECT 1
			END
		ELSE
			BEGIN
				UPDATE [dbo].TokenManagerTxn
				SET 
				TokenKey=@TokenKey
				,IssuedOn=@IssuedOn
				,ExpiresOn=@ExpiresOn
				,CreatedOn=@CreatedOn
				WHERE CompanyID= @CompanyID
				SET @ID = @TokenID
				SELECT 1
			END
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

