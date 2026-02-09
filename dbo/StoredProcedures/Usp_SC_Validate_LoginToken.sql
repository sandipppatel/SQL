
CREATE PROCEDURE[Usp_SC_Validate_LoginToken]	
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 2024-03-12
-- Description:	Validate login token
-- EXEC Usp_SC_Validate_LoginToken 'f47a1fc2-cea3-452a-b2dd-ac00181723fe'
-- =============================================
@Token UNIQUEIDENTIFIER = NULL
AS
BEGIN 
	SET NOCOUNT ON;

    BEGIN TRY
		IF EXISTS(SELECT 1 FROM LoginToken WITH(NOLOCK) WHERE Token	= @Token AND ExpiryDate IS NULL)
		BEGIN
			--UPDATE LoginToken SET ExpiryDate = GETDATE() WHERE Token = @Token;					
			SELECT 
				LT.Token,
				LT.TableName,
				LT.IdentityKey,
				LT.FromPlatformId,
				LT.ToPlatformId
			FROM LoginToken LT WITH(NOLOCK) WHERE Token = @Token; 
		END 
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH

	SET NOCOUNT OFF;
END

GO

