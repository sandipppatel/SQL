

CREATE PROCEDURE [Usp_SC_Get_UserDetails]
-- =============================================
-- Author:		Sunil
-- Create date:	29th Sept 2022
-- Description:	Get email and phone number using userid
-- Parameters:		Exec [Usp_SC_Get_UserDetails] 2465
-- =============================================
@UserID INT = 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

		SELECT
			UserEmail,
			WorkPhone AS PhoneNumber
		FROM
			UserMaster WITH (NOLOCK)
		WHERE
			UserID = @UserID				
		
		 SET NOCOUNT OFF;		                            
    END TRY
    BEGIN CATCH
        EXEC dbo.Usperrorhandling;
    END CATCH;
END;

GO

