CREATE PROCEDURE [Beta_usp_IU_RequirementComment]
-- =============================================  
-- Author :HARESH KYADA   
-- Create date : 09/13/2017  
-- Description : Insert/update RequirementComment  
-- Parameters : Exec [Usp_IU_RequirementComment]  'Hello Comment' ,23, NULL, 28319  
-- =============================================  
-- Add the parameters for the stored procedure here    
@Comment VARCHAR(MAX) = null  
,@UserID INT =0  
,@RequirementID INT = 0  
,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
    IF(@Comment IS NOT NULL)
		BEGIN
			INSERT INTO  RequirementComment (Comment,UserID,CreatedDate,RequirementID,CompanyID )  
			VALUES(@Comment,@UserID, GETDATE(),@RequirementID,@CompanyID )  
     END
  --EXEC Beta_Usp_Get_Requirement_Comment @RequirementID    
   
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

