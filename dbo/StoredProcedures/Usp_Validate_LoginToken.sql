
CREATE PROCEDURE [Usp_Validate_LoginToken]
-- =============================================
-- Author:		Shailesh Desai
-- Create date: 17 Mar 2023
-- Description:	To create request for auto login
-- =============================================
	-- Add the parameters for the stored procedure here
	@Token		UNIQUEIDENTIFIER = NULL
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	BEGIN TRY
		IF EXISTS(SELECT 1 FROM LoginToken WITH(NOLOCK) WHERE Token	= @Token AND ExpiryDate IS NULL)
		BEGIN
			UPDATE LoginToken SET ExpiryDate = GETDATE() WHERE Token	= @Token;
			
			SELECT IdentityKey AS 'Validate' FROM LoginToken WITH(NOLOCK) WHERE Token	= @Token
		END
		ELSE
		BEGIN
			SELECT NULL AS 'Validate'	
		END
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH

	SET NOCOUNT OFF;
END

GO

