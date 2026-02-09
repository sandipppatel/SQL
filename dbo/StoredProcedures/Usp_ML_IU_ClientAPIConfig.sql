CREATE PROCEDURE [Usp_ML_IU_ClientAPIConfig]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 11-22-2021
-- Description	: Insert  Client Api Configuration for API Access.
/*
	Parameters	: Exec 
*/
-- =============================================
@ClientID  INT ,
@AuthenticationKey varchar(250),
@APICallCount INT
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 , @KeyEnscrypt varchar(500) = ''

		SET @KeyEnscrypt = dbo.udf_EncryDecry( @AuthenticationKey, 1)
		IF NOT EXISTS(Select 1 from [dbo].ClientAPIConfig Where ClientID = @ClientID)
		BEGIN
			INSERT INTO [dbo].ClientAPIConfig 
					(ClientID	,
						AuthenticationKey	,
						APICallCount)
				VALUES (@ClientID	,
						@KeyEnscrypt	,
						@APICallCount)

				SET @ID = IDENT_CURRENT('ClientAPIConfig')
		END	 
		ELSE
		BEGIN
				UPDATE [dbo].ClientAPIConfig
					SET AuthenticationKey = @KeyEnscrypt,
					APICallCount = @APICallCount
					Where ClientID = @ClientID
		ENd
			
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

