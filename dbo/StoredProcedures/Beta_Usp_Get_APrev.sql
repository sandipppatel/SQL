create PROCEDURE [dbo].[Beta_Usp_Get_APrev]
WITH EXECUTE AS CALLER
-------  For testing purpose
AS
     BEGIN
        
         SET NOCOUNT ON;
         BEGIN TRY
         
           Select * from [APrev] where State = 'Mad'
           
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

