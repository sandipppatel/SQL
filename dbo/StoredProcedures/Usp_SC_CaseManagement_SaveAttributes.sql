CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_SaveAttributes]  
/*          
Author  : Srishti Gaur          
Created On : 09/06/2025          
Description : save attributes.......       
*/     
    @RequestID INT,  
    @Attributes dbo.AttributeValueType READONLY  
AS  
BEGIN  
    BEGIN TRY          
  SET NOCOUNT ON    
  
    INSERT INTO [dbo].[CaseManagementRequestAttribute] (  
        RequestID,  
        AttributeName,  
        AttributeValue  
    )  
    SELECT   
        @RequestID,  
        AttributeName,  
        AttributeValue  
    FROM @Attributes;  
  
  SET NOCOUNT OFF   
  SELECT 1 AS Result;

 END TRY          
          
 BEGIN CATCH   
  EXEC uspErrorHandling; 
   SELECT 0 AS Result;
 END CATCH;   
END

GO

