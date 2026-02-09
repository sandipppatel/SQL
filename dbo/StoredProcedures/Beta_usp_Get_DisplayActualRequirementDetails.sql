
CREATE PROCEDURE [Beta_usp_Get_DisplayActualRequirementDetails] 
/*
Author		:	Shailesh Desai
Created ON.	:	28/11/2016
Description :	Display Actual Requirement Details
Parameter	:	exec [usp_Get_DisplayActualRequirementDetails]  97
   
*/
 @RequirementID INT = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
	Select ActualRequirement from RequirementMaster WITH(NOLOCK)
	where RequirementID = @RequirementID
 
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

