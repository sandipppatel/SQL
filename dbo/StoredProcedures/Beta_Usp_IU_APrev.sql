
CREATE PROCEDURE [dbo].[Beta_Usp_IU_APrev]
WITH EXECUTE AS CALLER
-------  For testing purpose
AS
     BEGIN
        
         SET NOCOUNT ON;
         BEGIN TRY
         
            Insert into [dbo].[APrev](State,PVal, LinkID)
            values('Mad',122, null)
         
          --Delete from [APrev] where State = 'Mad'
           
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

