CREATE PROCEDURE [Usp_Requirement_GetComment_Details] 
/*
Author		:	Haresh
Created ON.	:	10-Dec-2015
Description :	Get Requirement Keywords Details
Parameter	:	exec [Usp_Requirement_GetComment_Details]
				@RequirementID = 24 
				
*/
@RequirementID int = NULL

AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
			SELECT RC.RequirementCommentID
				  ,RC.Comment 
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

