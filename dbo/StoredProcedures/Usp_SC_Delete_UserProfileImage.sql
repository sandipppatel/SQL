
CREATE PROCEDURE [Usp_SC_Delete_UserProfileImage]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 19 May 2023
-- Description	: delete user Profile pic
-- =============================================
@UserID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DELETE FROM  UserProfileImage 
		WHERE UserID=@UserID 

		select @UserID
								
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
		select 0
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

