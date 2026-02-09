CREATE PROCEDURE [Usp_ML_I_ProcessLog]  
-- ===========================================================================  
-- Author:  Sandip Patel  
-- Create date: 16-Aug-2021  
-- Description: Insert Manual Service process log  
-- ===========================================================================  
-- Add the parameters for the stored procedure here  
@Logtime datetime = NULL,  
@ServiceName varchar(150) = '',  
@ProcessStatus varchar(150) =  '',  
@ReferenceID int = 0   
AS  
     BEGIN  
           
         SET NOCOUNT ON;  
         DECLARE @ProcessLogID INT= 0;   
      
         BEGIN TRY  

     INSERT INTO [dbo].[ProcessLog]  
          ([Logtime]  
          ,[ServiceName]  
          ,[ProcessStatus]  
          ,[ReferenceID])  
       VALUES  
          (@Logtime   
          ,@ServiceName  
          ,@ProcessStatus  
          ,@ReferenceID)  
   
                  
    SELECT 'Saved';  
  
         END TRY  
         BEGIN CATCH  
    Select 'Error'  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

