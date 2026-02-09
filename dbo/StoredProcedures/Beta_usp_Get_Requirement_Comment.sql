CREATE PROCEDURE [Beta_usp_Get_Requirement_Comment]   
/*  
Author  : Haresh  
Created ON. : 22-10-2017  
Description : Get Requirement Keywords Details  
Parameter : exec [usp_Get_Requirement_Comment]  
    @RequirementID = 24   
      
*/  
@RequirementID int = NULL  
  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
   SELECT RC.RequirementCommentID  
      ,COALESCE(NULLIF(RC.Comment, ''), '-') AS Comment
      ,RC.UserID  
      ,UM.DisplayUserName  
      ,CreatedDate=CONVERT(VARCHAR(15),RC.CreatedDate,101)  
      
   FROM RequirementComment  RC WITH(NOLOCK)   
    INNER JOIN UserMaster UM WITH(NOLOCK)  
     ON UM.UserID=RC.UserID  
   WHERE  RequirementID=@RequirementID  
   
      
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

