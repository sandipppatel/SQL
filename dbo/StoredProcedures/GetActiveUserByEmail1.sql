-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [GetActiveUserByEmail1]
    @UserEmail NVARCHAR(250),
    @UserID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT UserID
    FROM UserMaster
    WHERE IsActive = 1 AND UserEmail = @UserEmail;

    -- Default to NULL if no user is found
    --IF @UserID IS NULL
       --SET @UserID = -1;
END;

GO

