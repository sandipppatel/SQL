CREATE PROCEDURE [Usp_RTN_CRAEncryption] 
/*
Author		: Sandip Patel;
CREATED On	: 25/01/2019
Description : Generate the Encryption Value from Plaint text
Parameters	: EXEC [dbo].[Usp_RTN_CRAEncryption] '123456789&qwe'
*/
--DECLARE
 @CRAValue VARCHAR(100) = NULL
 AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		--SELECT [dbo].[Encrypt](@CRAValue,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256)
		SELECT [dbo].[AESEncrypt](@CRAValue)
 		 
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

