
CREATE PROCEDURE[Usp_SC_GetUserID]
-- ==========================================================================================
-- Author:		vishakha Thorave
-- Create date:	8 March 2022
-- Description:	Get UserID
-- EXEC Usp_SC_GetUserID 5066
-- ==========================================================================================
@OldEmail  VARCHAR(100) = NULL,
@clientId int = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         -- Insert statements for procedure here
         BEGIN TRY
      
             SELECT top 1 U.UserID from ClientUserTxn CU WITH(NOLOCK)
			 INNER JOIN UserMaster U WITH(NOLOCK) 
				ON CU.UserID =U.UserID
			 WHERE cu.ClientID =@clientId and u.UserEmail = @OldEmail                            
              
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

