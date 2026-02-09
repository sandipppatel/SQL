CREATE PROCEDURE [Beta_usp_I_RequirementChangedLog]  
-- =============================================  
-- Author :Shailesh Desai  
-- Create date : 27/June/2024
-- Description : Insert RequirementSecondaryUserTxn  
-- Parameters : Exec [Beta_usp_I_RequirementChangedLog]  
-- =============================================  
  
@RequirementID INT = 0  
,@CreatedOrModifiedBy INT = 0  
,@CompanyID TINYINT = NULL  
,@RequirementChangedLog Beta_RequirementChangedLog READONLY  
  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
  
  IF ((SELECT Count(1) FROM @RequirementChangedLog) > 0)  
     BEGIN  
        
      INSERT INTO [dbo].[RequirementChangedLog]  
      (RequirementID
		,FieldName
		,OldValue
		,NewValue
		,CreatedBy
		,CreatedDate  
      )  
      SELECT @RequirementID  
        ,a.FieldName  
        ,a.OldValue  
        ,a.NewValue        
        ,@CreatedOrModifiedBy  
        ,GETDATE()		
      FROM @RequirementChangedLog a  
       WHERE a.RequirementChangedLogID = 0  
        
     END  
 END TRY  
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

