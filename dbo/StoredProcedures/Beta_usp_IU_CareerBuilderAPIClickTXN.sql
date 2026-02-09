CREATE PROCEDURE [Beta_usp_IU_CareerBuilderAPIClickTXN]  
-- =============================================  
--  Author : Drashti Patel  
-- Create date : May-30-2024  
-- Description : Insert/update CareerBuilderAPIClickTXN  
-- =============================================  
 -- Add the parameters for the stored procedure here   
 -- @CareerBuilderAPIClickID INT = 0  
  @CareerBuilderAccountID INT = 0     
 ,@CreatedOrModifiedBy INT = 0  
 ,@ResumeID VARCHAR(500) = NULL  
 ,@IsClickUsed BIT = 0  
 ,@IsLimitOver BIT = 0  
   
 AS  
BEGIN  
 BEGIN TRY  
  -- SET NOCOUNT ON added to prevent extra result sets from  
  SET NOCOUNT ON;   
  
  DECLARE @IsDuplicateClick BIT = 0;  
  --set IsDuplicateClick value based on ResumeID and Date, set it true only if ResumeID get repeted on same day  
  IF EXISTS(SELECT ResumeID FROM CareerBuilderAPIClickTxn WITH(NOLOCK)   
      WHERE ResumeID = @ResumeID AND --IsLimitOver = 0 AND   
      DATEADD(dd, 0, DATEDIFF(dd, 0, RequestDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
      )  
   BEGIN  
    SET @IsDuplicateClick = 1;  
   END;  
  
   INSERT INTO [dbo].[CareerBuilderAPIClickTxn]  
         ([CareerBuilderAccountID]  
         ,[RequestDate]  
         ,[UserID]  
         ,[IsClickUsed]  
         ,[ResumeID]  
         ,[IsDuplicateClick]  
      ,[IsLimitOver])  
   VALUES  
         (@CareerBuilderAccountID  
         ,GETDATE()  
         ,@CreatedOrModifiedBy  
         ,1  
         ,@ResumeID  
         ,@IsDuplicateClick  
      ,@IsLimitOver)  
       
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

