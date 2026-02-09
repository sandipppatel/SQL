
CREATE PROCEDURE [Usp_SC_Get_UserProfileImage]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 19 OCT 2022
-- Description	: Get user Profile pic
-- =============================================
@UserID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		SELECT 
			FileName
			,FileExtension
			,FileType
			,FileContent
		FROM UserProfileImage WITH(NOLOCK)
		WHERE UserID=@UserID 
								
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

