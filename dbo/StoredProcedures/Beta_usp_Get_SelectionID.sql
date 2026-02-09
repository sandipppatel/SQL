

CREATE PROCEDURE [Beta_usp_Get_SelectionID]
/*
Author		:	Haresh
Created ON.	:	25-10-2017
Description :	Get SelectionID
Parameter	:	exec [Beta_usp_Get_SelectionID]				
*/
@CandidateID INT =0
,@RequirementID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		SELECT SelectionID FROM Selection WITH(NOLOCK) 
			WHERE CandidateID=@CandidateID AND RequirementID=@RequirementID

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

