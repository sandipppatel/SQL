CREATE PROCEDURE [Beta_usp_IU_RequirementAttemptDetail]  
-- =============================================  
-- Author  : Sandip Patel  
-- Create date : July-12-2024  
-- Description : Insert or update RequirementAttemptDetail for individual   
-- Parameters : Exec [Beta_usp_IU_RequirementAttemptDetail] 1  
-- ============================================= 
------------------------------------------------
 @RequirementID INT =0
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;    
  DECLARE @ID INT  
  IF(@RequirementID > 0)  
  BEGIN  
   IF (NOT EXISTS (SELECT 1 FROM RequirementAttemptDetail WITH(NOLOCK) WHERE RequirementID = @RequirementID ))  
   BEGIN  
    INSERT INTO [dbo].RequirementAttemptDetail (  
                       RequirementID  
                       ,AttemptCount  
                       ,CreatedDate  
	                   ,SourceID
                       )  
               VALUES (  
                       @RequirementID  
                       ,1  
                       ,GETDATE() 
	                   ,1
                       )    	           
         SET @ID = IDENT_CURRENT('RequirementAttemptDetail')  
   END  
ELSE  
   BEGIN  
        UPDATE [dbo].RequirementAttemptDetail  
           SET  AttemptCount = AttemptCount +1  
                ,ModifiedDate = GETDATE()  
          WHERE RequirementID = @RequirementID  
     SET @ID = @RequirementID  
   END  
  END  
  SELECT @ID AS RequirementID 

 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

