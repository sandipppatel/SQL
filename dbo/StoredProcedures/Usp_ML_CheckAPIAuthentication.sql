CREATE PROCEDURE [Usp_ML_CheckAPIAuthentication]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 11-22-2021
-- Description	: Check API Authentication
/*
	Parameters	: Exec 
*/
-- =============================================
@ClientID  INT ,
@AuthenticationKey varchar(250) 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT,  @IsAuthenticate bit  = 0,  @KeyEnscrypt varchar(500) = ''

		SET @KeyEnscrypt = dbo.udf_EncryDecry( @AuthenticationKey, 1)

		IF EXISTS(Select 1 from  [dbo].ClientAPIConfig WITH(NOLOCK) WHERE 
					ClientID	=@ClientID  AND 
						AuthenticationKey = @KeyEnscrypt
				)
			BEGIN
				SET @IsAuthenticate = 1
			END

			 

		SELECT @IsAuthenticate as IsAuthenticate
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0 as IsAuthenticate

	END CATCH;
END

GO

