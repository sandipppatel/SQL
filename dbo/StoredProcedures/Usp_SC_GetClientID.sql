
CREATE PROCEDURE[Usp_SC_GetClientID]
-- ==========================================================================================
-- Author:		vishakha Thorave
-- Create date:	10 jan 2022
-- Description:	Get ClientId
-- EXEC Usp_SC_GetClientID 5066
-- ==========================================================================================
@UserID  INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         -- Insert statements for procedure here
         BEGIN TRY
      
             SELECT clientid from ClientUserTxn where                                  
                ((@UserID = 0
                     AND 1 = 1)
                      OR (@UserID <> 0
                       AND UserID = @UserID))
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

