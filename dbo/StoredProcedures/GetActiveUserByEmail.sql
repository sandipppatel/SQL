-- ==============================================
-- Author:        Your Name
-- Create date:   YYYY-MM-DD
-- Description:   Fetches active user details by email
-- ==============================================
CREATE PROCEDURE [GetActiveUserByEmail]
    @UserEmail NVARCHAR(250), -- Parameter for email
	@CreatedByUserID INT OUTPUT -- Output parameter for CreatedByUserID
AS
BEGIN
    -- Prevent extra result sets from interfering with the output
    SET NOCOUNT ON;

    -- Assign the UserID to the output parameter
    SELECT @CreatedByUserID = UserID
    FROM UserMaster
    WHERE IsActive = 1 AND UserEmail = @UserEmail;

    -- Select other user details
    SELECT DisplayUserName, UserEmail, UserID
    FROM UserMaster
    WHERE IsActive = 1 AND UserEmail = @UserEmail;
END

GO

