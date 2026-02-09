      
CREATE PROCEDURE [Usp_SC_Remove_ForgotPasswordToken]   
-- =============================================   
-- Author:  Suchit Khunt  
-- Create date: 2 Apr 2021   
-- Description: remove token  
-- =============================================   
-- Add the parameters for the stored procedure here   
@Token NVARCHAR(2000) = NULL   
AS   
     BEGIN   
         -- SET NOCOUNT ON added to prevent extra result sets from   
         -- interfering with SELECT statements.   
         SET NOCOUNT ON;   
   
         -- Insert statements for procedure here   
         BEGIN TRY   
           DELETE  
                     FROM EmailForgotPasswordToken     
                     WHERE Token = @Token;    
  
                     SELECT 1;  
         END TRY   
         BEGIN CATCH   
             EXEC uspErrorHandling;   
         END CATCH;   
         SET NOCOUNT OFF;   
     END;

GO

