
CREATE PROCEDURE[Usp_SC_HasLoggedIn] 

-- =============================================
-- Author:		Anthony Mallgren
-- Create date: March 18th, 2021
-- Description:	Returns true or false depending on if a user has previously logged in.
-- =============================================
/*
Usp_SC_HasLoggedIn 7749
*/
	-- Add the parameters for the stored procedure here
	@UserID int = 0
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here

	DECLARE @result BIT = 0

	IF (SELECT COUNT(1)
		FROM UserSessionTxn WITH (NOLOCK)
		WHERE UserID = @UserID 
		GROUP BY UserID) > 0
	BEGIN 
		SET @result = 1;
	END

	SELECT @result;

END

GO

